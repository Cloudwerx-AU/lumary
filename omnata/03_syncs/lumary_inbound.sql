-- Creates or updates the Lumary Salesforce inbound sync. Idempotent: the same call updates an existing sync.
-- WARNING: any stream not in &{STREAM_ARRAY} is removed from the sync. STREAM_ARRAY is generated from streams.txt by deploy.sh.
USE ROLE &{DEPLOY_ROLE};

CALL OMNATA_SYNC_ENGINE.API.CONFIGURE_OMNATA_INBOUND_SYNC(
    SYNC_SLUG          => '&{SYNC_SLUG}',
    SYNC_NAME          => '&{SYNC_NAME}',
    CONNECTION_SLUG    => '&{CONNECTION_SLUG}'::VARIANT,
    STREAM_NAMES       => &{STREAM_ARRAY},
    SYNC_STRATEGY      => 'Incremental'::VARIANT,
    STORAGE_BEHAVIOUR  => 'merge'::VARIANT,
    SYNC_PARAMETERS    => OBJECT_CONSTRUCT(
        'include_formula_fields',       'True',
        'currency_rounding',            'False',
        'incremental_timestamp_offset', '0'
    ),
    SYNC_SCHEDULE      => OBJECT_CONSTRUCT(
        'mode',                'snowflake_task',
        'sync_frequency',      '&{SYNC_CRON}',
        'sync_frequency_name', '&{SYNC_FREQUENCY_NAME}',
        'warehouse',           '&{WAREHOUSE}',
        'time_limit_mins',     &{TIME_LIMIT_MINS}
    ),
    INBOUND_STORAGE_LOCATION => OBJECT_CONSTRUCT(
        'raw_database',        '&{OMNATA_DATABASE}',
        'raw_schema',          '&{RAW_SCHEMA}',
        'raw_object',          '{{sync_slug}}_{{branch_name}}_{{stream_name}}',
        'normalized_database', '&{OMNATA_DATABASE}',
        'normalized_schema',   '&{NORMALIZED_SCHEMA}',
        'normalized_object',   '{{sync_slug}}_{{branch_name}}_{{stream_name}}'
    ),
    RAISE_ERRORS       => TRUE
);
