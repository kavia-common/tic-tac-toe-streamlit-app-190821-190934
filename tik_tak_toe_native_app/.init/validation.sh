#!/usr/bin/env bash
set -euo pipefail
# validation - start, probe server (workspace artifacts), capture evidence, and stop cleanly
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
cd "$WORKSPACE"
[ -f "$WORKSPACE/.env_workspace" ] && source "$WORKSPACE/.env_workspace"
VENV_PY="$WORKSPACE/.venv/bin/python"
# Preconditions
command -v curl >/dev/null || { echo "curl missing" >&2; exit 3; }
[ -x "$VENV_PY" ] || { echo "venv python missing at $VENV_PY" >&2; exit 2; }
# Ensure no leftover server
bash "$WORKSPACE/stop.sh" || true
# Start server
bash "$WORKSPACE/start.sh"
PORT=${PORT:-8501}
MAX=120
SECS=0
SLEEP=1
OK=0
PROBE_FILE="$WORKSPACE/streamlit_probe.html"
HOSTS="127.0.0.1 localhost"
# Probe loop with exponential backoff
while [ $SECS -le $MAX ]; do
  for HOST in $HOSTS; do
    HTTP_STATUS=$(curl -sS -w "%{http_code}" --max-time 4 "http://$HOST:$PORT/" -o "$PROBE_FILE" 2>/dev/null || true)
    if [ "$HTTP_STATUS" = "200" ]; then
      if grep -q "Tic-Tac-Toe - Minimal Shell" "$PROBE_FILE" >/dev/null 2>&1; then
        OK=1; break
      fi
    fi
  done
  [ $OK -eq 1 ] && break
  sleep $SLEEP
  SECS=$((SECS+SLEEP))
  SLEEP=$((SLEEP*2>8?8:SLEEP*2))
done
if [ $OK -ne 1 ]; then
  echo "Streamlit did not become ready within ${MAX}s" >&2
  echo "Last 200 lines of streamlit.log:" >&2
  tail -n 200 "$WORKSPACE/streamlit.log" 2>/dev/null || true
  echo "Pip install log (tail):" >&2
  tail -n 200 "$WORKSPACE/pip_install.log" 2>/dev/null || true
  bash "$WORKSPACE/stop.sh" || true
  exit 20
fi
# Save evidence snippet (first 200 bytes)
head -c 200 "$PROBE_FILE" > "$WORKSPACE/validation_response_head.txt" || true
# Stop server cleanly
bash "$WORKSPACE/stop.sh"
echo "validation_ok: $WORKSPACE/validation_response_head.txt"
