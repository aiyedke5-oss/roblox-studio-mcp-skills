"""Optionally check actual Codex skill enumeration without starting a model session."""

import json
import os
from pathlib import Path
import queue
import shutil
import subprocess
import sys
import tempfile
import threading
import time

if __package__:
    from . import install
else:
    import install


def verify(entry, destination, names):
    wanted = set(names)
    seen = set()
    for item in entry["skills"]:
        name = item["name"]
        if item["scope"] != "repo":
            continue
        if name not in wanted:
            raise ValueError("Unexpected project skill")
        expected = destination / name / "SKILL.md"
        if (name in seen or not item["enabled"] or
                not expected.is_file() or Path(item["path"]).resolve() != expected.resolve()):
            raise ValueError("Unexpected, duplicate or disabled project skill")
        seen.add(name)
    if entry["errors"] or seen != wanted:
        raise ValueError(f"Skill discovery failed, matched {len(seen)} of {len(wanted)}")
    return len(seen)


def probe(binary, workspace, env, destination, names):
    replies = queue.Queue(maxsize=128)
    with subprocess.Popen(
        [binary, "app-server", "--stdio"], cwd=workspace, env=env,
        stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
        encoding="utf8", errors="strict", bufsize=1,
    ) as proc:
        def read():
            for line in proc.stdout:
                try:
                    replies.put_nowait(line)
                except queue.Full:
                    break

        def send(method, payload, serial=None):
            message = {"method": method, "params": payload}
            if serial is not None:
                message["id"] = serial
            proc.stdin.write(json.dumps(message) + "\n")
            proc.stdin.flush()
            if serial is None:
                return None
            end = time.monotonic() + 15
            while time.monotonic() < end:
                try:
                    msg = json.loads(replies.get(timeout=max(0.01, end - time.monotonic())))
                except queue.Empty:
                    break
                if msg.get("id") == serial:
                    if "result" not in msg:
                        raise ValueError(f"Local app server rejected {method}")
                    return msg["result"]
            raise TimeoutError(f"No local reply for {method}")

        reader = threading.Thread(target=read, daemon=True)
        reader.start()
        try:
            send("initialize", {"clientInfo": {"name": "skill_check", "version": "1"}}, 1)
            send("initialized", {})
            result = send("skills/list", {"cwds": [str(workspace)], "forceReload": True}, 2)
            entry, = result["data"]
            if Path(entry["cwd"]).resolve() != workspace.resolve():
                raise ValueError("App server returned the wrong workspace")
            return verify(entry, destination, names)
        finally:
            proc.stdin.close()
            try:
                proc.wait(timeout=4)
            except subprocess.TimeoutExpired:
                proc.kill()
                proc.wait()
            reader.join(timeout=2)


def main():
    binary = shutil.which("codex")
    if not binary:
        raise SystemExit("Codex CLI is required for this optional enumeration check")
    with tempfile.TemporaryDirectory(prefix="skill-discovery-") as tmp:
        base = Path(tmp).resolve()
        home, project = base / "home", base / "project"
        for folder in (home, project, project / ".git"):
            folder.mkdir()
        env = {key: value for key, value in os.environ.items()
               if key.upper() in {"SYSTEMROOT", "SYSTEMDRIVE", "WINDIR", "PATH", "PATHEXT", "TEMP", "TMP", "LANG"}}
        for key in ("HOME", "USERPROFILE", "APPDATA", "LOCALAPPDATA", "XDG_CONFIG_HOME", "CODEX_HOME"):
            env[key] = str(home)
        destination = project / ".agents" / "skills"
        # The CLI may warn about optional helper aliases in a temporary home.
        # Those local paths are unnecessary for the discovery record.
        version = subprocess.check_output([binary, "--version"], cwd=project, env=env,
                                          text=True, stderr=subprocess.PIPE, timeout=10)
        print(version.strip())
        for names in (("roblox-gui-design",), install.NAMES):
            subprocess.run(
                [sys.executable, "-I", "-B", Path(install.__file__).resolve(), "install", "--root", destination,
                 *(["--skill", names[0]] if len(names) == 1 else [])],
                cwd=project, check=True, capture_output=True,
            )
            count = probe(binary, project, env, destination, names)
            print(f"Discovered {count}/{len(names)} enabled project skills at the expected paths")


if __name__ == "__main__":
    main()
