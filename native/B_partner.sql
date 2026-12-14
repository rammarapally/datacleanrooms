-- Account B only. Use the same role and session for preparation and linking.
USE ROLE SAMOOHA_APP_ROLE;
USE SECONDARY ROLES NONE;
USE WAREHOUSE APP_WH;
SELECT CURRENT_ORGANIZATION_NAME() || '.' || CURRENT_ACCOUNT_NAME() AS account_id;
-- Stop on any naming collision.
CREATE DATABASE SUPPORT_OVERLAP_B;
CREATE SCHEMA SUPPORT_OVERLAP_B.LAB;
USE SCHEMA SUPPORT_OVERLAP_B.LAB;
-- Run ONLY the lab_phrases, INSERT, lab_cases and lab_support statements
-- from 01 here. Omit exposures. For AI labels run the CREATE and evaluation
-- statements from 02 through lab_ai_support and check 12/12 before switching.
-- Store exactly two fields. Default is the reproducible, labeled baseline.
CREATE TABLE SUPPORT_OVERLAP_B.LAB.TOPICS AS
SELECT hashed_email,topic FROM lab_support;
-- For the AI variant, replace lab_support above with lab_ai_support BEFORE creating.
-- Require 44,44,44. Never proceed after a failed check.
SELECT COUNT(*), COUNT(DISTINCT hashed_email),
       SUM(IFF(topic IN ('coverage','billing','setup'),1,0))
FROM SUPPORT_OVERLAP_B.LAB.TOPICS;

-- Review owner identity, fixed template, allowed runners and data before joining.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.VIEW_COLLABORATIONS();
SET room = '<SOURCE_NAME_FROM_INVITATION>';
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.REVIEW($room,'<ORG.ACCOUNT_A>');
-- Pause for review. Continue only with the expected synthetic collaboration.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.JOIN($room);
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.GET_STATUS($room);
-- Wait for JOINED.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.REGISTRY.REGISTER_DATA_OFFERING($$
api_version: 2.0.0
spec_type: data_offering
version: v1
name: lab_topics
datasets:
  - alias: topics
    data_object_fqn: SUPPORT_OVERLAP_B.LAB.TOPICS
    object_class: custom
    allowed_analyses: template_only
    schema_and_template_policies:
      hashed_email:
        category: join_standard
        column_type: hashed_email_b64_encoded
      topic:
        category: passthrough
$$);
-- Substitute the returned B ID. No auto-approval or raw notes.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.LINK_DATA_OFFERING(
 $room, '<B_OFFERING_ID>', ['brand']);
