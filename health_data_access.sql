
DECLARE @health_releasetime DATETIME = '2014-09-27';
DECLARE @start DATETIME = DATEADD(WEEK, -10, @fit_releasetime);
DECLARE @end   DATETIME = DATEADD(WEEK,  10, @fit_releasetime);


-- 🍎 Apple 健康相关问题
WITH TargetQ AS (
    SELECT
        p.Id            AS QuestionId,
        p.CreationDate  AS QuestionDate,
        p.OwnerUserId   AS AskerId,
        p.Tags          AS QuestionTags,
        t.TagName
    FROM Posts p
    JOIN PostTags pt ON pt.PostId = p.Id
    JOIN Tags t      ON t.Id = pt.TagId
    WHERE p.PostTypeId = 1
      AND p.CreationDate BETWEEN @start AND @end
      AND p.OwnerUserId IS NOT NULL
      AND t.TagName IN ('healthkit','hkhealthstore')
),

-- 🧩 问题 + 回答
Combined AS (
    SELECT
        q.QuestionId               AS PostId,
        1                          AS PostTypeId,
        q.QuestionDate             AS CreationDate,
        q.AskerId                  AS OwnerUserId,
        q.QuestionTags             AS Tags,
        q.TagName,
        'Apple'                    AS Platform
    FROM TargetQ q

    UNION ALL

    SELECT
        a.Id                       AS PostId,
        2                          AS PostTypeId,
        a.CreationDate,
        a.OwnerUserId,
        q.QuestionTags             AS Tags,
        q.TagName,
        'Apple'                    AS Platform
    FROM Posts a
    JOIN TargetQ q ON a.ParentId = q.QuestionId
    WHERE a.PostTypeId = 2
      AND a.OwnerUserId IS NOT NULL
      AND a.CreationDate BETWEEN @start AND @end
)

-- ✅ 去掉重复用户，只保留每个用户的第一条记录
SELECT
    d.PostId,
    d.PostTypeId,
    d.CreationDate,
    d.OwnerUserId,
    d.Tags,
    d.TagName,
    d.Platform
FROM (
    SELECT c.*,
           ROW_NUMBER() OVER (
               PARTITION BY c.OwnerUserId
               ORDER BY c.CreationDate ASC
           ) AS rn
    FROM Combined c
    WHERE c.OwnerUserId IS NOT NULL
) d
WHERE d.rn = 1
ORDER BY d.CreationDate;
--以上内容输出在指定时间内，有提问和回答的，且是苹果生态圈的开发者---------------------------------------------------------------------------------------

-- 📅 Fit 时间设置
DECLARE @fit_releasetime DATETIME = '2014-10-28';
DECLARE @start DATETIME = DATEADD(WEEK, -20, @fit_releasetime);
DECLARE @end   DATETIME = DATEADD(WEEK,  20, @fit_releasetime);

-- 🤖 Google / Android 健康相关标签集合
-- 例如：google-fit, healthconnect, google-health 等
WITH TargetQ AS (
    SELECT
        p.Id            AS QuestionId,
        p.CreationDate  AS QuestionDate,
        p.OwnerUserId   AS AskerId,
        p.Tags          AS QuestionTags,
        t.TagName
    FROM Posts p
    JOIN PostTags pt ON pt.PostId = p.Id
    JOIN Tags t      ON t.Id = pt.TagId
    WHERE p.PostTypeId = 1
      AND p.CreationDate BETWEEN @start AND @end
      AND p.OwnerUserId IS NOT NULL
      AND t.TagName IN (
            'google-fit',
            'google-fit-sdk',
            'google-fit-api',
            'google-fitness-api',
            'google-health',
            'google-healthcare-api',
            'healthconnect'
      )
),

-- 🧩 合并：问题 + 回答
Combined AS (
    -- 问题
    SELECT
        q.QuestionId               AS PostId,
        1                          AS PostTypeId,
        q.QuestionDate             AS CreationDate,
        q.AskerId                  AS OwnerUserId,
        q.QuestionTags             AS Tags,
        q.TagName,
        'Google'                   AS Platform
    FROM TargetQ q

    UNION ALL

    -- 回答（与这些问题关联的回答）
    SELECT
        a.Id                       AS PostId,
        2                          AS PostTypeId,
        a.CreationDate,
        a.OwnerUserId,
        q.QuestionTags             AS Tags,   -- 回答无自带标签，沿用问题的标签
        q.TagName,
        'Google'                   AS Platform
    FROM Posts a
    JOIN TargetQ q ON a.ParentId = q.QuestionId
    WHERE a.PostTypeId = 2
      AND a.OwnerUserId IS NOT NULL
      AND a.CreationDate BETWEEN @start AND @end   -- 若想放宽回答时间，可去掉此行
)

