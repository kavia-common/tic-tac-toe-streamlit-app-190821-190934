#!/usr/bin/env bash
set -euo pipefail
# install: install pinned Python packages into workspace venv with retries and diagnostic logs
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
cd "$WORKSPACE"
VENV_PY="$WORKSPACE/.venv/bin/python"
[ -x "$VENV_PY" ] || { echo "venv python missing at $VENV_PY" >&2; exit 2; }
PIP_LOG="$WORKSPACE/pip_install.log"
# upgrade pip in venv (consistent, non-fatal)
"$VENV_PY" -m pip install --upgrade pip --disable-pip-version-check >"$WORKSPACE/pip_upgrade.log" 2>&1 || true
# retry loop with captured logs
MAX_TRIES=2
TRY=1
while [ $TRY -le $MAX_TRIES ]; do
  if "$VENV_PY" -m pip install --no-cache-dir --disable-pip-version-check -r "$WORKSPACE/requirements.txt" >"$PIP_LOG" 2>&1; then
    break
  fi
  if [ $TRY -eq $MAX_TRIES ]; then
    echo "pip install failed after $MAX_TRIES attempts; see $PIP_LOG" >&2
    echo "---- last 200 lines of $PIP_LOG ----" >&2
    tail -n 200 "$PIP_LOG" >&2 || true
    exit 10
  fi
  sleep $((TRY * 2))
  TRY=$((TRY+1))
done
# Validate imports and print versions
"$VENV_PY" - <<'PY'
import sys
try:
    import streamlit as st
    import pytest
    print('streamlit', st.__version__)
    print('python', sys.version.split()[0])
except Exception as e:
    raise SystemExit('Import validation failed: '+str(e))
PY
