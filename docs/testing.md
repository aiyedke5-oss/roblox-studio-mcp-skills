# Test the three-skill package

Use Python 3.12 or newer and Git. The [CI workflow](../.github/workflows/validate.yml) pins the dependencies and runs on Windows and Linux. Use an isolated Python environment and install the QA tools into a fresh directory.

```sh
python3 -m pip install --require-hashes -r .github/workflows/qa-requirements.txt
python3 scripts/toolchain.py .scratch/tools
```

Add `.scratch/tools` to PATH. PowerShell 7 is required for wrapper tests. NumPy enables the optional Nova rebuild test. The generator also accepts Zstandard for compression.

```sh
python3 scripts/validate.py
python3 -m unittest discover -s tests -v
python3 scripts/release.py --check
```

The validator checks the exact catalog, portable file paths, reference links, reviewed artwork and skill metadata. It compiles Luau including Markdown examples, analyzes selected pure modules, runs geometry and timing checks and scans the working files. See [Studio checks](../tests/README.md) for live evidence and [archive verification](releasing.md) for migration coverage.
