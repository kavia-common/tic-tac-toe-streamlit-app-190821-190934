#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
mkdir -p "$WORKSPACE" && cd "$WORKSPACE"
# Minimal defensive app.py (idempotent)
cat > "$WORKSPACE/app.py" <<'PY'
try:
    import streamlit as st
except Exception:
    # Keep a clear failure mode if streamlit missing
    raise
st.set_page_config(page_title="Tic-Tac-Toe (minimal)")
st.title("Tic-Tac-Toe - Minimal Shell")
st.write("This is a minimal placeholder for the tic-tac-toe Streamlit app.")
# Placeholder for file-based persistence (e.g., sqlite or json) if needed
# Example: use st.session_state and write to a local file under workspace
board = [['' for _ in range(3)] for _ in range(3)]
for r in range(3):
    cols = st.columns(3)
    for c in range(3):
        cols[c].button(board[r][c] or ' ', key=f"{r}-{c}")
PY
# requirements pinned
cat > "$WORKSPACE/requirements.txt" <<'REQ'
streamlit==1.30.0
pytest==7.4.0
REQ
# start.sh - use venv python to run streamlit so PID is the server
cat > "$WORKSPACE/start.sh" <<'SH'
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
SH
chmod +x "$WORKSPACE/start.sh"
# stop.sh - verify PID matches streamlit before killing
cat > "$WORKSPACE/stop.sh" <<'SH'
#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
PIDFILE="$WORKSPACE/streamlit.pid"
if [ -f "$PIDFILE" ]; then
  PID=$(cat "$PIDFILE" 2>/dev/null || true)
  if [ -z "$PID" ]; then rm -f "$PIDFILE"; exit 0; fi
  if ! ps -p "$PID" >/dev/null 2>&1; then rm -f "$PIDFILE"; exit 0; fi
  # verify cmdline contains 'streamlit' or 'python' and 'streamlit'
  CMDLINE=""
  if [ -r "/proc/$PID/cmdline" ]; then
    CMDLINE=$(tr '\0' ' ' < /proc/$PID/cmdline || true)
  else
    CMDLINE=$(ps -o args= -p "$PID" 2>/dev/null || true)
  fi
  echo "$CMDLINE" | grep -qi "streamlit" || { echo "PID $PID does not appear to be a streamlit process; aborting to avoid killing unrelated process" >&2; exit 4; }
  kill "$PID" || true
  T=0
  while ps -p "$PID" >/dev/null 2>&1 && [ $T -lt 10 ]; do sleep 1; T=$((T+1)); done
  if ps -p "$PID" >/dev/null 2>&1; then
    kill -9 "$PID" || true
    sleep 1
  fi
  if ps -p "$PID" >/dev/null 2>&1; then
    echo "Failed to terminate PID $PID" >&2; exit 5
  fi
  rm -f "$PIDFILE" || true
fi
SH
chmod +x "$WORKSPACE/stop.sh"
