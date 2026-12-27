# Profile lifecycle and failure boundaries

Use a server Script in ServerScriptService with Profile as a sibling ModuleScript. Keep live credentials and services out of tests. Store currency, inventory, progression, settings, statistics, version and operation history in a single player record where they must change together. Preserve the established UserId key convention. MemoryStore is ephemeral coordination or caching with expiry, never the durable record or final evidence of a purchase.

## Load and own

- Use a new server-generated unique session token per join, including rejoin on the same server. Avoid relying on a Studio JobId alone. Use a synchronized wall clock for cross-server expiry and a local monotonic clock for retry deadlines. Allow for skew and heartbeat delays.
- Model Loading → Active → Closing → Closed with an explicit Unavailable state. Queue work per player. `GetAsync` is useful for inspection but cannot acquire a lock. For every write run a bounded outer `pcall` around `UpdateAsync`. The transform may run multiple times. Recheck current time and stored owner inside each invocation. Compute the prospective record only. Do not wait, log, randomize, deliver benefits externally or write another key inside the transform.
- In the transform call `Profile.acquire(current, token, now, ttl)`. Only a successful read of nil may initialize defaults. Abort on unrecognized schema, malformed fields or a live rival. Inspect the committed result before enabling the session. If a load finishes after leave, release only its own live lease. An expired worker must discard stale state and reacquire with a fresh token.
- Preserve associated user IDs and key metadata when updating existing keys. Pass the user ID list and metadata as additional transform returns where applicable. Check serialization and byte size before writing. Migrate a copy one version at a time. Test idempotence, unknown fields and recovery from a historical version on copies before deployment.

## Update and release

Repeating acquisition with the same live token returns the current record without advancing the revision or changing expiry. Check remaining lease time before resuming work. Renew with a revision-checked update. Never reuse a released token or retry a delayed acquisition after the join has ended.

- For this example the stored record is authoritative. Inside a fresh transform call `Profile.update(current, token, revision, now, ttl, change, closing)`. The pure change callback edits a defensive copy and returns true on acceptance. Use the revision returned by the last **committed** update. Return nil to cancel on conflict. Call with an accepted no-op for renewal or release. Renew even clean profiles before expiry. Stop actions well before an unconfirmed deadline.
- For buffered play, snapshot pending changes, serialize saves and acknowledge only the generation actually committed. Keep later mutations dirty. Stagger autosaves and coalesce only redundant saves. Inspect `GetRequestBudgetForRequestType` for the operation and account for both read and write pressure. Throttle background work before exhausting the lease window.
- For a bounded outer loop install [Retry](../assets/templates/Retry.luau) beside Profile. Inject a clock (`now`, `sleep`, `jitter` returning a fraction), a monotonic deadline, a budget predicate and a single-attempt adapter. Return `ok` on success, `denied` for a definitive rejection, `uncertain` if commit state is unknown and `retry` only on a known transient non-commit. A deadline bounds new attempts, not in-flight network calls. Retry transient failures in order with capped exponential backoff and jitter outside callbacks. Example delay in seconds is uniform from zero to `min(8, 0.5 * 2^attempt)` for at most four retries, bounded by remaining lease and shutdown time. Stop on invalid data or lost ownership. A network failure can follow a successful commit. Reconcile with a fresh authoritative transform or an uncached read and revision check. Never blindly replay a non-idempotent mutation.
- Have PlayerRemoving and BindToClose join the **same** close operation per key. Stop new actions, drain accepted changes, write final state and release the owned lease in one transform. Close distinct keys with bounded parallelism and a deadline. If final persistence is uncertain, record the failure, do not report success or forcibly clear a rival lease. A crash can still lose unsaved changes.

## Receipt decision

Register one server-side `MarketplaceService.ProcessReceipt` for all developer products. Resolve `PlayerId` and `ProductId` independently of prompt state. A Store tab purchase can arrive on join and two servers can process the same receipt concurrently. Route all grants through the profile writer and verify the committed operation before acknowledging it.

| Evidence | Return value and recovery |
| --- | --- |
| Valid product and recipient, grant and `PurchaseId` confirmed in the same committed revision | Return `Enum.ProductPurchaseDecision.PurchaseGranted`. |
| Matching prior grant already persisted | Return the same success decision without another grant. |
| Unknown product, unavailable session, conflicting identity, lost lease or uncertain commit | Return `Enum.ProductPurchaseDecision.NotProcessedYet`. Diagnose the conflict or reconcile the key. Never depend on a timed retry. |

Bind durable proof to the recipient, product and granted benefit. Keep historical product mappings stable. The sample records only a soft-currency amount per trusted operation ID. Its normal update rejects any change that drops or alters earlier receipts, including a stale snapshot with an empty ledger. Keep proof for every replayable receipt. Measure serialized size and the cost of scanning the ledger before growth requires a separate archival protocol. Cross-key recovery needs explicit reconciliation.

## Mock checks

Give each mock update a deep copy. Simulate callback re-entry, transport failure before and after commit, stale revision, lock takeover, double close and a future schema. Assert no save after a failed load, no stale release, no duplicated grant, and no mutation of the old object when migration fails. Use integer wall-clock seconds for Profile. In the mock, call `Profile.credit` inside `change` with a trusted operation ID and amount. The sample supports one legacy shape and soft-currency grants only. It has no network adapter, shutdown scheduler or production receipt processor.
