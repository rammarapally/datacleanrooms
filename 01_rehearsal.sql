-- Use an empty, disposable schema and small auto-suspending warehouse.
-- One session. This is an ordinary SQL rehearsal, with no DCR isolation.
ALTER SESSION SET QUERY_TAG = 'support_overlap_rehearsal_v1';
ALTER SESSION SET STATEMENT_TIMEOUT_IN_SECONDS = 90;
SELECT CURRENT_ROLE(), CURRENT_WAREHOUSE(), CURRENT_DATABASE(), CURRENT_SCHEMA();

-- One row per exposed person. The last eight have no ticket.
CREATE TEMPORARY TABLE lab_exposed AS
WITH people AS (
 SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS i FROM TABLE(GENERATOR(ROWCOUNT=>48))
)
SELECT BASE64_ENCODE(SHA2_BINARY('demo' || i || '@example.invalid',256)) AS hashed_email
FROM people;

-- Synthetic labels allow a reproducible baseline even when Cortex is unavailable.
CREATE TEMPORARY TABLE lab_phrases (phrase_id INT, note VARCHAR, gold VARCHAR);
INSERT INTO lab_phrases VALUES
 (1,'My calls drop in the building','coverage'),
 (2,'There is no signal at home','coverage'),
 (3,'Reception disappears on the highway','coverage'),
 (4,'My service drops in the tunnel','coverage'),
 (5,'I was billed twice','billing'),
 (6,'My invoice includes a duplicate fee','billing'),
 (7,'A charge is missing from the bill','billing'),
 (8,'The payment amount is incorrect','billing'),
 (9,'How do I install my eSIM','setup'),
 (10,'I need help activating my phone','setup'),
 (11,'How do I configure the new device','setup'),
 (12,'I cannot finish initial setup','setup');

-- Matching tickets split 24 / 12 / 4. Four additional people are unexposed.
CREATE TEMPORARY TABLE lab_cases AS
WITH seq AS (
 SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS n FROM TABLE(GENERATOR(ROWCOUNT=>44))
)
SELECT BASE64_ENCODE(SHA2_BINARY('demo' || IFF(n<=40,n,n+8) || '@example.invalid',256)) AS hashed_email,
       MOD(n-1,4)+CASE WHEN n<=24 THEN 1 WHEN n<=36 THEN 5 ELSE 9 END AS phrase_id
FROM seq;

CREATE TEMPORARY VIEW lab_support AS
 SELECT c.hashed_email,p.gold AS topic FROM lab_cases c JOIN lab_phrases p USING(phrase_id);

-- Stop if either count differs from the distinct count or the expected size.
SELECT 'exposed' AS dataset, COUNT(*) AS rows_seen, COUNT(DISTINCT hashed_email) AS people FROM lab_exposed
UNION ALL
SELECT 'tickets', COUNT(*), COUNT(DISTINCT hashed_email) FROM lab_support;

-- Fixed output. Counts only make sense because both inputs have unique keys.
SELECT s.topic, COUNT(*) AS people
FROM lab_exposed e JOIN lab_support s ON e.hashed_email=s.hashed_email
GROUP BY s.topic HAVING COUNT(*) >= 10 ORDER BY people DESC, s.topic;
-- Expect coverage 24, billing 12. A missing topic does not mean zero.
