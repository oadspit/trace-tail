#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
TRACE="$ROOT_DIR/bin/trace-tail"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

cat > "$TMP_DIR/sample.jsonl" <<'JSONL'
{"timestamp":"2025-02-01T10:00:00Z","level":"info","event":"start","service":"api","duration_ms":12,"message":"ready"}
{"timestamp":"2025-02-01T10:00:01Z","level":"debug","event":"cache.hit","service":"api","duration_ms":1,"message":"hit"}
{"timestamp":"2025-02-01T10:00:02Z","level":"error","event":"request.failed","service":"api","duration_ms":500,"message":"boom"}
not json
JSONL

out=$("$TRACE" --limit 5 < "$TMP_DIR/sample.jsonl" 2>/dev/null)
lines=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
[[ $lines -eq 2 ]]
[[ $out == *"event=start"* ]]
[[ $out == *"event=request.failed"* ]]
[[ $out != *"event=cache.hit"* ]]

limited=$("$TRACE" --limit 1 < "$TMP_DIR/sample.jsonl" 2>/dev/null)
[[ $(printf '%s\n' "$limited" | wc -l | tr -d ' ') -eq 1 ]]
[[ $limited == *"event=start"* ]]

selected=$("$TRACE" --fields event,service < "$TMP_DIR/sample.jsonl" 2>/dev/null)
[[ $selected == *"event=start"* ]]
[[ $selected == *"service=api"* ]]
[[ $selected != *"duration_ms"* ]]

error_out=$("$TRACE" --min-level error < "$TMP_DIR/sample.jsonl" 2>&1)
[[ $error_out == *"event=request.failed"* ]]
[[ $error_out != *"event=start"* ]]

if "$TRACE" --limit 0 < "$TMP_DIR/sample.jsonl" >/dev/null 2>&1; then
  printf 'limit zero should fail\n' >&2
  exit 1
fi

printf 'ok\n'
