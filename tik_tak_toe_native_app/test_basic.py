import sys
import streamlit as st

def test_python_version():
    assert sys.version_info.major == 3 and sys.version_info.minor >= 10

def test_streamlit_importable():
    assert hasattr(st, 'write')
