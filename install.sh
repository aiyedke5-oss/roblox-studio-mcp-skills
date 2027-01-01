#!/usr/bin/env sh
set -eu
base=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
if [ ! -f "$base/scripts/install.py" ]; then
    echo "Extract the entire release ZIP first. Missing scripts/install.py." >&2
    exit 1
fi
if [ -z "${PYTHON:-}" ]; then
    if command -v python3 >/dev/null 2>&1; then
        PYTHON=python3
    else
        PYTHON=python
    fi
fi
if ! command -v "$PYTHON" >/dev/null 2>&1; then
    echo "Install Python 3.12 or newer, or set PYTHON to the interpreter path." >&2
    exit 1
fi
if [ "$#" -eq 0 ]; then set -- list; fi
exec "$PYTHON" -I -B "$base/scripts/install.py" "$@"
