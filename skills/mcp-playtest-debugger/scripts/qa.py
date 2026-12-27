"""Read one scoped QA observation or review one local Luau file. No Studio connection."""

import argparse
from collections import Counter
import hashlib
import json
import math
from pathlib import Path
import re
import subprocess
import sys

STATUS = {
    "PASS": "informational observation",
    "FAIL": "confirmed defect",
    "WARNING": "potential risk",
    "NOT RUN": "unavailable evidence",
}
# No UI inference establishes pointer reachability or a successful handler invocation.
SCAN = {
    "ACTION": ("FAIL", "Required action enabled", "Check readiness, visibility, Interactable and Active."),
    "LABEL": ("FAIL", "Required label visible and nonempty", "Repair text binding and visibility."),
    "ICON": ("FAIL", "Required icon has visible content", "Check the icon registry and fallback."),
    "TEXT": ("WARNING", "Text fits", "Try the longest translation and inspect truncation or scaling."),
    "IMAGE": ("WARNING", "Assigned image ready", "Wait to a deadline, inspect access and fallback."),
    "TOUCH": ("WARNING", "Meets declared pixel minimum", "Increase the input area or reflow adjacent controls."),
    "CLIP": ("WARNING", "Inside parent and screen", "Check clipping, anchors and insets in the same units."),
    "SCROLL": ("WARNING", "Inside reachable scroll area", "Compare the last row with both canvas endpoints."),
    "OVERLAP": ("WARNING", "Separate visible button bounds", "Inspect Z order and activate both targets."),
    "INSETS": ("WARNING", "Clear of system controls", "Review core controls and cutouts on a device."),
    "FOCUS": ("WARNING", "Explicit focus target available", "Retest gamepad navigation after opening the panel."),
    "SPAWN": ("WARNING", "Supported live spawn", "Check the support surface and spawn an avatar."),
    "FROZEN": ("WARNING", "Active particles age out", "Stop emission or budget the frozen particles."),
    "ROTATED": ("NOT RUN", "Axis-aligned bounds", "Test rotated elements by live input and capture."),
    "UI_CONTEXT": ("NOT RUN", "Live client control", "Scope the visible PlayerGui and repeat on Client."),
    "UNREADABLE": ("NOT RUN", "Readable subtree", "Check the chosen DataModel and narrow the scope."),
    "COINCIDENT": ("WARNING", "Distinct intended geometry", "Compare shape, role and ownership at both transforms."),
    "NAMESAKE": ("WARNING", "Unambiguous sibling group", "Resolve the reference using an independent identity."),
    "ROLE": ("FAIL", "Flags match declared role", "Compare query, collision, touch and anchor settings to the plan."),
    "BOUNDS": ("WARNING", "Unobstructed space", "Check exact mesh or terrain geometry and walk the route."),
}
SOURCES = {
    "EXTERNAL": (r"\b(?:require\s*\(\s*\d|loadstring\s*\()", "Review provenance in isolation before Play."),
    "REMOTE": (
        r"\b(?:OnServerEvent|OnServerInvoke)\b",
        "Trace shape, rate, caller, ownership, replay and server-computed amounts in the handler.",
    ),
    "LOOP": (r"\bwhile\s+true\s+do\b", "Check yielding, a stop condition and owner teardown."),
    "FRAME": (
        r"\b(?:Heartbeat|PreRender|RenderStepped)\s*:\s*Connect\b",
        "Count live bindings, writes and allocations before and after teardown.",
    ),
    "WAIT": (r"\bInvokeClient\s*\(", "Prevent a delayed client from blocking server progress."),
}
MAX_SIZE = 2 * 1024 * 1024


def require(valid, message="Malformed or unsupported evidence"):
    if not valid:
        raise ValueError(message)


def number(value, minimum=0, integer=False):
    require(type(value) in (int, float) and minimum <= value <= 2**53 - 1)
    require(not integer or value % 1 == 0)
    return value


