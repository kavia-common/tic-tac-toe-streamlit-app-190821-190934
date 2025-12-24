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
