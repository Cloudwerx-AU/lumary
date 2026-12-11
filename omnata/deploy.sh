#!/usr/bin/env bash
# Deploy the Lumary Omnata sync configuration to the account in an env file.
# Usage: ./deploy.sh env/<account>.env [--with-grants] [--dry-run]
# Requires the Snowflake CLI (snow). App installs and connections are manual: see 01_connections/README.md.
set -euo pipefail
cd "$(dirname "$0")"
source ./lib.sh

ENV_FILE="${1:?usage: ./deploy.sh env/<account>.env [--with-grants] [--dry-run]}"
shift
WITH_GRANTS=false
DRY_RUN=false
for arg in "$@"; do
  case "$arg" in
    --with-grants) WITH_GRANTS=true ;;
    --dry-run) DRY_RUN=true ;;
    *) echo "unknown option: $arg" >&2; exit 1 ;;
  esac
done

load_env "$ENV_FILE"
echo "Deploying ${SYNC_SLUG} via connection ${SNOW_CONNECTION} with ${EXPECTED_STREAM_COUNT} streams"
$DRY_RUN && echo "STREAM_NAMES => ${STREAM_ARRAY}"

if $WITH_GRANTS; then run_sql 00_prereqs/grants.sql; fi
run_sql 03_syncs/lumary_inbound.sql

cat <<EOF

Sync configured. Next steps:
  1. Run the sync (Omnata UI > Run now) and wait for it to finish.
  2. ./post_deploy.sh ${ENV_FILE}   # refresh schemas, rebuild all views, companion views, validate
EOF
