#!/usr/bin/env bash
# Shared setup for deploy.sh and post_deploy.sh: loads the env file, builds the stream array and snow -D variables.
# Portable to macOS's default bash 3.2 (no mapfile).

load_env() {
  local env_file="$1"
  set -a; source "$env_file"; set +a

  STREAMS=()
  while IFS= read -r line; do
    line="${line%%#*}"
    line="$(printf '%s' "$line" | tr -d '[:space:]')"
    [ -z "$line" ] && continue
    [[ "$line" =~ ^[A-Za-z0-9_]+$ ]] || { echo "invalid stream name: $line" >&2; exit 1; }
    STREAMS+=("$line")
  done < 03_syncs/streams.txt

  STREAM_ARRAY="[$(printf "'%s'," "${STREAMS[@]}" | sed 's/,$//')]"
  EXPECTED_STREAM_COUNT="${#STREAMS[@]}"

  VARS=(
    -D "DEPLOY_ROLE=${DEPLOY_ROLE}" -D "WAREHOUSE=${WAREHOUSE}"
    -D "SYNC_SLUG=${SYNC_SLUG}" -D "SYNC_NAME=${SYNC_NAME}" -D "CONNECTION_SLUG=${CONNECTION_SLUG}"
    -D "SYNC_CRON=${SYNC_CRON}" -D "SYNC_FREQUENCY_NAME=${SYNC_FREQUENCY_NAME}" -D "TIME_LIMIT_MINS=${TIME_LIMIT_MINS}"
    -D "OMNATA_DATABASE=${OMNATA_DATABASE}" -D "RAW_SCHEMA=${RAW_SCHEMA}" -D "NORMALIZED_SCHEMA=${NORMALIZED_SCHEMA}"
    -D "CURATED_DATABASE=${CURATED_DATABASE}" -D "CURATED_SCHEMA=${CURATED_SCHEMA}"
    -D "STREAM_ARRAY=${STREAM_ARRAY}" -D "EXPECTED_STREAM_COUNT=${EXPECTED_STREAM_COUNT}"
  )
}

run_sql() {
  echo "==> $1"
  if [ "${DRY_RUN:-false}" = true ]; then return; fi
  snow sql --connection "$SNOW_CONNECTION" -f "$1" "${VARS[@]}"
}