-- ✅ 按 OwnerUserId 去重（保留该用户最早一条）
SELECT
    d.PostId,
    d.PostTypeId,
    d.CreationDate,
    d.OwnerUserId,
    d.Tags,
    d.TagName,
    d.Platform
FROM (
    SELECT c.*,
           ROW_NUMBER() OVER (
               PARTITION BY c.OwnerUserId
               ORDER BY c.CreationDate ASC
           ) AS rn
    FROM Combined c
    WHERE c.OwnerUserId IS NOT NULL
) d
WHERE d.rn = 1
ORDER BY d.CreationDate;
--以上内容输出在指定时间内，有提问和回答的，且是安卓生态圈的开发者-------------------------------------------------------------------------------------


-------------------------------------------------------------------------------------------通过postid获取userid------------------------------------
-- 把你的 PostId 列表贴到 VALUES 里
    WITH TargetPosts AS (
    SELECT * FROM (VALUES
        (24811242),(24811290),(25088956),(25126393),(25231491),(25259488),(25400102),(25512320),(25520065),(25548908),(25586538),(25616612),(25647938),(25658268),(25754380),(25768396),(25847093),(25847431),(25907328),(25917558),(25965336),(25966700),(25993314),(26003137),(26010554),(26104811),(26129514),(26150204),(26153656),(26167182),(26168582),(26174909),(26180461),(26187497),(26189780),(26193949),(26209327),(26221334),(26223056),(26223108),(26228070),(26253892),(26265716),(26266161),(26267356),(26267614),(26278457),(26281476),(26337564),(26348128),(26350418),(26352934),(26375767),(26406206),(26414349),(26414811),(26414816),(26419583),(26425144),(26434322),(26434961),(26448202),(26519520),(26539254),(26585587),(26594463),(26598929),(26599867),(26609280),(26615669),(26646722),(26707931),(26727572),(26731559),(26823090),(26846166),(26855385),(26856249),(26879893),(26880388),(26898578),(26910605),(26959565),(26984966),(27074421),(27075586),(27087474),(24603535),(24621365),(24624928),(25240315),(25340708),(25863757),(25875047),(26025949),(26351384),(26582199),(26619783),(26822432),(26823356),(26894932),(26929699),(26930328),(27048904),(27078334),(27126522),(27130853),(27131012),(27141154),(27167094),(27174052),(27263282),(27264758),(27281934),(27437536),(27493974),(27515749),(27691954),(27724180),(27726329),(27738928),(27749239),(27753767),(27830681),(27854968),(27858431),(27910068),(27959048),(27998823),(28144389),(28154332),(28224690),(28234525),(28282277),(28291098),(28315392),(28317127),(28358576),(28372020),(28391583),(28400146),(28471925),(28476809),(28482176),(28488436),(28493400),(28512852),(28519224),(28552753),(28563816),(28583627),(28629537),(28629886),(28683632),(28710961),(28724541),(28904226),(28906848),(28939846),(28966466),(29055171) ) AS v(PostId)
),
PostPlatform AS (
    SELECT
        p.Id AS PostId,
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM PostTags pt
                JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = CASE WHEN p.PostTypeId = 2 THEN p.ParentId ELSE p.Id END
                  AND t.TagName IN (
                      'google-fit','google-fit-sdk','google-fit-api',
                      'google-fitness-api','google-health','google-healthcare-api','healthconnect'
                  )
            )
            THEN 'Google'
            ELSE 'Apple'
        END AS Platform
    FROM Posts p
    JOIN TargetPosts tp ON tp.PostId = p.Id
)
SELECT DISTINCT
    c.PostId,
    c.UserId  AS CommenterId,
    pp.Platform
FROM Comments c
JOIN PostPlatform pp ON pp.PostId = c.PostId
WHERE c.UserId IS NOT NULL AND c.UserId > 0
ORDER BY c.PostId, CommenterId;
 --------------------------------------------------------根据用户ID筛选出，固定时间内的评论，回答，和提问-------------------------------------------------

