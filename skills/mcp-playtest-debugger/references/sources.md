# Playtest sources

Checked 2026-12-25 against Roblox Creator Hub. These are API and documentation checks. Verify the current runtime before relying on a feature.

- [Studio MCP](https://create.roblox.com/docs/studio/mcp), [Testing modes](https://create.roblox.com/docs/studio/testing-modes), [Developer console](https://create.roblox.com/docs/studio/developer-console). Studio state, Output, Test, Test Here, Run and Server & Clients. No mode selector in the observed start_stop_play schema. A successful transition does not prove game readiness.
- [Streaming](https://create.roblox.com/docs/workspace/streaming), [Data stores](https://create.roblox.com/docs/cloud-services/data-stores), [Remote](https://create.roblox.com/docs/scripting/events/remote). Streamed instances, external persistence and remote callbacks. Stop does not roll back API calls or release a blocked InvokeClient.
