-- 📅 时间窗口
--DECLARE @release DATETIME = '2024-09-16';
--DECLARE @start   DATETIME = DATEADD(WEEK, -52, @release);
--DECLARE @end     DATETIME = DATEADD(WEEK,  52, @release);


-- 📅 时间窗口
DECLARE @start DATETIME = '2023-09-16';
DECLARE @end   DATETIME = '2025-12-31';

-- 🎯 筛选目标帖子：(ios AND autofill) OR keychain
WITH TargetQ AS (
    SELECT
        p.Id           AS QuestionId,
        p.CreationDate,
        p.OwnerUserId  AS AskerId,
        p.Tags         AS QuestionTags,
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'ios'
            )
            AND EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'autofill'
            ) THEN 'ios+autofill'
            WHEN EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'keychain'
            ) THEN 'keychain'
        END AS MatchCase
    FROM Posts p
    WHERE p.PostTypeId = 1
      AND p.OwnerUserId IS NOT NULL
      AND p.CreationDate BETWEEN @start AND @end
      AND (
            (EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'ios')
         AND  EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'autofill'))
        OR  EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'keychain')
      )
),
-- 🧩 合并问题和回答
Combined AS (
    SELECT
        q.QuestionId     AS PostId,
        1                AS PostTypeId,
        q.CreationDate   AS CreationDate,
        q.AskerId        AS OwnerUserId,
        q.QuestionTags   AS Tags,
        q.MatchCase,
        'Apple'          AS Platform
    FROM TargetQ q

    UNION ALL

    SELECT
        a.Id             AS PostId,
        2                AS PostTypeId,
        a.CreationDate,
        a.OwnerUserId,
        q.QuestionTags   AS Tags,
        q.MatchCase,
        'Apple'          AS Platform
    FROM Posts a
    JOIN TargetQ q ON q.QuestionId = a.ParentId
    WHERE a.PostTypeId = 2
      AND a.OwnerUserId IS NOT NULL
)
-- ✅ 不做按用户去重，直接输出所有命中记录
SELECT PostId, PostTypeId, CreationDate, OwnerUserId, Tags, MatchCase, Platform
FROM Combined
ORDER BY CreationDate, PostId;




-- 📅 时间窗口
DECLARE @start   DATETIME = '2023-09-16';
DECLARE @end     DATETIME = '2025-12-31';

-- 🎯 筛选目标帖子：(ios AND autofill) OR keychain
WITH TargetQ AS (
    SELECT
        p.Id           AS QuestionId,
        p.CreationDate,
        p.OwnerUserId  AS AskerId,
        p.Tags         AS QuestionTags,
        CASE
            WHEN EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'android'
            )
            AND EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'autofill'
            ) THEN 'android+autofill'
            WHEN EXISTS (
                SELECT 1
                FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                WHERE pt.PostId = p.Id AND t.TagName = 'android-keystore'
            ) THEN 'android-keystore'
        END AS MatchCase
    FROM Posts p
    WHERE p.PostTypeId = 1
      AND p.OwnerUserId IS NOT NULL
      AND p.CreationDate BETWEEN @start AND @end
      AND (
            (EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'android')
         AND  EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'autofill'))
        OR  EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                     WHERE pt.PostId = p.Id AND t.TagName = 'android-keystore')
      )
),

-- 🧩 合并问题和回答
Combined AS (
    SELECT
        q.QuestionId     AS PostId,
        1                AS PostTypeId,
        q.CreationDate   AS CreationDate,
        q.AskerId        AS OwnerUserId,
        q.QuestionTags   AS Tags,
        q.MatchCase,
        'google'          AS Platform
    FROM TargetQ q

    UNION ALL

    SELECT
        a.Id             AS PostId,
        2                AS PostTypeId,
        a.CreationDate,
        a.OwnerUserId,
        q.QuestionTags   AS Tags,
        q.MatchCase,
        'google'          AS Platform
    FROM Posts a
    JOIN TargetQ q ON q.QuestionId = a.ParentId
    WHERE a.PostTypeId = 2
      AND a.OwnerUserId IS NOT NULL
)

SELECT PostId, PostTypeId, CreationDate, OwnerUserId, Tags, MatchCase, Platform
FROM Combined
ORDER BY CreationDate, PostId;

