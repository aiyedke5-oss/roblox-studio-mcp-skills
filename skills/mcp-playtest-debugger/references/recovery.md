# Reconcile an interrupted edit

[qa.py](../scripts/qa.py) compares local evidence and always returns `write: false` for journal commands. It cannot restore a place or guarantee exclusive access. Keep a verified backup outside the operation. Snapshot the smallest restorable unit, including dependency references, scripts, terrain cells or other non-property data when relevant. Never store credentials or private data in reports. The compact journal records comparison fields. The separate backup must contain everything needed for recovery.

## Prepare before a write

Confirm the Edit DataModel and the exact Studio, place or local file, tool schema, ownership and authorized scope. Record a unique operation ID. Match each target independently of its name. Use class, verified ancestry, stable identity, expected sibling count, referenced objects and properties relevant to the proposed change. Record protected neighbors as unchanged guards. If ownership or the destination is ambiguous, stay read-only.

For example, this journal plans one change and one creation while protecting a neighbor.

```json
{
  "schema": 1,
  "operation": "bridge-001",
  "context": {"studio": "A", "place": "fixture", "model": "Edit", "toolSchema": "v1", "scope": "bridge"},
  "before": {
    "deck": {"identity": "deck-1", "class": "Part", "fields": {"height": 3}},
    "rail": "absent",
    "guard": {"identity": "gate-1", "class": "Part", "fields": {"height": 8}}
  },
  "after": {
    "deck": {"identity": "deck-1", "class": "Part", "fields": {"height": 4}},
    "rail": {"identity": "rail-1", "class": "Part", "fields": {"height": 5}},
    "guard": {"identity": "gate-1", "class": "Part", "fields": {"height": 8}}
  }
}
```

Use the same keys on both sides. Include up to 128 targets and guards, with 1–64 compared fields for each present object. Keep field types, units and canonical number representation consistent. `"absent"` means an exhaustive read confirmed absence. A timeout, partial scan or missing permission must stay unknown. Record target creation identity before attempting the change, then reject ownership ambiguity. Keep the journal and a record of attempted batches outside Studio.

```shell
py -B scripts/qa.py preview journal.json
py -B scripts/qa.py reconcile journal.json readback.json
```

Preview lists changed targets, guards and a fingerprint covering the whole plan. Save it alongside the independently reviewed journal. A fingerprint detects mismatched files. It does not authenticate the operator or observations. Recheck preconditions immediately before any authorized mutation. Record the last attempted batch before dispatch. Stop at any error, timeout or connection change.

## Read back after interruption

Re-enumerate Studio sessions, confirm the exact context again and inspect every affected object, including the interrupted batch and unchanged guards. Corroborate operation completion independently. A lost reply or a fixed wait does not show a worker stopped. If a delayed write could still arrive, keep `settled` false. A missing target observation or `null` means unknown. Copy the exact returned fingerprint into `journal`.

```json
{
  "operation": "bridge-001",
  "journal": "replace-with-preview-fingerprint",
  "context": {"studio": "A", "place": "fixture", "model": "Edit", "toolSchema": "v1", "scope": "bridge"},
  "settled": true,
  "observed": {
    "deck": {"identity": "deck-1", "class": "Part", "fields": {"height": 4}},
    "rail": "absent",
    "guard": {"identity": "gate-1", "class": "Part", "fields": {"height": 8}}
  }
}
```

After inserting the correct fingerprint the example yields **PARTIAL**. The deck matches the intended state and the rail remains absent. Compare the status before planning a next step.

| Result | Response |
| --- | --- |
| PREVIEW | Review proposed targets, unchanged guards and backup. No change has been attempted by this command. |
| WAIT | Obtain independent evidence of completion and a full readback. Avoid a second dispatch. |
| CONFLICT | Stop. Resolve context, fingerprint, target or guard drift. Preserve independent edits and rebuild the plan from a verified snapshot. |
| UNCHANGED | All observed targets match their prior state. Recheck effects outside the snapshot and authorization before any new attempt. |
| PARTIAL | Separate `post` and `pre` targets. Re-evaluate dependencies and choose a new bounded completion or recovery plan for the verified subset only. |
| VERIFIED | All declared postconditions and guards match. Check the actual behavior, external effects and cleanup independently. Skip completed operations. |

Only PREVIEW and VERIFIED return exit 0. Other comparison outcomes return 1. Invalid input returns 2. For authorized reversal, inspect changes in reverse dependency order and require the current object to still match the attempted write. Restore only owned changes from a verified snapshot. Never remove a new root containing foreign descendants. Re-read each batch and verify the protected neighbors and original behavior. Keep reconciliation unresolved if the backups or evidence are insufficient. External purchases, storage writes, saves and published updates have separate recovery paths.