def array(items, limit):
    require(type(items) is list and len(items) <= limit)
    return items


def word(text):
    require(isinstance(text, str) and re.fullmatch(r"[a-zA-Z0-9._-]{1,80}", text))
    return text


def label(text):
    require(isinstance(text, str) and 0 < len(text) <= 240 and text.isprintable())
    require(not re.search(r"[<>\[\]|\\\x60@]|(?:[A-Za-z]:/|/(?:home|Users)/)", text, re.I))
    return text


def read(path):
    require(path.is_file() and not any(p.is_symlink() or p.is_junction() for p in (path, *path.parents)))
    with path.open("rb") as source:
        data = source.read(MAX_SIZE + 1)
    require(0 < len(data) <= MAX_SIZE, "Expected a nonempty file up to 2 MiB")
    return data.decode("utf-8-sig")


def load(path):
    def unique(pairs):
        result = dict(pairs)
        require(len(result) == len(pairs), "Duplicate JSON key")
        return result

    item = json.loads(read(path), object_pairs_hook=unique)
    require(isinstance(item, dict))
    json.dumps(item, allow_nan=False)
    return item


class Report:
    def __init__(self, case, environment):
        require(environment["side"] in ("Client", "Server", "Edit", "Offline"))
        require(environment["mode"] in ("studio", "emulated", "multiplayer", "offline", "mock", "physical"))
        self.case = word(case)
        self.environment = {word(k): label(v) for k, v in environment.items()}
        self.checks = []
        self.metrics = {}
        self.limits = []

    def add(self, code, path, status, expected, actual, fix, *, unsupported=False, severity=None):
        self.checks.append({
            "test": self.case + "." + code,
            "path": path,
            "status": status,
            "classification": "unsupported check" if unsupported else STATUS[status],
            "severity": severity or {"FAIL": "high", "WARNING": "medium"}.get(status, "info"),
            "expected": expected,
            "actual": actual,
            "remediation": fix if status != "PASS" else "",
            "evidence": f"{self.case}/{self.environment['side']} {path}",
        })

    def result(self, reproduce):
        require(self.checks, "No supported observations")
        counts = Counter(row["status"] for row in self.checks)
        return {
            "schema": 1, "id": self.case, "environment": self.environment,
            "reproduce": reproduce, "counts": {k: counts[k] for k in STATUS},
            "metrics": self.metrics, "checks": self.checks, "limitations": self.limits,
        }


def inspect_scan(out, scan, budgets):
    metrics = scan["metrics"]
    require(type(scan["partial"]) is bool and 0 < len(metrics) <= 64)
    partial = scan["partial"]
    out.metrics.update({word(k): number(v) for k, v in metrics.items()})
    n = number(metrics["scanned"], minimum=1, integer=True)
    out.add("SCAN", "roots", "NOT RUN" if partial else "PASS", "Complete selected traversal",
            f"{n} instances" + (" (partial)" if partial else ""), "Split roots or reduce overlap checks.")
    for issue in array(scan["issues"], 48):
        code = word(issue["code"])
        status, expected, fix = SCAN[code]
        out.add(code, label(issue["path"]), status, expected, label(issue["actual"]), fix,
                unsupported=code == "ROTATED")
    require(isinstance(budgets, dict) and len(budgets) <= 32)
    for k, limit in budgets.items():
        value = metrics.get(k)
        if value is None or (partial and value <= number(limit)):
            status = "NOT RUN"
        else:
            status = "FAIL" if value > number(limit) else "PASS"
        out.add("LIMIT", "scan." + word(k), status, f"At most {number(limit)}", str(value),
                "Check coverage and the agreed budget on the same scene.")
    if "sweeps" in metrics:
        out.limits.append("Sampled static geometry only. Test avatar movement, streaming and terrain in Play.")
    else:
        out.limits.append("Traversal only. Geometry warnings need input or world checks. Emission rate excludes bursts.")


