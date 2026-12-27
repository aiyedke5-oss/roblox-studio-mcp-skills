#!/usr/bin/env sh
set -eu
base=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
if [ "$#" -eq 0 ]; then set -- list; fi
exec "${PYTHON:-python3}" -I "$base/scripts/install.py" "$@"
