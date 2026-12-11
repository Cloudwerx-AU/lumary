#!/usr/bin/env bash
# Run after the sync has completed a run: refresh schemas, rebuild all views, deploy companion views, validate.
# Usage: ./post_deploy.sh env/<account>.env [--dry-run]
set -euo pipefail
cd "$(dirname "$0")"
source ./lib.sh

ENV_FILE="${1:?usage: ./post_deploy.sh env/<account>.env [--dry-run]}"
DRY_RUN=false
[ "${2:-}" = "--dry-run" ] && DRY_RUN=true

load_env "$ENV_FILE"
run_sql 04_post_deploy/refresh_rebuild.sql
run_sql 05_downstream/companion_views.sql
run_sql 04_post_deploy/validate.sql