-- ================================
-- 参数：时间窗口
-- ================================
DECLARE @release DATETIME = '2014-09-17';
DECLARE @start   DATETIME = DATEADD(WEEK, -10, @release);
DECLARE @end     DATETIME = DATEADD(WEEK,  10, @release);


-- ================================
-- 你的用户列表（把下面替换为你的UserId）
-- ================================
WITH CohortUsers AS (
    SELECT * FROM (VALUES
        (967484),(1059025),(1509218),(1563787),(1593765),(2479212),(269699),(1946091),(2079515),(1216394),(3771984),(1277825),(1970232),(2423351),(243798),(1868924),(1966728),(573976),(4053522),(891910),(3792694),(3418066),(3739367),(4071922),(1920908),(2375273),(636676),(760275),(16929),(452889),(4103756),(2051356),(692104),(312136),(1718120),(2043389),(1215715),(388210),(3295114),(1849664),(4030722),(1871142),(1795643),(857514),(1230853),(3325802),(1953652),(713558),(1707129),(3434098),(5006),(1143123),(3963766),(1023528),(2712525),(1973682),(1001803),(2626623),(1529259),(3716651),(4095327),(2154468),(3064166),(428225),(1408403),(645799),(154345),(1454775),(1702388),(3747008),(4128383),(772295),(2272452),(1786690),(4184172),(135160),(584597),(2155843),(3507731),(3804019),(1135417),(3801704),(1610530),(3280644),(4278832),(4277388),(1634905),(51230),(1610687),(1381411),(1321939),(2626313),(954135),(4008796),(976425),(2559284),(1829753),(1185912),(953682),(1676363),(418872),(2106348),(2849165),(1136734),(11238),(555220),(380837),(3722884),(4561314),(4299014),(1018109),(4250468),(822673),(1717276),(3110059),(1290539),(4195406),(856807),(4408849),(1052943),(4411742),(3249477),(879508),(540990),(4035143),(2269491),(1641236),(4440240),(1558968),(836540),(381258),(543136),(2419823),(3224681),(418057),(3886533),(795900),(992495),(3578735),(1093248),(714040),(4558165),(4556403),(1859993),(2977169),(922070),(523208),(3943600),(1454347),(583513),(1916572),(3025304),(2921650),(3015325),(4603956),(906362),(4641898),(1377416),(1439333),(4427983),(2093427),(429766),(1677480),(1480498),(1146823),(1291872),(257550),(2776196),(405586),(1005676),(1009364),(2415822),(3105646),(4377671),(2987175),(309925),(3797462),(2627680),(971684),(1654121),(300836),(3203487),(859471),(102937),(3910407),(1932046),(123914),(469130),(2921821),(5336205),(153352),(767189),(1829388),(96624),(388026),(2708650),(690017),(341512),(3847),(1438339),(1226963),(13246365),(667879),(1851134),(434407),(1587329),(3290180),(776388),(1497597),(1326821),(763176),(1443513),(1847976),(2576903),(539490),(628520),(6067866),(3675182) -- ← 替换为你的 UserId 列表
    ) AS v(UserId)
)

-- ================================
-- 行为明细：提问 / 回答 / 评论（含时间）
-- ================================

-- 🧭 用户行为：提问 / 回答 / 评论（含时间）
SELECT
    'Question'     AS ActivityType,
    p.OwnerUserId  AS UserId,
    p.CreationDate AS ActivityTime
FROM Posts p
JOIN CohortUsers cu ON cu.UserId = p.OwnerUserId
WHERE p.PostTypeId = 1
  AND p.CreationDate BETWEEN @start AND @end

UNION ALL

SELECT
    'Answer'       AS ActivityType,
    p.OwnerUserId  AS UserId,
    p.CreationDate AS ActivityTime
FROM Posts p
JOIN CohortUsers cu ON cu.UserId = p.OwnerUserId
WHERE p.PostTypeId = 2
  AND p.CreationDate BETWEEN @start AND @end

UNION ALL

SELECT
    'Comment'      AS ActivityType,
    c.UserId       AS UserId,
    c.CreationDate AS ActivityTime
FROM Comments c
JOIN CohortUsers cu ON cu.UserId = c.UserId
WHERE c.UserId IS NOT NULL AND c.UserId > 0
  AND c.CreationDate BETWEEN @start AND @end

-- 🕓 按时间排序
ORDER BY UserId, ActivityTime;
