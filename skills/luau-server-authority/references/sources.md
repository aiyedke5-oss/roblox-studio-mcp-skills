# Server authority sources

Checked 2026-12-25 against Roblox Creator Hub. These are API and documentation checks. Verify the current runtime before relying on a feature.

- [Client server boundary](https://create.roblox.com/docs/scripting/security/client-server-boundary), [Remote](https://create.roblox.com/docs/scripting/events/remote), [Network ownership](https://create.roblox.com/docs/scripting/security/network-ownership). OnServerEvent and OnServerInvoke receive the caller. Validate payload shape, finite numbers and context. Physics ownership can invalidate proximity assumptions.
- [MarketplaceService](https://create.roblox.com/docs/reference/engine/classes/MarketplaceService), [Player data purchasing](https://create.roblox.com/docs/cloud-services/data-stores/player-data-purchasing). ProcessReceipt, session locking and idempotent awards. A purchase prompt completion is insufficient. Demo soft currency is separate from developer products.
