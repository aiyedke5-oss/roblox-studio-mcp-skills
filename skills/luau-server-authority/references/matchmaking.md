# Cross-server match assignment

For a player joining an existing public server, first check Roblox matchmaking signals and scoring. A custom queue is useful when specific players must assemble for a round. Define acceptable wait, party rules, capacity, region, cancellation and what happens to players left behind. Track wait percentiles and failed transfers by mode.

## Use one authoritative ticket per player

Keep a versioned MemoryStore hash map in the lobby and worker scripts. Key it by a stable server-derived user key across **all** modes. [MatchTicket](../assets/templates/MatchTicket.luau) handles a single assignment. It expects short ASCII identifiers (letters, digits, underscore or hyphen, up to 64 bytes), an integer Unix clock and a hash map dedicated to its schema. Keep the current nonce tied to the local player session. Use a fresh server-generated nonce per join and a unique route ID per lobby server.

1. After validating a join, capture a fixed `expiresAt`. In `UpdateAsync`, return `Ticket.open(old, nonce, origin, expiresAt, os.time())`. Set the storage TTL in seconds to cover the remaining logical lifetime, including clock margin. An existing live ticket blocks a second join. Reconcile a lost reply by reading the exact key and comparing the nonce. Do not restart an obsolete join.
2. Only after confirmation, put the key and nonce on the appropriate `MemoryStoreQueue` using `AddAsync` with a short expiry. Maintain at most one enqueue operation per local join. Redelivery is possible. On cancellation use a fresh transform returning `Ticket.withdraw(old, nonce, os.time())`. It expires only a matching pending ticket. A concurrent assignment wins if already committed.
3. A worker calls `ReadAsync(1, false, 0)` on a bounded schedule. Handle empty reads and errors with backoff. Check current eligibility, reserve a slot and reuse a unique match ID for retries of that reservation. Invoke the adapter below. Remove a handled item with `queue:RemoveAsync(readId)` before its invisibility timeout. The ID covers the entire read batch. Never acknowledge unresolved items. A read can become visible again even after an assignment committed.

## Server adapter

Place this ModuleScript beside MatchTicket in ServerScriptService. The returned function takes a validated user key, queue nonce, reserved match ID and storage TTL. Service adapters must let transport errors propagate to the module's protected calls.

```luau
--!strict
local Ticket = require(script.Parent.MatchTicket)
local tickets = game:GetService("MemoryStoreService"):GetHashMap("MatchTickets_v1")
local messages = game:GetService("MessagingService")

local function update(key: string, transform: (unknown) -> Ticket.Record?, ttl: number): unknown
    return tickets:UpdateAsync(key, transform, ttl)
end

local function notify(origin: string, key: string, nonce: string)
    messages:PublishAsync("match_v1_" .. origin, { key = key, nonce = nonce })
end

return function(key: string, nonce: string, matchId: string, ttl: number)
    return Ticket.claim(update, notify, os.time, key, nonce, matchId, ttl)
end
```

| Result | Worker action |
| --- | --- |
| `assigned`, `poll` | Assignment committed before notification. The latter indicates a publish error. In both cases the lobby must read and verify current state. |
| `uncertain` | Reconcile by key, nonce and match ID before releasing a slot, acknowledging the read or retrying. |
| `invalid`, `expired`, `rejected` | Inspect for malformed data, elapsed deadline, stale nonce, competing claim or insufficient TTL. Release only your own uncommitted reservation. |

Subscribe once per lobby to its own topic with `SubscribeAsync`. Validate `message.Data` against the local pending set before scheduling a read. Coalesce duplicate hints. Poll pending tickets with jitter and a deadline even when publishing succeeds. Disconnect the subscription on teardown. Guard every queue, subscription and read operation with `pcall`. Keep server access codes, balances and secrets out of messages.

## Complete or recover a round

A single-key update cannot reserve a party or enforce capacity across keys. Use a separate match record with an owner, roster, expiry and explicit forming, ready and aborted phases. Commit ready only after checking every assignment. On a partial failure abort, release confirmed reservations by matching IDs or let them expire, and offer fresh joins. Never teleport on a hint alone.

Before server-side `TeleportAsync`, recheck the ready roster, local player session, ticket nonce, match ID and deadline. Serialize transfer attempts per player. Handle both thrown errors and `TeleportInitFailed`. Resolve destination admission from server records. Deduplicate arrival and use durable profile operations for rewards. Teleport data is unsuitable proof of entitlement.

Simulate a rival winning on callback re-entry, a lost commit response, cancellation during a read, expiry during a request and missed messages with injected functions. For authorized Studio builds supporting same-experience teleport tests, record the actual destination and mode. Test server IDs can differ from production. Isolate live service tests in a designated test experience.
