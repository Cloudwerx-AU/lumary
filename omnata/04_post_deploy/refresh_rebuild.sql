-- Refresh stream schemas and rebuild ALL normalized views, passing every stream name explicitly.
-- An empty ARRAY_CONSTRUCT() was observed to do nothing, and rebuilding only some views dropped
-- Session-dependent formula columns. Run after every deploy and, until Omnata fixes it, after scheduled runs.
USE ROLE &{DEPLOY_ROLE};

CALL OMNATA_SYNC_ENGINE.API.REFRESH_INBOUND_STREAM_SCHEMAS(
    '&{SYNC_SLUG}', 'main',
    (SELECT OBJECT_KEYS(INBOUND_STREAMS_CONFIGURATION:included_streams)
     FROM OMNATA_SYNC_ENGINE.DATA_VIEWS.SYNC WHERE SYNC_SLUG = '&{SYNC_SLUG}'));
SELECT TO_JSON($1) AS REFRESH_RESULT FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));

CALL OMNATA_SYNC_ENGINE.API.RECREATE_INBOUND_NORMALIZED_VIEWS(
    '&{SYNC_SLUG}', 'main',
    (SELECT OBJECT_KEYS(INBOUND_STREAMS_CONFIGURATION:included_streams)
     FROM OMNATA_SYNC_ENGINE.DATA_VIEWS.SYNC WHERE SYNC_SLUG = '&{SYNC_SLUG}'),
    TRUE);
SELECT TO_JSON($1) AS RECREATE_RESULT FROM TABLE(RESULT_SCAN(LAST_QUERY_ID()));
