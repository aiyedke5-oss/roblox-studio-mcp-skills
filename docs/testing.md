# Test the three-skill package

Use Python 3.12 or newer and Git. The [CI workflow](../.github/workflows/validate.yml) pins the dependencies and runs on Windows and Linux. Use an isolated Python environment and install the QA tools into a fresh directory.

```sh
python3 -m pip install --require-hashes -r .github/workflows/qa-requirements.txt
python3 scripts/toolchain.py .scratch/tools
```

Add `.scratch/tools` to PATH. PowerShell 7 is required for wrapper tests.

```sh
python3 scripts/validate.py
python3 -m unittest discover -s tests -v
python3 scripts/release.py --check
```

For an upgrade check, run `python3 scripts/release.py --check-migrations` with the previous tags available. Run `python3 scripts/check_discovery.py --client both` with Codex CLI and Claude Code on PATH. This uses temporary projects and leaves personal installations alone. Check the Claude manifests with `claude plugin validate .claude-plugin/plugin.json` and `claude plugin validate .claude-plugin/marketplace.json`.

The validator checks the exact catalog, portable file paths, reference links, reviewed artwork and skill metadata. It scans the working files and compiles any Luau files or Markdown examples it finds. See [Studio checks](../tests/README.md) for live evidence and [archive verification](releasing.md) for migration coverage.