def inspect_explorer(out, audit):
    require(type(audit["partial"]) is bool)
    out.add("TREE", "Explorer", "NOT RUN" if audit["partial"] else "PASS", "Complete selected traversal",
            f"{number(audit['scanned'], 1, True)} instances", "Repeat on smaller roots.")
    for row in array(audit["findings"], 256):
        code = word(row["code"])
        level = row["severity"]
        require(level in {"review", "warning", "high"})
        out.add("TREE." + code, label(row["path"]), "NOT RUN" if code == "UNREADABLE" else "WARNING",
                "Verified placement", label(row["reason"]), label(row["plan"]),
                severity="high" if level == "high" else None)
    out.limits.append("Explorer findings need a manual scope and execution check. Review paths for personal names.")


def inspect_frames(out, values, budget):
    samples = sorted(number(v) for v in array(values, 10000))
    require(number(budget) > 0 and all(0 < x <= 60000 for x in samples))
    if len(samples) < 2:
        out.add("FRAME", "frames", "NOT RUN", "Two or more intervals", str(len(samples)),
                "Supply consecutive PreRender intervals after warmup.")
        return
    for percentile in (50, 95, 99, 100):
        key = f"p{percentile}ms" if percentile < 100 else "maxMs"
        out.metrics[key] = samples[math.ceil(len(samples) * percentile / 100) - 1]
    over = sum(x > budget for x in samples)
    out.metrics.update(frames=len(samples), budgetMs=budget, overBudget=over)
    out.add("FRAME", "frames", "WARNING" if over else "PASS", f"Intervals within {budget} ms",
            f"{over} of {len(samples)} above budget", "Repeat the same route and profile the slow window.")
    out.limits.append("Nearest-rank intervals measure pacing. No CPU, GPU or hardware inference.")


def inspect_contract(out, item):
    # A direct assertion requires an attempted trigger. Missing values must never compare equal.
    for row in array(item.get("assertions", []), 256):
        code = word(row["id"])
        path = label(row["path"])
        attempts = number(row["attempts"], integer=True)
        expected, actual = row["expected"], row.get("actual")
        for value in (expected, actual):
            if value is not None:
                if isinstance(value, str):
                    label(value)
                elif type(value) is not bool:
                    number(value, -(2**53 - 1))
        require(expected is not None)
        if attempts == 0 or actual is None:
            status = "NOT RUN"
        else:
            same = isinstance(expected, bool) == isinstance(actual, bool) and actual == expected
            status = "PASS" if same else "FAIL"
        out.add("STATE." + code, path, status, str(expected),
                f"{actual} after {attempts} attempt(s)", "Trace the first differing event and retest.")
    for row in array(item.get("grants", []), 100):
        require(out.environment["side"] in ("Server", "Offline"))
        before, amount = number(row["before"], integer=True), number(row["amount"], 1, True)
        expected = number(before + amount)
        after, replay = row.get("after"), row.get("replay")
        received = [number(v, integer=True) for v in (after, replay) if v is not None]
        status = "NOT RUN" if len(received) < 2 else "PASS"
        if any(v != expected for v in received):
            status = "FAIL"
        out.add("GRANT", label(row["path"]), status, f"{expected} after grant and replay",
                f"{after} then {replay}", "Reconcile owner and transaction identity in the server ledger.")
    for metric, values in item.get("cycles", {}).items():
        series = [number(v) for v in array(values, 1000)]
        # First sample after warmup, all further samples after identical cleanup deadlines.
        status = "NOT RUN" if len(series) < 3 else "PASS"
        if len(series) > 1 and any(v > series[0] for v in series[1:]):
            status = "WARNING"
        out.add("GROWTH", word(metric), status, "Back at baseline after each cooldown",
                f"{len(series)} samples, start {series[:1]}, peak {max(series, default=None)}, end {series[-1:]}",
                "Compare retained instances, reservations and connections per owner.")
    if any(k in item for k in ("assertions", "grants", "cycles")):
        out.limits.append("Contracts use caller-supplied observations. Growth can be cache warmup or delayed cleanup.")


