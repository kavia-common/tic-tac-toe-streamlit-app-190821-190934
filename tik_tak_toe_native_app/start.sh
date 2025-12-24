#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
cd "$WORKSPACE"
[ -f "$WORKSPACE/.env_workspace" ] && source "$WORKSPACE/.env_workspace"
VENV_PY="$WORKSPACE/.venv/bin/python"
[ -x "$VENV_PY" ] || { echo "venv python not found at $VENV_PY" >&2; exit 2; }
PORT=${PORT:-8501}
export PORT STREAMLIT_SERVER_ENABLECORS
LOG="$WORKSPACE/streamlit.log"
PIDFILE="$WORKSPACE/streamlit.pid"
# Start server in background; nohup to survive session but run venv python directly
nohup "$VENV_PY" -m streamlit run "$WORKSPACE/app.py" --server.port="$PORT" --server.headless=true --server.address=0.0.0.0 >"$LOG" 2>&1 &
PID=$!
echo "$PID" > "$PIDFILE"
# basic check: PID exists
if ! ps -p "$PID" >/dev/null 2>&1; then
  echo "Streamlit wrapper PID $PID not running; check $LOG" >&2; exit 3
fi
