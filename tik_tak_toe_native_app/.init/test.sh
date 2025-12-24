#!/usr/bin/env bash
set -euo pipefail

# Workspace from container context
WORKSPACE="/home/kavia/workspace/code-generation/tic-tac-toe-streamlit-app-190821-190934/tik_tak_toe_native_app"
cd "$WORKSPACE"

# Create lightweight pytest
cat > "$WORKSPACE/test_basic.py" <<'PY'
import sys
import streamlit as st

def test_python_version():
    assert sys.version_info.major == 3 and sys.version_info.minor >= 10

def test_streamlit_importable():
    assert hasattr(st, 'write')
PY

VENV_PY="$WORKSPACE/.venv/bin/python"
if [ ! -x "$VENV_PY" ]; then
  echo "venv python missing at $VENV_PY" >&2
  exit 2
fi

# Run pytest via venv python, show concise output
"$VENV_PY" -m pytest -q "$WORKSPACE/test_basic.py"