def inspect_flow(out, flow):
    graph = flow["edges"]
    terminal = set(map(word, array(flow["terminal"], 128)))
    start = word(flow["start"])
    require(terminal and type(graph) is dict and 0 < len(graph) <= 128)
    edges = {word(k): set(map(word, array(v, 128))) for k, v in graph.items()}
    pending = [start]
    reached = set()
    while pending:
        state = pending.pop()
        if state not in reached:
            reached.add(state)
            pending.extend(edges.get(state, set()))
    can_end = terminal.copy()
    while additions := {k for k, v in edges.items() if v & can_end} - can_end:
        can_end.update(additions)
    gaps = sorted(reached - can_end)
    unknown = sorted((edges.keys() | {s for v in edges.values() for s in v}) - reached - terminal)
    out.add("PROGRESSION", "flow", "FAIL" if gaps else "PASS", "Every reachable state can finish",
            f"Dead ends {', '.join(gaps) or 'none'}", "Add a valid exit or correct the declared edge.")
    if unknown:
        out.add("UNREACHED", "flow", "WARNING", "Reachable from start", ", ".join(unknown),
                "Review alternate starts and unreachable unlocks.")
    trace = list(map(word, array(flow.get("trace", []), 4096)))
    invalid = next(((a, b) for a, b in zip(trace, trace[1:]) if b not in edges.get(a, set())), None)
    if len(trace) < 2:
        status = "NOT RUN"
    else:
        status = "FAIL" if invalid or trace[0] != start else "PASS"
    out.add("TRACE", "flow.trace", status, f"Legal steps from {start}",
            f"{len(trace)} states, start {trace[:1]}, first invalid pair {invalid}",
            "Reproduce the edge and check transition guards.")
    out.limits.append("Reachability assumes declared edges can be taken. Trace checks cover observed steps only.")


def inspect_connection(out, connection):
    """Compare anonymized discovery results. Never infer a default Studio or model."""
    require(set(connection) == {"studio", "place", "model", "required", "sessions"})
    studio, place = word(connection["studio"]), word(connection["place"])
    model = connection["model"]
    require(model in {"Edit", "Server", "Client"})
    require(out.environment["side"] in ("Offline", model))
    needed = connection["required"]
    require(isinstance(needed, dict) and 0 < len(needed) <= 32)
    for name, signature in needed.items():
        word(name)
        label(signature)
    matches = []
    for entry in array(connection["sessions"], 64):
        require(set(entry) == {"studio", "place", "models", "tools"})
        if word(entry["studio"]) == studio:
            matches.append(entry)
    out.limits.append("Caller supplied aliases and tool signatures. Re-discover before acting. No permission inferred.")
    if len(matches) != 1:
        out.add("SESSION", studio, "FAIL" if matches else "NOT RUN", "Exactly one matching Studio",
                f"{len(matches)} matches", "Re-enumerate sessions and resolve the file or place independently.")
        return
    match = matches[0]
    observed = match["place"]
    if observed is not None:
        word(observed)
    if observed != place:
        out.add("SESSION", studio, "NOT RUN" if observed is None else "FAIL",
                place, observed or "unavailable", "Stop and verify the session against the requested place.")
        return
    models = list(map(word, array(match["models"], 8)))
    if models.count(model) != 1:
        out.add("MODEL", studio, "FAIL" if model in models else "NOT RUN",
                model, ", ".join(models) or "unavailable", "Read Studio state and target one explicit DataModel.")
        return
    out.add("SESSION", studio, "PASS", f"{place} / {model}", f"{observed} / {model}", "")
    tools = match["tools"]
    require(isinstance(tools, dict) and len(tools) <= 256)
    for name, signature in needed.items():
        actual = tools.get(name)
        if actual is not None:
            label(actual)
        out.add("CAPABILITY", name, "PASS" if actual == signature else "NOT RUN", signature,
                actual or "unavailable", "Check the exposed signature and select a supported operation.",
                unsupported=actual != signature)


