---
name: roblox-datastore-profiles
description: Design, migrate or debug Roblox player profile persistence with DataStoreService, session leases, autosaves, retries and durable purchase deduplication.
---

# Roblox DataStore profiles

Run profile code from ServerScriptService. Keep records, receipts, lease tokens and keys in private server memory. Send only a per-recipient view of needed fields and a revision. Gate PlayerGui actions during load, error and reconnect. Clear old views on session changes and reject stale replies. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

1. Trace the server's key format, schema, writers, budget, session ownership, receipt history and shutdown path. For a review stay read-only. Never test on a production store. Default to an injected mock. A live test requires an explicitly designated separate test experience with its own data, not another place in the same universe.
2. Decide whether the task needs a read-only view (`GetAsync` may be cached) or a writable session. Acquire a unique lease and migrate the record inside `UpdateAsync` before allowing gameplay. Treat an error, a missing key and a malformed record differently. Never save fallback data over an uncertain load.
3. Use [the profile lifecycle](references/lifecycle.md) for queueing, retries, autosave, purchases, lease expiry and shutdown. Adapt [Profile](assets/templates/Profile.luau) for the server-side schema and pure transforms. To test daily claims, milestone rewards, equipment, crafting and upgrades with a mock, pair it with [Expedition](assets/templates/Expedition.luau) using the [session example](references/lifecycle.md#expedition-session). The memory adapter loses state when discarded.
4. Keep mutations serialized per key and enforce the same lease and revision checks in every writer. Disable spending and grants on lost ownership. Preserve prior receipts during snapshot saves. On timeout reconcile the committed revision and operation receipt before retrying.
5. Prove the result with mock failures, a rival owner, an expired lease, replay after a lost reply, shutdown overlap and migration fixtures. Report persisted vs pending data, blocked sessions and untested live behavior. Check [sources](references/sources.md) for changing limits.

For Studio checks match the intended test file with `list_roblox_studios` and inspect `get_studio_state` before running mocks on Server. Without a connection use local mocks and mark Studio coverage NOT RUN. Record whether an assertion used memory, an injected failure or a real isolated test store.

For a purchase incident, trace the [receipt decision](references/lifecycle.md#receipt-decision) from the single server callback through persistence. Exercise an out-of-experience purchase with a mock receipt and no prompt state.

**Example** — A join reports zero coins during an outage. Freeze writes for that session, retain the last good record and test the failure path with a mock before changing default values.
