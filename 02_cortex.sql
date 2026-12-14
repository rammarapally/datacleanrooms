-- Optional, billable. Same session as 01. One materialization for 12 phrases.
-- IDs and gold labels are deliberately absent from the model input.
CREATE TEMPORARY TABLE lab_predictions AS
SELECT phrase_id, gold,
       AI_CLASSIFY(note, ['coverage','billing','setup']):labels[0]::VARCHAR AS predicted
FROM lab_phrases;

-- Report every miss, including nulls. Repetition of a phrase adds no independent evidence.
SELECT COUNT(*) AS samples, SUM(IFF(predicted=gold,1,0)) AS correct,
       SUM(IFF(predicted IS NULL,1,0)) AS missing,
       ROUND(AVG(IFF(predicted=gold,1.0,0.0)),3) AS accuracy
FROM lab_predictions;
SELECT gold, COALESCE(predicted,'unclassified') AS prediction, COUNT(*) AS n
FROM lab_predictions GROUP BY 1,2 ORDER BY 1,2;

-- Fail closed on any missing or incorrect label for this tiny regression fixture.
-- If the gate fails, keep baseline results and inspect errors locally.
CREATE TEMPORARY VIEW lab_ai_support AS
SELECT c.hashed_email,p.predicted AS topic
FROM lab_cases c JOIN lab_predictions p USING(phrase_id)
WHERE (SELECT SUM(IFF(predicted=gold,1,0)) FROM lab_predictions)=12
AND (SELECT COUNT(*) FROM lab_predictions)=12;
SELECT s.topic, COUNT(*) AS people FROM lab_exposed e
JOIN lab_ai_support s ON e.hashed_email=s.hashed_email
GROUP BY s.topic HAVING COUNT(*) >= 10 ORDER BY people DESC, s.topic;