def inspect_runtime(out, runtime):
    """Check a bounded observation window, not a project-wide absence of errors."""
    require({"complete", "attempts", "errors"} <= runtime.keys() <= {"complete", "attempts", "errors", "events"})
    complete = runtime["complete"]
    require(type(complete) is bool)
    attempts = number(runtime["attempts"], integer=True)
    errors = array(runtime["errors"], 64)
    if not attempts or not complete:
        out.add("WINDOW", "runtime", "NOT RUN", "Triggered, complete observation window",
                f"{attempts} attempts, complete {complete}", "Repeat with a fresh baseline and bounded readback.")
    elif not errors:
        out.add("WINDOW", "runtime", "PASS", "No new scoped errors",
                f"{attempts} attempts", "")
    for error in errors:
        path = label(error["path"])
        line = number(error["line"], minimum=1, integer=True)
        count = number(error["count"], minimum=1, integer=True)
        code = word(error["kind"])
        out.add("ERROR." + code, path, "FAIL", "No new scoped errors", f"{count} at line {line}",
                "Trace the first failure to the authored script and reproduce after a clean restart.")
    for event in array(runtime.get("events", []), 128):
        wanted = number(event["perAttempt"], integer=True)
        expected = number(wanted * attempts)
        received = number(event["count"], integer=True)
        status = "PASS" if received == expected else "FAIL"
        if not attempts or (not complete and received <= expected):
            status = "NOT RUN"
        out.add("EVENT." + word(event["id"]), label(event["path"]), status,
                f"{wanted} per attempt", f"{received} over {attempts} attempts",
                "Compare owner lifetime, stale callbacks and repeat bindings at the exact trigger.")
    out.limits.append("Only scoped runtime evidence. A clean window cannot prove the interaction succeeded.")


