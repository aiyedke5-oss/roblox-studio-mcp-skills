"""Negative controls and offline replay of separately recorded Studio evidence."""

from copy import deepcopy
import importlib.util
import json
from pathlib import Path
import re
import runpy
import subprocess
import sys
import tempfile
import unittest
from xml.etree import ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
SCRIPTS = ROOT / "skills/mcp-playtest-debugger/scripts"
CLI = SCRIPTS / "qa.py"
spec = importlib.util.spec_from_file_location("qa", CLI)
qa = importlib.util.module_from_spec(spec)
spec.loader.exec_module(qa)


def fixture(**data):
    return {
        "schema": 1,
        "id": "control",
        "environment": {"mode": "mock", "side": "Offline"},
        **data,
    }


def call(*args, code=0):
    result = subprocess.run([sys.executable, "-B", CLI, *args], capture_output=True, timeout=20)
    if result.returncode != code:
        raise AssertionError(f"Unexpected status {result.returncode}: {result.stderr[:300]}")
    return result.stdout.decode("utf8")


class QaTest(unittest.TestCase):
    def test_read_only_connection_snapshot(self):
        tools = {"inspect_instance": "model, studio_id, path"}
        session = {"studio": "A", "place": "Island", "models": ["Edit"], "tools": dict(tools)}
        data = fixture(connection={"studio": "A", "place": "Island", "model": "Edit",
                                   "required": tools, "sessions": [session]})
        self.assertEqual(qa.evaluate(data)["counts"]["PASS"], 2)
        session["tools"]["inspect_instance"] = "studio, target"
        self.assertEqual(qa.evaluate(data)["checks"][-1]["classification"], "unsupported check")
        session["models"] = ["Server", "Client"]
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 1)
        session["place"] = "Different"
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 1)
        session["place"] = None
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 1)
        data["connection"]["sessions"].append(session)
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 1)
        data["connection"]["sessions"].clear()
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 1)

    def test_partial_runtime_window(self):
        event = {"id": "activate", "path": "Shop.Buy", "perAttempt": 1, "count": 2}
        observation = dict(complete=True, attempts=2, errors=[], events=[event])
        data = fixture(runtime=observation)
        self.assertEqual(qa.evaluate(data)["counts"]["PASS"], 2)
        observation.update(complete=False)
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 2)
        event["count"] = 3
        observation["errors"].append(dict(path="Shop", line=4, kind="nil-index", count=1))
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 2)
        observation.update(attempts=0)
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 2)

    def run_mock(self, file, replacements):
        wrapper = (ROOT / "tests" / file).read_text(encoding="utf8")
        for key, source in replacements.items():
            self.assertEqual(wrapper.count(key), 1)
            text = source.read_text(encoding="utf8")
            if source.suffix == ".md":
                examples = re.findall(r"```luau\n(.*?)\n```", text, re.DOTALL)
                self.assertEqual(len(examples), 1)
                text = examples[0]
            wrapper = wrapper.replace(key, text)
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / file
            path.write_text(wrapper, encoding="utf8")
            subprocess.run(["luau", path], check=True, timeout=15)

    def test_mock_capture(self):
        self.run_mock("qa_capture.luau", {"-- CAPTURE_BODY": SCRIPTS / "Capture.luau"})

    def test_world_queries_and_leash(self):
        self.run_mock("qa_world.luau", {
            "-- WORLD_BODY": ROOT / "skills/safe-mcp-world-building/scripts/WorldAudit.luau",
            "-- LEASH_BODY": ROOT / "skills/roblox-npc-pathfinding/assets/templates/Leash.luau",
        })

    def test_documented_coast_and_wake_examples(self):
        world = ROOT / "skills/safe-mcp-world-building"
        vfx = ROOT / "skills/roblox-vfx"
        self.run_mock("qa_templates.luau", {
            "-- COAST_SOURCE": world / "assets/templates/Coast.luau",
            "-- COAST_DOC": world / "references/coast.md",
            "-- WAKE_SOURCE": vfx / "assets/templates/Wake.luau",
            "-- WAKE_DOC": vfx / "references/wake.md",
            "-- BUDGET_SOURCE": vfx / "assets/templates/BurstBudget.luau",
        })

    def test_scan_evidence_and_partial_coverage(self):
        data = fixture(
            scan={
                "metrics": {"scanned": 156, "parts": 68},
                "partial": True,
                "issues": [
                    {"code": "ROTATED", "path": "HUD#3", "actual": "rotation"},
                    {"code": "TEXT", "path": "HUD#6", "actual": "TextFits false"},
                ],
            },
            budgets={"parts": 50, "scanned": 200, "emissionRate": 30},
        )
        result = qa.evaluate(data)
        self.assertEqual(result["counts"], {"PASS": 0, "FAIL": 1, "WARNING": 1, "NOT RUN": 4})
        self.assertEqual(result["checks"][1]["classification"], "unsupported check")
        data["scan"]["issues"][0]["code"] = "ACTION"
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 2)
        data["scan"]["partial"] = False
        data["budgets"]["parts"] = 68
        self.assertEqual(qa.evaluate(data)["counts"]["PASS"], 3)

    def test_distinguishes_replay_failures_unknown_trigger_and_explicit_false(self):
        data = fixture(
            grants=[{"path": "Ledger", "before": 0, "amount": 5, "after": 5, "replay": 5}],
            assertions=[
                {"id": "alive", "path": "A", "attempts": 1, "expected": False, "actual": False},
                {"id": "tap", "path": "B", "attempts": 0, "expected": 1, "actual": 1},
                {"id": "type", "path": "C", "attempts": 1, "expected": True, "actual": 1},
            ],
        )
        self.assertEqual(qa.evaluate(data)["counts"], {"PASS": 2, "FAIL": 1, "WARNING": 0, "NOT RUN": 1})
        grant = data["grants"][0]
        del grant["replay"]
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 2)
        grant["replay"] = 10
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 2)
        grant["amount"] = 2**53
        with self.assertRaises(ValueError):
            qa.evaluate(data)

    def test_progression_cycle_route_and_outliers(self):
        data = fixture(
            flow={"start": "hunt", "edges": {"hunt": ["rest", "claim"], "rest": ["rest"]},
                  "terminal": ["claim"], "trace": ["hunt", "rest", "claim"]},
            frames=[10] * 18 + [20, 120], budgetMs=20, cycles={"connections": [3, 4, 5]},
        )
        result = qa.evaluate(data)
        self.assertEqual(result["counts"], {"PASS": 0, "FAIL": 2, "WARNING": 2, "NOT RUN": 0})
        self.assertEqual(result["metrics"]["overBudget"], 1)
        self.assertEqual(result["metrics"]["p95ms"], 20)
        self.assertEqual(result["metrics"]["p99ms"], 120)
        data["flow"]["edges"]["rest"].append("claim")
        data["cycles"]["connections"] = [3, 3, 3]
        data["frames"] = []
        self.assertEqual(qa.evaluate(data)["counts"], {"PASS": 3, "FAIL": 0, "WARNING": 0, "NOT RUN": 1})

    def test_cli_rejects_malformed_and_never_runs_source(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "fragment.luau"
            path.write_text("error('must not execute')\nrequire(1234)\n", encoding="utf8")
            text = call("source", path, "--format", "markdown", "--compile", "--strict", code=3)
            self.assertIn("source.EXTERNAL", text)
            self.assertNotIn("must not execute", text)
            self.assertNotIn(tmp, text)
            path.write_text("return )\n", encoding="utf8")
            self.assertEqual(json.loads(call("source", path, "--compile", code=1))["counts"]["FAIL"], 1)
            for invalid in ['{"id":1, "id":2}', '{"frames":[NaN]}', json.dumps(fixture(frames=[0, 1])),
                            json.dumps(fixture(frames=[10] * 10001)), json.dumps(fixture(unknown=1))]:
                path.write_text(invalid, encoding="utf8")
                self.assertEqual(call("report", path, code=2), "")

    def test_studio_records_and_counterexamples(self):
        # These observations were recorded in Studio. CI only tests the local evaluator.
        for case, passed in (("stock-race", 5), ("combat-rejoin", 8), ("tidebound-coop", 9)):
            path = ROOT / "docs/evidence" / (case + ".json")
            raw = qa.load(path)
            actual = json.loads(call("report", path, "--strict"))
            self.assertEqual(actual["counts"]["PASS"], passed)
            self.assertIn("Server.", call("report", path, "--format", "markdown"))
            clients = raw["multiplayer"]["clients"]
            if case == "stock-race":
                clients["A"]["foreign"] = 1
            elif case == "combat-rejoin":
                clients["C"]["joined"]["health"] = 100
                self.assertIs(actual["metrics"]["sameUser"], False)
            else:
                clients["B"]["final"]["gold"] = 0
            self.assertEqual(qa.evaluate(raw)["counts"]["FAIL"], 1)

    def test_tidebound_harness_preserves_demo_and_uses_a_new_file(self):
        clean = ET.fromstring(runpy.run_path(str(ROOT / "demo/tidebound/build.py"))["build"]())
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp) / "trial.rbxlx"
            command = [sys.executable, "-B", ROOT / "scripts/qa_tidebound.py", path]
            subprocess.run(command, check=True, timeout=15)
            generated = path.read_bytes()
            trial = ET.fromstring(generated)
            for kind, suffix in (("Script", "server"), ("LocalScript", "client")):
                sources = trial.findall(f".//Item[@class='{kind}']/Properties/ProtectedString")
                source = ROOT / f"tests/qa_tidebound.{suffix}.luau"
                self.assertEqual(len(sources), 2)
                self.assertIn(source.read_text("utf8"), [item.text for item in sources])
            for parent in list(trial.iter("Item")) + [trial]:
                for added in parent.findall("Item"):
                    if added.get("referent").startswith("QA"):
                        parent.remove(added)
            self.assertEqual(ET.tostring(trial), ET.tostring(clean))
            refused = subprocess.run(command, capture_output=True, timeout=15)
            self.assertNotEqual(refused.returncode, 0)
            self.assertEqual(path.read_bytes(), generated)

    def test_mock_tidebound_rejects_foreign_state_and_wrong_hud(self):
        # Synthetic record only. It neither launches Studio nor establishes integration.
        data = fixture(id="tidebound-coop")
        data["environment"]["side"] = "Server"
        local = dict(inputs={}, resetA=True, sameB=True, moved=True, health=180, round=1)
        peers = {}
        data["multiplayer"] = dict(server=local, clients=peers, connected=2, phase="complete", status="PASS")
        for alias, serial in (("A", 102), ("B", 202)):
            local["inputs"][alias] = dict(ready=2, daily=3, invalid=3, win=1, stale=int(alias == "A"))
            start = dict(life=1, last=0, revision=1, coins=0, gold=0, grants=0, receipts=0, foreign=0,
                         wins=0, moved=True, health=180, round=1, reset=False, sameScreen=True)
            granted = dict(start, last=serial, revision=2, coins=15, gold=15, grants=1, receipts=2)
            after = dict(granted, reset=True)
            if alias == "A":
                after.update(life=2, last=0)
            peers[alias] = dict(initial=start, daily=granted, final=after)
        self.assertEqual(qa.evaluate(data)["counts"]["PASS"], 9)
        peers["B"]["daily"].update(foreign=1)
        peers["A"]["final"].update(gold=0)
        self.assertEqual(qa.evaluate(data)["counts"]["FAIL"], 2)
        data["multiplayer"].update(status="NOT RUN", phase="death")
        self.assertEqual(qa.evaluate(data)["counts"]["NOT RUN"], 1)

    def test_place_builds_are_scoped_reproducible_and_exclusive(self):
        with tempfile.TemporaryDirectory() as tmp:
            for case in ("stock", "combat"):
                destination = Path(tmp) / f"{case}.rbxlx"
                cmd = [sys.executable, "-B", ROOT / "scripts/qa_multiplayer.py", "--case", case]
                subprocess.run([*cmd, destination], check=True)
                data = destination.read_bytes()
                place = ET.fromstring(data)
                for kind, suffix in (("Script", "server"), ("LocalScript", "client")):
                    scripts = place.findall(f".//Item[@class='{kind}']/Properties/ProtectedString")
                    self.assertEqual(len(scripts), 1)
                    source = ROOT / f"tests/qa_{case}.{suffix}.luau"
                    self.assertEqual(scripts[0].text, source.read_text(encoding="utf8"))
                self.assertFalse(place.findall(".//Item[@class='RemoteEvent']"))
                copy = Path(tmp) / f"{case}-copy.rbxlx"
                subprocess.run([*cmd, copy], check=True)
                self.assertEqual(copy.read_bytes(), data)
                refused = subprocess.run([*cmd, destination], capture_output=True)
                self.assertNotEqual(refused.returncode, 0)
                self.assertEqual(destination.read_bytes(), data)