-------------------------------------------------------------------------------------------通过postid获取userid------------------------------------
-- 把你的 PostId 列表贴到 VALUES 里
WITH TargetPosts AS (
    SELECT * FROM (VALUES
        (77202011),(77303864),(77303915),(77530136),(77567381),(77569463),(77569550),(77570095),(77575591),(77602886),(77620920),(77653037),(77654297),(77783769),(77789277),(77841984),(77844784),(77845062),(77864304),(77885267),(77885727),(77939356),(78052350),(78056727),(78057753),(78066104),(78109470),(78111379),(78311284),(78351550),(78365518),(78465923),(78467815),(78471566),(78521950),(78628060),(78630418),(78630571),(78719115),(78754769),(78795745),(78795939),(78818153),(78819256),(78840708),(78887955),(78890956),(78956420),(79041903),(79091802),(79116532),(79120680),(79174255),(79175061),(79236015),(79283302),(79466653),(79467336),(79471321),(79560265),(79565073),(79565413),(79565834),(79706991),(79706992),(79724206),(79724244),(79733652),(79734375),(79742241),(77157459),(77171693),(77172558),(77196305),(77199364),(77338711),(77439576),(77451937),(77554608),(77579558),(77582320),(77609904),(77636354),(77672152),(77672175),(77790887),(77796355),(77894362),(77895417),(77904352),(77904427),(77915152),(77992700),(78052350),(78147532),(78230633),(78298125),(78389613),(78406382),(78406465),(78490176),(78503499),(78504345),(78518683),(78534044),(78580903),(78581334),(78596103),(78598979),(78601677),(78611690),(78612525),(78621693),(78621750),(78623312),(78647908),(78840146),(78843375),(78921300),(78993944),(78997443),(79029197),(79029219),(79057107),(79093718),(79114075),(79124551),(79142810),(79191166),(79212324),(79217908),(79233396),(79233517),(79264115),(79323330),(79328125),(79331356),(79332139),(79371769),(79374739),(79431411),(79432894),(79525902),(79526438),(79530293),(79597175),(79628188),(79633510),(79642200),(79648842),(79652411),(79702475),(79773318)
    ) AS v(PostId)
),
PostPlatform AS (
    SELECT
        p.Id AS PostId,
        CASE
            WHEN EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                         WHERE pt.PostId = p.Id AND t.TagName = 'android-keystore')
              OR (
                    EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                            WHERE pt.PostId = p.Id AND t.TagName = 'android')
                AND EXISTS (SELECT 1 FROM PostTags pt JOIN Tags t ON t.Id = pt.TagId
                            WHERE pt.PostId = p.Id AND t.TagName = 'autofill')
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
WHERE c.UserId IS NOT NULL AND c.UserId > 0      -- 去掉匿名/删除用户（-1）
ORDER BY c.PostId, CommenterId;


 --------------------------------------------------------根据用户ID筛选出，固定时间内的评论，回答，和提问-------------------------------------------------

-- ================================
-- 参数：时间窗口
-- ================================
DECLARE @release DATETIME = '2024-09-16';
DECLARE @start   DATETIME = DATEADD(WEEK, -10, @release);
DECLARE @end     DATETIME = DATEADD(WEEK,  10, @release);


-- ================================
-- 你的用户列表（把下面替换为你的UserId）
-- ================================
WITH CohortUsers AS (
    SELECT * FROM (VALUES
        (5530076),(22629058),(183422),(2740218),(4336742),(20118901),(3418066),(11297691),(3064889),(150978),(21688614),(673167),(1235698),(16124033),(589259),(620097),(1934428),(9223839),(22957482),(233944),(329292),(12738750),(207421),(8270784),(3671546),(1592639),(3535408),(9014097),(5054717),(9943905),(19201926),(5632931),(14002183),(19802318),(19902734),(20299493),(6424277),(18180584),(15498),(13309409),(9593286),(229939),(9644964),(238704),(23195985),(1791703),(13657293),(4850493),(8663057),(10308336),(17514659),(19450576),(23020927),(5235665),(8496462),(636148),(215883),(2626737),(21395737),(25482756),(8152),(3392605),(7462031),(341994),(15969737),(340354),(499581),(13618646),(2081707),(3970630),(12089321),(89817),(763177),(789738),(1850346),(2725435),(4667835),(5318223),(19348720),(6896549),(465677),(5612137),(260056),(4840366),(8237475),(14808001),(4507927),(10687444),(3398839),(199364),(13887525),(30198312),(1436313),(679099),(11546127),(3996216),(21865219),(22907241),(4423341),(12502168),(355023),(2545523),(1856562),(19473208),(7358035),(3631424),(4263317),(4035427),(6799504),(1329556),(15979718),(21962459),(26217564),(26393850),(20227944),(22458712),(11737601),(12880843),(9996859),(22459953),(8688810),(18880),(8349919),(20050133),(3722383),(12066144),(31201928),(209103),(22781012),(18362930),(13944515),(2377276),(22885954),(8182222),(386093),(3482424),(13881506),(15053810),(16568960),(19807154),(230055),(800277),(23837115),(3667264),(25136184),(6075331),(2274847),(77278),(22935363),(11096231),(27055049),(27353519),(4537524),(18645628),(28310060),(1903977),(13556215),(8493670),(11098871),(24643010),(27457327),(4333809),(29604802),(3349427),(1717297),(30016988),(7560554),(3298119),(23154286),(5033623),(31046674),(905250)  -- ← 替换为你的 UserId 列表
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