def inspect_multiplayer(out, record):
    require(out.environment["side"] == "Server" and out.environment["mode"] in ("mock", "multiplayer"))
    require(out.case in ("stock-race", "combat-rejoin", "tidebound-coop"))
    phase, verdict = word(record["phase"]), record["status"]
    require(verdict in ("PASS", "FAIL", "NOT RUN"))
    peers, server = record["clients"], record["server"]
    if verdict != "PASS":
        out.add("PEERS", "session", verdict, "Complete peer traces", phase, "Inspect the first incomplete phase.")
        return
    require(phase == "complete" and record["connected"] == 2)
    require(isinstance(peers, dict) and isinstance(server, dict))

    def check(alias, valid, expected, values):
        out.add("PEERS", alias, "PASS" if valid else "FAIL", expected, values, "Repeat from the clean fixture.")

    if out.case == "tidebound-coop":
        require(set(peers) == set(server["inputs"]) == {"A", "B"})
        flags = ("resetA", "sameB", "moved")
        check("Server.avatars", all(server[key] is True for key in flags)
              and (number(server["round"]), number(server["health"])) == (1, 180),
              "A replaced, B unchanged, moving Regent at 180 HP in round 1",
              ", ".join(k for k in flags if server[k] is True)
              + f", round {number(server['round'])} HP {number(server['health'])}")
        for alias in ("A", "B"):
            stats = server["inputs"][alias]
            ready = number(stats["ready"], integer=True)
            expected = dict(ready=ready, daily=3, invalid=3, win=1, stale=int(alias == "A"))
            mismatch = [key for key in expected if number(stats[key], integer=True) != expected[key]]
            check(f"Server.{alias}", not mismatch and ready >= 2,
                  "Ready at least twice, 3 valid and 3 invalid Daily serials, 1 Win"
                  + (", stale Act" if alias == "A" else ""),
                  ", ".join(f"{key} {stats[key]}" for key in expected))
            require(set(peers[alias]) == {"initial", "daily", "final"})
            for phase in ("initial", "daily", "final"):
                row = peers[alias][phase]
                issued = int(phase != "initial")
                respawn = phase == "final" and alias == "A"
                last = (102 if alias == "A" else 202) if issued and not respawn else 0
                want = dict(life=1 + int(respawn), last=last, revision=1 + issued, coins=15 * issued,
                            gold=15 * issued, wins=0, grants=issued, receipts=2 * issued, foreign=0,
                            health=180, round=1, reset=phase == "final", sameScreen=True, moved=True)
                require(set(row) == set(want))
                wrong = [k for k in want if type(want[k]) is not type(row[k]) or row[k] != want[k]]
                check(f"Client.{alias}.{phase}", not wrong,
                      f"Private life {want['life']}, serial {last}, gold {want['gold']}, "
                      f"grant count {issued} and one retained HUD",
                      f"HUD {number(row['gold'])}, state {number(row['coins'])}, "
                      f"mismatches {', '.join(wrong) or 'none'}")
        out.limits.append("Direct fixture requests, visible HUD state and one in-memory session. No pointer input.")
    elif out.case == "stock-race":
        require(set(peers) == set(server) == {"A", "B"})
        for alias, start in (("A", 100), ("B", 200)):
            state = server[alias]
            owns = state["owned"]
            require(type(owns) is bool)
            balance = start - (30 if owns else 0)
            expected = ["shape", "granted", "replay"] if owns else ["shape", "denied", "denied"]
            log = list(map(word, array(state["decisions"], 3)))
            check("Server." + alias, state["start"] == start and state["coins"] == balance and log == expected,
                  f"{balance} after {', '.join(expected)}", f"{number(state['coins'])} after {', '.join(log)}")
            client = peers[alias]
            expected_view = dict(coins=balance, owned=owns, revision=2, receipts=2, late=1, foreign=0)
            check("Client." + alias, json.dumps(client, sort_keys=True) == json.dumps(expected_view, sort_keys=True),
                  f"Private revision 2, {balance} coins and one stale packet ignored",
                  f"coins {number(client['coins'])}, late {number(client['late'])}, foreign {number(client['foreign'])}")
        count = sum(data["owned"] for data in server.values())
        check("Server.stock", count == 1, "One owner", str(count))
    else:
        require(set(peers) == {"A", "B", "C"})
        flags = ("serverOwned", "staleRejected", "cancelled", "released")
        check("Server.action", all(server[k] is True for k in flags) and not server.get("lateCue"),
              "Server ownership, stale cancellation and release", ", ".join(k for k in flags if server[k] is True))
        check("Server.hits", (server["hits"], server["repeats"], server["health"]) == (2, 2, 72),
              "Two hits, two ignored repeats, 72 HP", f"{number(server['hits'])} hits, {number(server['health'])} HP")
        check("Server.join", type(server["afterLeave"]) is int and server["afterLeave"] == 1 and server["afterAdd"] == 2,
              "Two clients to one then two", f"after leave {number(server['afterLeave'])}, after add {number(server['afterAdd'])}")
        for alias in ("A", "B", "C"):
            for stage in (("joined",) if alias == "C" else ("initial", "final")):
                row = peers[alias][stage]
                expected = 100 if stage == "initial" else 72
                target = 0 if stage == "initial" else number(server["z"], -20)
                z = number(row["z"], -20)
                respawn = alias == "A" and stage == "final"
                check(f"Client.{alias}.{stage}", row["health"] == expected and row["respawned"] is respawn
                      and abs(target - z) < 1.5 and (stage == "initial" or z < -3),
                      f"{expected} HP, z near {target:.2f}, respawn {respawn}",
                      f"{number(row['health'])} HP, z {z:.2f}, respawn {row['respawned'] is True}")
        require(type(server["sameUser"]) is bool)
        out.metrics["sameUser"] = server["sameUser"]
        out.limits.append("A replacement client does not establish persistent reconnect behavior.")
    out.limits.append("Server checks anonymized client replies in a controlled fixture. The input JSON is unauthenticated.")


