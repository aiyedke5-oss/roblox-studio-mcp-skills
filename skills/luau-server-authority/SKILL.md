---
name: luau-server-authority
description: Design or audit server-side validation of Roblox Luau RemoteEvents, RemoteFunctions, player permissions, currency, inventory, vehicle controls and cross-server matchmaking with MemoryStore and MessagingService. Excludes physics prediction setup.
---

# Luau server authority

Keep handlers, validators, reward tables and private state in ServerScriptService. Share only narrow endpoints in ReplicatedStorage.Remotes and safe types. Trace every shop, ability and reward button to the server's rejection and success paths. Hiding or disabling a control grants no authority. Before creating or moving instances, check audience, authority, clone lifetime and Edit ownership. For uncertain placement or a read-only audit, use [Explorer architecture](references/explorer-architecture.md).

Trace each client request to the server mutation it can cause. Preserve the project's remote contracts where safe. For a review, report findings with handler paths, evidence, impact and recommended fixes. Keep the review read-only. This workflow does not require changing `Workspace.AuthorityMode`.

## Establish trust at the handler

1. Map every entry point for the same action, including prompts and alternate remotes. Use the engine-supplied first `Player` argument of `OnServerEvent` or `OnServerInvoke` as the caller. Resolve that player's loaded profile on the server. Fail closed on missing, stale or invalid data.
2. Apply a server-side budget per player and action before expensive work. Count malformed attempts too. Share limits across equivalent routes, bound key growth and clear state on `PlayerRemoving`. Choose burst and refill rates from legitimate gameplay.
3. Accept narrow intent. Validate types, bounded lengths, table shape and allowed IDs. For quantities require finite, positive integers within limits before arithmetic. For instances check class, ancestry and permission. Derive prices, rewards, ownership and recipient eligibility from trusted server state.
4. Check context at use time, including role, unlocks, proximity and cooldown where relevant. Treat client-controlled physics as weak evidence. Restrict outbound data to what that recipient may see. Use a bounded return value on every `OnServerInvoke` path. Avoid depending on `InvokeClient` for authority or progress.

## Keep transactions consistent

- Validate funds, capacity and ownership together. Compute both resulting balances and inventory before committing. Keep a single writer and avoid yields between final checks and mutation. If work yields, serialize per profile and revalidate the session and state afterward.
- Define replay behavior. A unique unlock can reject already-owned items. For retryable transfers, bind the operation ID to the caller and intent. Recover pending IDs on reconnect, reject mismatched reuse and expire stale IDs before pruning their records. Rate limits alone cannot prevent duplicate grants.
- For persistent rewards, commit the receipt or operation identity with the state change. Keep retryable data-store callbacks free of external effects. Reconcile uncertain writes before retrying. Do not assume atomicity across multiple keys. For developer products, use server-side receipt processing.

For field checks, cooldowns, distance, abuse logging and a tested server-only purchase flow, read [remote contracts](references/contracts.md). Use [sources](references/sources.md) for API and trust boundaries. Keep persistent locks and saves in the profile layer. Combat owns contact, team and damage rules.

For a concrete RemoteEvent purchase and RemoteFunction quote with shared rate limiting, read [the Luau shop example](references/shop.md).

## Follow the action across systems

- For queue contention, late joins or missed match notifications, use [cross-server ticket assignment](references/matchmaking.md) with [MatchTicket](assets/templates/MatchTicket.luau). Keep persistent rewards in the profile service.
- For seat ownership, steering and packet loss, use [vehicle controls](references/vehicles.md) with [VehicleInput](assets/templates/VehicleInput.luau). Identify the physics mode before choosing the controller.

## Verify the boundary

In an isolated fixture only, exercise a valid request, malformed inputs, insufficient funds, unauthorized targets, duplicate or concurrent attempts, bursts and a second player. Compare server state before and after. Rejections must leave balances and inventory unchanged. Verify cleanup on disconnect and recovery after a failed save when applicable. Remove test routes and instrumentation. Distinguish static findings from executed tests.

For Studio work match the place with `list_roblox_studios` and check `get_studio_state`. Inspect authored handlers in Edit, verify outcomes on Server and use Client only for input or display evidence. Without a connection report source-only findings.

**Example** — If a shop accepts a client price, switch the request to an item ID, resolve price from the server catalog and verify a replay cannot charge twice for one unlock.

See Roblox's [security guidance](https://create.roblox.com/docs/scripting/security/client-server-boundary) and [remote semantics](https://create.roblox.com/docs/scripting/events/remote).
