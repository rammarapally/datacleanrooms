-- Account A only. Execute in sections. New, authorized Enterprise sandbox.
USE ROLE SAMOOHA_APP_ROLE;
USE SECONDARY ROLES NONE;
USE WAREHOUSE APP_WH;
SELECT CURRENT_ORGANIZATION_NAME() || '.' || CURRENT_ACCOUNT_NAME() AS account_id;
-- Stop if the database already exists. Use a fresh, dedicated name throughout.
CREATE DATABASE SUPPORT_OVERLAP_A;
CREATE SCHEMA SUPPORT_OVERLAP_A.LAB;
CREATE TABLE SUPPORT_OVERLAP_A.LAB.EXPOSURES AS
WITH people AS (
 SELECT ROW_NUMBER() OVER (ORDER BY SEQ4()) AS i FROM TABLE(GENERATOR(ROWCOUNT=>48))
)
SELECT BASE64_ENCODE(SHA2_BINARY('demo' || i || '@example.invalid',256)) AS hashed_email
FROM people;
-- Require 48,48 before registering.
SELECT COUNT(*),COUNT(DISTINCT hashed_email) FROM SUPPORT_OVERLAP_A.LAB.EXPOSURES;

CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.REGISTRY.REGISTER_DATA_OFFERING($$
api_version: 2.0.0
spec_type: data_offering
version: v1
name: lab_exposures
datasets:
  - alias: exposures
    data_object_fqn: SUPPORT_OVERLAP_A.LAB.EXPOSURES
    object_class: custom
    allowed_analyses: template_only
    schema_and_template_policies:
      hashed_email:
        category: join_standard
        column_type: hashed_email_b64_encoded
$$);

-- Save the returned offering ID, then the template ID below.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.REGISTRY.REGISTER_TEMPLATE($$
api_version: 2.0.0
spec_type: template
name: lab_topic_counts
version: v1
type: sql_analysis
description: Return matched support themes with at least ten unique input people per group.
template: |
  SELECT p1.topic, COUNT(*) AS people
  FROM IDENTIFIER({{ source_table[0] }}) AS p
  JOIN IDENTIFIER({{ source_table[1] }}) AS p1
    ON p.hashed_email_b64_encoded = p1.hashed_email_b64_encoded
  GROUP BY p1.topic
  HAVING COUNT(*) >= 10
$$);

-- Replace all angle-bracket tokens in a PRIVATE copy. A is the only runner.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.INITIALIZE($$
api_version: 2.0.0
spec_type: collaboration
name: support_overlap_lab
owner: brand
collaborator_identifier_aliases:
  brand: <ORG.ACCOUNT_A>
  partner: <ORG.ACCOUNT_B>
analysis_runners:
  brand:
    data_providers:
      brand:
        data_offerings:
          - id: '<A_OFFERING_ID>'
      partner:
        data_offerings: []
    templates:
      - id: '<A_TEMPLATE_ID>'
$$, 'APP_WH');
-- Wait for JOINED before B reviews the invitation.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.GET_STATUS('support_overlap_lab');