def evaluate(item):
    require(item["schema"] == 1 and type(item["schema"]) is int)
    allowed = {"schema", "id", "environment", "reproduce", "scan", "budgets", "frames", "budgetMs",
               "assertions", "grants", "cycles", "flow", "multiplayer", "explorer", "connection", "runtime"}
    require(not item.keys() - allowed, "Unrecognized observation field")
    out = Report(item["id"], item["environment"])
    if "connection" in item:
        inspect_connection(out, item["connection"])
    if "runtime" in item:
        inspect_runtime(out, item["runtime"])
    if "scan" in item or "budgets" in item:
        inspect_scan(out, item["scan"], item.get("budgets", {}))
    if "explorer" in item:
        inspect_explorer(out, item["explorer"])
    if "frames" in item or "budgetMs" in item:
        inspect_frames(out, item["frames"], item.get("budgetMs", 1000 / 60))
    if "flow" in item:
        inspect_flow(out, item["flow"])
    if "multiplayer" in item:
        inspect_multiplayer(out, item["multiplayer"])
    inspect_contract(out, item)
    return out.result(label(item.get("reproduce", "Repeat the selected probe on the same side and build.")))


def review(path, compile_source):
    require(path.suffix == ".luau", "Expected a reviewed local .luau file")
    source = read(path)
    out = Report("source", {"mode": "offline", "side": "Offline"})
    name = label(path.name)
    for code, (pattern, advice) in SOURCES.items():
        hits = [n for n, line in enumerate(source.splitlines(), 1)
                if re.search(pattern, line.partition("--")[0])]
        if hits:
            out.add(code, name, "WARNING", "Manually reviewed sites",
                    f"{len(hits)} matches, first lines {hits[:12]}", advice)
    status, actual = "NOT RUN", "compiler not requested"
    if compile_source:
        try:
            result = subprocess.run(["luau-compile", "--null", path.resolve(strict=True)], timeout=15,
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            require(read(path) == source, "Input changed during review")
            status, actual = ("FAIL" if result.returncode else "PASS"), f"compiler exit {result.returncode}"
        except (OSError, subprocess.TimeoutExpired):
            actual = "compiler unavailable or timed out"
    out.add("COMPILE", name, status, "Successful compilation", actual, "Run trusted luau-compile locally.")
    out.limits.append("Line patterns can match strings and miss multiline or indirect calls. No security clearance.")
    return out.result("Repeat the source review on the same file revision.")


def fingerprint(value):
    encoded = json.dumps(value, sort_keys=True, allow_nan=False, separators=(",", ":"))
    return hashlib.sha256(encoded.encode()).hexdigest()


def reconcile(journal, reading=None):
    """Compare complete snapshots. Never send a mutation or recommend a blind retry."""
    require(set(journal) == {"schema", "operation", "context", "before", "after"})
    context = journal["context"]
    require(journal["schema"] == 1 and type(journal["schema"]) is int)
    require(set(context) == {"studio", "place", "model", "toolSchema", "scope"})
    require(context["model"] == "Edit" and all(label(v) for v in context.values()))
    before, after = journal["before"], journal["after"]
    require(isinstance(before, dict) and isinstance(after, dict))
    require(1 <= len(before) <= 128 and before.keys() == after.keys())
    for name in before:
        word(name)
        for state in (before[name], after[name]):
            if state == "absent":
                continue
            require(type(state) is dict and set(state) == {"identity", "class", "fields"})
            require(label(state["identity"]) and word(state["class"]))
            require(type(state["fields"]) is dict and 0 < len(state["fields"]) <= 64)
    changed = sorted(k for k in before if fingerprint(before[k]) != fingerprint(after[k]))
    require(changed, "No operation proposed")
    result = {
        "operation": word(journal["operation"]), "journal": fingerprint(journal),
        "status": "PREVIEW", "write": False, "targets": changed,
        "guards": sorted(before.keys() - set(changed)),
    }
    if reading is None:
        return result
    require(set(reading) == {"operation", "journal", "context", "settled", "observed"})
    current = reading["observed"]
    require(type(reading["settled"]) is bool and isinstance(current, dict))
    if (reading["operation"] != result["operation"] or reading["journal"] != result["journal"]
            or reading["context"] != context or current.keys() - before.keys()):
        result["status"] = "CONFLICT"
        return result
    complete, pending, conflicts, unknown = [], [], [], []
    for name in sorted(before):
        if current.get(name) is None:
            unknown.append(name)
        elif fingerprint(current[name]) == fingerprint(after[name]):
            if name in changed:
                complete.append(name)
        elif fingerprint(current[name]) == fingerprint(before[name]):
            pending.append(name)
        else:
            conflicts.append(name)
    if conflicts:
        status = "CONFLICT"
    elif not reading["settled"] or unknown:
        status = "WAIT"
    elif not pending:
        status = "VERIFIED"
    elif complete:
        status = "PARTIAL"
    else:
        status = "UNCHANGED"
    result.update(status=status, post=complete, pre=pending, drift=conflicts, unavailable=unknown)
    return result


def markdown(result):
    rows = [f"# QA report — {result['id']}", "",
            " · ".join(f"{k} = {v}" for k, v in result["environment"].items()),
            "", result["reproduce"], "", " · ".join(f"{k} {v}" for k, v in result["counts"].items()),
            "", "| Status | Check | Target | Expected | Actual | Action |",
            "|---|---|---|---|---|---|"]
    for item in result["checks"]:
        rows.append("| " + " | ".join(item[k] for k in
                    ("status", "test", "path", "expected", "actual", "remediation")) + " |")
    if result["metrics"]:
        rows.extend(["", " · ".join(f"{k} = {v}" for k, v in result["metrics"].items())])
    rows.extend(["", *result["limitations"]])
    return "\n".join(rows)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("report", "source", "preview", "reconcile"))
    parser.add_argument("path", type=Path)
    parser.add_argument("readback", nargs="?", type=Path, help="Required for reconcile only")
    parser.add_argument("--format", choices=("json", "markdown"), default="json")
    parser.add_argument("--compile", action="store_true", help="Use a trusted luau-compile on PATH for source")
    parser.add_argument("--strict", action="store_true", help="Return 3 for warnings or missing evidence")
    args = parser.parse_args()
    if args.command != "source" and args.compile:
        parser.error("--compile only applies to source")
    if (args.command == "reconcile") != (args.readback is not None):
        parser.error("Supply one readback for reconcile only")
    try:
        if args.command in ("preview", "reconcile"):
            if args.format != "json" or args.strict:
                parser.error("Journals use JSON and dedicated exit codes")
            plan = reconcile(load(args.path), load(args.readback) if args.readback else None)
            print(json.dumps(plan, indent=2))
            return 0 if plan["status"] in ("PREVIEW", "VERIFIED") else 1
        report = evaluate(load(args.path)) if args.command == "report" else review(args.path, args.compile)
    except (ValueError, KeyError, TypeError, OSError, AttributeError, OverflowError, RecursionError):
        parser.error("Check file permissions, schema, paths, bounds and required fields. Evidence rejected.")
    sys.stdout.reconfigure(encoding="utf-8")
    print(markdown(report) if args.format == "markdown" else json.dumps(report, indent=2, allow_nan=False))
    counts = report["counts"]
    if counts["FAIL"]:
        return 1
    if args.strict and (counts["NOT RUN"] or counts["WARNING"]):
        return 3
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
