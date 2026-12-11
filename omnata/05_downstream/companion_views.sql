-- Curated Worker Appointment view: all normalized columns plus fields Omnata can't calculate,
-- taken from the raw Salesforce value. Remove a field here if Omnata later adds it to the normalized view
-- (otherwise this view fails with a duplicate column name).
USE ROLE &{DEPLOY_ROLE};

CREATE OR REPLACE VIEW &{CURATED_DATABASE}.&{CURATED_SCHEMA}.WORKER_APPOINTMENT AS
SELECT
    n.*,
    n."OMNATA_RAW_RECORD":"enrtcr__Appointment_Details__c"::string       AS "enrtcr__Appointment_Details__c",   -- 2-level lookup, unsupported
    n."OMNATA_RAW_RECORD":"enrtcr__Site_Name__c"::string                 AS "enrtcr__Site_Name__c",             -- needs enrtcr__Site__c stream
    n."OMNATA_RAW_RECORD":"enrtcr__Welfare_Prompt__c"::string            AS "enrtcr__Welfare_Prompt__c",        -- IMAGE(), unsupported
    n."OMNATA_RAW_RECORD":"enrtcr__Worker_Is_Logged_In_User__c"::boolean AS "enrtcr__Worker_Is_Logged_In_User__c" -- $User, unsupported
FROM &{OMNATA_DATABASE}.&{NORMALIZED_SCHEMA}."&{SYNC_SLUG}_main_enrtcr__Worker_Appointment__c" n;
