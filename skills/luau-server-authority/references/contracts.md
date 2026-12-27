# Narrow remote contracts

Decide what the client is allowed to **ask**. Reject extra fields before copying or iterating a large structure. Use byte limits and valid UTF-8 for text, bound arrays by a counted walk, reject sparse and mixed keys and bound depth. Never accept arbitrary instance paths, dynamic require IDs or code. A type annotation alone cannot validate wire data.

| Intent | Inputs | Server evidence |
| --- | --- | --- |
| Buy one unlock | Catalog ID and sequence | Loaded session, canonical price, stock, entitlement and integer funds |
| Claim round reward | No client result fields | Server round completion, eligible participant, reward table, unclaimed round |
| Use a terminal | Registered terminal reference | Expected class, ancestry, active zone, permission, alive rig, validated range and line of sight |
| Attack | Bounded direction or ability ID | Server phase, equipped ability, accepted origin, collision and team checks |
| Join matchmaking | Mode ID from a short allowlist | Current lobby session, party membership, eligibility, fresh server ticket |
| Drive | Seat session, increasing sequence and two axes | Current driver and rig, bounded axes, active control window |

Treat money, inventory, rank, match wins, reward size, damage, hit reports, purchase confirmations and proposed movement as untrusted. Check every numeric component for finite values before comparisons. Compute distance between **server-accepted** positions, checking the target is still anchored or otherwise controlled. Revalidate after yielding. Network owners can influence replicated assemblies and contact events. A client-owned root position or Touched event by itself does not prove proximity. Use the game's authoritative movement history. If that evidence is unavailable, deny high-value actions instead of widening the range.

Separate per-player request budgets from action-specific cooldowns. A cooldown starts on accepted gameplay, including a missed committed swing. Count invalid attempts against the request budget. Limit logs by player and fixed reason codes. Never record raw payloads. Clear state on leave.

## Runnable server modules

Copy the linked ModuleScripts into one ServerScriptService folder. They have no implicit service lookups. Supply dependencies explicitly. Use one shared state per loaded session. For the complete network wiring of the original string-only demo, see the shop reference. Its contract is separate from the structured request below.

1. [RateLimiter](../assets/templates/RateLimiter.luau) creates a token bucket. Call `take` before decoding, with a monotonic server clock. Call `commitCooldown(now, duration)` only at the final action gate. Give each known action its own instance. [Rejections](../assets/templates/Rejections.luau) yields one summary count per interval per session. Map errors to fixed server codes outside this module.
2. [RemoteValidator](../assets/templates/RemoteValidator.luau) accepts exactly `{itemId = "Lantern", sequence = 1}`. Pass only the engine caller's loaded state to [InventoryService](../assets/templates/InventoryService.luau), never a requested owner. Inject [PurchaseValidator](../assets/templates/PurchaseValidator.luau) and a private catalog dictionary. No callbacks may yield or mutate the input during validation.
   Construct the service with `InventoryService(RemoteValidator, PurchaseValidator, catalog)`. Use `{active=true, coins=100, owned={}, lastSequence=0, lastRound=0}` for a fresh **test** session, with a separate `RateLimiter(2, 4, os.clock())`. After checking argument count, call `service.buy(session, budget, os.clock(), payload)`. The caller is responsible for prior load, authorization and lifecycle checks.
3. For one-time purchases, store the service's last accepted sequence and item with the grant. Subsequent sequences advance by one. A retry of the last accepted pair succeeds only while the unlock still exists. On `conflict`, pause spending and reconcile the session. Regranting or charging again could compound the inconsistency. Reject stale or different reuse. Keep the catalog stable for the operation. Use one writer. Send generic failures to the client.
4. Invoke the reward function only from a trusted round controller with its own participant eligibility and increasing round number. This example supports in-order settlement. Use a durable per-operation ledger for out-of-order settlements, session changes and developer products. Never expose the award function as a remote. Use MarketplaceService.ProcessReceipt for developer products and record PurchaseId with the grant before acknowledgment.

In an isolated place, try wrong types, negative price fields, another owner, unknown IDs, insufficient funds, malformed sequences and a burst. Assert unchanged rejected state, a second player with independent budget, recovery after refill, no replay credit and no unauthorized round reward. On shutdown or removal release the session and clear the limiter and log. These modules do not perform I/O, persistence, identity lookup or wire-level size enforcement.
