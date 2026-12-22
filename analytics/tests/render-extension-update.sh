#!/bin/sh

set -eu

chart_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
temporary_dir=$(mktemp -d)
trap 'rm -rf "$temporary_dir"' EXIT INT TERM

helm template analytics "$chart_dir" >"$temporary_dir/default.yaml"
if grep -q 'ALTER EXTENSION timescaledb UPDATE' "$temporary_dir/default.yaml"; then
    echo "Extension update hook rendered while disabled" >&2
    exit 1
fi

helm template analytics "$chart_dir" \
    --set timescaledb.extensionUpdate.enabled=true \
    >"$temporary_dir/enabled.yaml"
grep -q 'ALTER EXTENSION timescaledb UPDATE' "$temporary_dir/enabled.yaml"
grep -q 'for database in "$POSTGRES_DB" template1' "$temporary_dir/enabled.yaml"
grep -q 'installed.extversion.*available.default_version' "$temporary_dir/enabled.yaml"

if helm template analytics "$chart_dir" \
    --set timescaledb.extensionUpdate.enabled=true \
    --set timescaledb.lifecycle.postStart.exec.command[0]=true \
    >"$temporary_dir/conflict.yaml" 2>"$temporary_dir/conflict.err"; then
    echo "Extension updater accepted a conflicting custom lifecycle" >&2
    exit 1
fi
grep -q 'cannot be combined with timescaledb.lifecycle' "$temporary_dir/conflict.err"

echo "TimescaleDB extension update rendering OK."
