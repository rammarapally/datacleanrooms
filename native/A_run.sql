USE ROLE SAMOOHA_APP_ROLE;
USE SECONDARY ROLES NONE;
USE WAREHOUSE APP_WH;
SET room = 'support_overlap_lab';
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.GET_STATUS($room);
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.VIEW_DATA_OFFERINGS($room);
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.VIEW_TEMPLATES($room);
-- Wait for both offerings. Use TEMPLATE_VIEW_NAME in the order shown.
CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.RUN($room,$$
api_version: 2.0.0
spec_type: analysis
description: Count matched people by support theme.
template: '<A_TEMPLATE_ID>'
template_configuration:
  view_mappings:
    source_tables:
      - '<EXPOSURES_TEMPLATE_VIEW_NAME>'
      - '<TOPICS_TEMPLATE_VIEW_NAME>'
$$);
-- Expected unordered result for the fixture is coverage 24 and billing 12.
-- Teardown is manual, owner only, after evidence capture. Check the name.
-- CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.TEARDOWN($room);
-- CALL SAMOOHA_BY_SNOWFLAKE_LOCAL_DB.COLLABORATION.GET_STATUS($room);
-- At LOCAL_DROP_PENDING repeat the TEARDOWN call. See README for remaining cleanup.
