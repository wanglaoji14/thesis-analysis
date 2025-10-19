/* week1 ~ week21（week11 含 2022-06-06）
   输出：每用户×周 的 问/答/总 发帖 + 问题质量(浏览/评论) + 非移动发帖(数量/平均得分)
   新增：Platform 列（'苹果' / '安卓'）
*/

;WITH ios_users AS (
  SELECT DISTINCT p.OwnerUserId
  FROM Posts p
  WHERE p.PostTypeId = 1
    AND p.OwnerUserId IS NOT NULL
    AND p.CreationDate >= '2021-06-06' AND p.CreationDate < '2022-06-06'  -- 近52周定义样本
    AND p.Tags IS NOT NULL AND p.Tags LIKE '%<ios>%'
    AND p.ViewCount >= 500
),
android_users AS (
  SELECT DISTINCT p.OwnerUserId
  FROM Posts p
  WHERE p.PostTypeId = 1
    AND p.OwnerUserId IS NOT NULL
    AND p.CreationDate >= '2021-06-06' AND p.CreationDate < '2022-06-06'
    AND p.Tags IS NOT NULL AND p.Tags LIKE '%<android>%'
    AND p.ViewCount >= 500
),
eligible_users AS (      -- 单平台并打标签
  SELECT
    OwnerUserId,
    MIN(Platform) AS Platform   -- 只有一种平台时取它；双平台会在 HAVING 处被排除
  FROM (
    SELECT OwnerUserId, 'Apple' AS Platform FROM ios_users
    UNION ALL
    SELECT OwnerUserId, 'Android' AS Platform FROM android_users
  ) s
  GROUP BY OwnerUserId
  HAVING COUNT(DISTINCT Platform) = 1
),
params AS (
  SELECT
    CAST('2022-06-06' AS DATETIME) AS center,
    CAST('2022-03-28' AS DATETIME) AS window_start,
    CAST('2022-08-22' AS DATETIME) AS window_end
),
posts_in_window AS (
  SELECT
    u.OwnerUserId,
    u.Platform,          -- 带上平台标签
    p.PostTypeId,
    p.CreationDate,
    p.Score,
    p.ViewCount,
    p.CommentCount,
    p.Tags
  FROM Posts p
  JOIN eligible_users u ON u.OwnerUserId = p.OwnerUserId
  CROSS JOIN params
  WHERE p.CreationDate >= window_start AND p.CreationDate < window_end
    AND p.PostTypeId IN (1,2)
),
bucketed AS (
  SELECT
    pw.OwnerUserId,
    pw.Platform,
    pw.PostTypeId,
    pw.Score,
    pw.ViewCount,
    pw.CommentCount,
    pw.Tags,
    CAST(FLOOR(DATEDIFF(DAY, p.center, pw.CreationDate) / 7.0) + 11 AS INT) AS WeekIndex,
    CAST(DATEADD(DAY, (FLOOR(DATEDIFF(DAY, p.center, pw.CreationDate) / 7.0) * 7), p.center) AS DATE) AS WeekStart
  FROM posts_in_window pw
  CROSS JOIN params p
),
filtered AS (
  SELECT OwnerUserId, Platform, PostTypeId, Score, ViewCount, CommentCount, Tags, WeekIndex, WeekStart
  FROM bucketed
  WHERE WeekIndex BETWEEN 1 AND 21
)
SELECT
  'week' + CAST(f.WeekIndex AS VARCHAR(2)) AS Period,  -- week1 ~ week21
  f.OwnerUserId,
  f.Platform,                                          -- '苹果' / '安卓'
  -- 数量
  SUM(CASE WHEN f.PostTypeId = 1 THEN 1 ELSE 0 END) AS QuestionCount,
  SUM(CASE WHEN f.PostTypeId = 2 THEN 1 ELSE 0 END) AS AnswerCount,
  COUNT(*)                                           AS PostCount,
  -- 问题质量（仅问题）
  AVG(CASE WHEN f.PostTypeId = 1 THEN NULLIF(f.ViewCount,0)*1.0 END)    AS AvgQuestionViewCount,
  AVG(CASE WHEN f.PostTypeId = 1 THEN NULLIF(f.CommentCount,0)*1.0 END) AS AvgQuestionCommentCount,
  -- 非移动发帖
  SUM(CASE WHEN f.Tags IS NULL OR (f.Tags NOT LIKE '%<ios>%' AND f.Tags NOT LIKE '%<android>%')
           THEN 1 ELSE 0 END)                                           AS NonAppPostCount,
  AVG(CASE WHEN f.Tags IS NULL OR (f.Tags NOT LIKE '%<ios>%' AND f.Tags NOT LIKE '%<android>%')
           THEN f.Score*1.0 END)                                        AS NonAppPostQuality,
  MIN(f.WeekStart) AS WeekStart
FROM filtered f
GROUP BY f.OwnerUserId, f.Platform, f.WeekIndex
ORDER BY f.OwnerUserId, f.WeekIndex;