class RecoveryTest(unittest.TestCase):
    def setUp(self):
        def snapshot(alias, value):
            return {"identity": alias, "class": "Part", "fields": {"value": value}}
        self.plan = {
            "schema": 1, "operation": "bridge-001",
            "context": {"place": "fixture", "studio": "A", "toolSchema": "v1",
                        "model": "Edit", "scope": "bridge"},
            "before": {"a": snapshot("a", 9), "b": "absent", "guard": snapshot("x", 1)},
            "after": {"a": snapshot("a", 23), "b": snapshot("b", 8), "guard": snapshot("x", 1)},
        }
        self.current = deepcopy(self.plan["before"])
        self.observed = {
            "operation": "bridge-001", "journal": qa.reconcile(self.plan)["journal"],
            "context": deepcopy(self.plan["context"]), "settled": True, "observed": self.current,
        }

    def check(self, expected):
        before = deepcopy(self.observed)
        result = qa.reconcile(self.plan, self.observed)
        self.assertEqual(result["status"], expected)
        self.assertIs(result["write"], False)
        self.assertEqual(before, self.observed)

    def test_lost_reply_and_failure_after_first_step(self):
        self.check("UNCHANGED")
        self.current["a"] = deepcopy(self.plan["after"]["a"])
        self.observed["settled"] = False
        self.check("WAIT")
        self.observed["settled"] = True
        self.check("PARTIAL")
        self.current["b"] = self.plan["after"]["b"]
        self.check("VERIFIED")
        self.current["guard"]["fields"]["value"] = True
        self.check("CONFLICT")
        del self.current["guard"]
        self.check("WAIT")

    def test_wrong_target_schema_operation_or_readback(self):
        self.current["a"]["identity"] = "namesake"
        self.check("CONFLICT")
        self.current["a"]["identity"] = "a"
        for key in list(self.observed["context"]):
            original = self.observed["context"][key]
            self.observed["context"][key] = "different"
            self.check("CONFLICT")
            self.observed["context"][key] = original
        self.observed["journal"] = "old"
        self.check("CONFLICT")
        self.plan["context"]["model"] = "Server"
        with self.assertRaises(ValueError):
            qa.reconcile(self.plan)

    def test_documented_cli_contracts_and_readback(self):
        def examples(doc):
            text = (SCRIPTS.parent / "references" / doc).read_text(encoding="utf8")
            return [json.loads(value) for value in re.findall(r"```json\n(.*?)\n```", text, re.DOTALL)]

        connection, pickup = examples("qa.md")
        journal, readback = examples("recovery.md")
        with tempfile.TemporaryDirectory() as tmp:
            def store(name, data):
                file = Path(tmp) / (name + ".json")
                file.write_text(json.dumps(data), encoding="utf8")
                return file

            result = json.loads(call("report", store("job", connection), "--strict"))
            self.assertEqual(result["counts"]["PASS"], 4)
            self.assertIn("pickup.FRAME", call("report", store("pickup", pickup), "--strict",
                                               "--format", "markdown", code=3))
            plan = store("journal", journal)
            preview = json.loads(call("preview", plan))
            self.assertEqual(preview["guards"], ["guard"])
            readback["journal"] = preview["journal"]
            self.assertEqual(json.loads(call("reconcile", plan, store("partial", readback), code=1))["status"],
                             "PARTIAL")
            readback["observed"] = journal["after"]
            final = json.loads(call("reconcile", plan, store("done", readback)))
            self.assertEqual(final["status"], "VERIFIED")
            self.assertIs(final["write"], False)
