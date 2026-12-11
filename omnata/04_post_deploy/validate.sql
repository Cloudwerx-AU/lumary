-- Post-deploy checks. Each query returns rows only when something is wrong, except the summary at the end.
USE ROLE &{DEPLOY_ROLE};

-- 1. Sync exists, is healthy, and has the expected stream count.
SELECT SYNC_SLUG, HEALTH_STATE,
       ARRAY_SIZE(OBJECT_KEYS(INBOUND_STREAMS_CONFIGURATION:included_streams)) AS STREAM_COUNT,
       &{EXPECTED_STREAM_COUNT} AS EXPECTED_STREAM_COUNT
FROM OMNATA_SYNC_ENGINE.DATA_VIEWS.SYNC
WHERE SYNC_SLUG = '&{SYNC_SLUG}'
  AND (HEALTH_STATE <> 'HEALTHY'
       OR ARRAY_SIZE(OBJECT_KEYS(INBOUND_STREAMS_CONFIGURATION:included_streams)) <> &{EXPECTED_STREAM_COUNT});

-- 2. Key Worker Appointment formula columns are present (query fails with "invalid identifier" if one is missing).
SELECT COUNT(*)                                     AS ROW_COUNT,
       COUNT("enrtcr__Session_Name__c")             AS SESSION_NAME,
       COUNT("enrtcr__Summary__c")                  AS SUMMARY,
       COUNT("enrtcr__Show_Start_Appointment__c")   AS SHOW_START_APPOINTMENT,
       COUNT("enrtcr__Worker_Assignment_Details__c") AS WORKER_ASSIGNMENT_DETAILS
FROM &{OMNATA_DATABASE}.&{NORMALIZED_SCHEMA}."&{SYNC_SLUG}_main_enrtcr__Worker_Appointment__c";

-- 3. Unsupported-formula warnings logged in the last hour (review; some are expected, e.g. IMAGE, $User).
SELECT REGEXP_SUBSTR(VALUE::string, 'Field (\\S+) on object (\\S+)', 1, 1, 'e', 0) AS FIELD_ON_OBJECT,
       REGEXP_SUBSTR(VALUE::string, 'unsupported formula: ([^.(]+)', 1, 1, 'e', 1)  AS REASON,
       MAX(TIMESTAMP) AS LAST_SEEN
FROM SNOWFLAKE.TELEMETRY.EVENTS
WHERE TIMESTAMP > DATEADD(hour, -1, CURRENT_TIMESTAMP())
  AND VALUE::string ILIKE '%unsupported formula%'
GROUP BY 1, 2
ORDER BY 1;
