# Sunfin Bay

A local, editable Studio demo of an island menu, session wallet, surf shop, bag and settings. The shop spends fictional coins. Nothing persists across sessions. The source is included so you can inspect the entire Edit command before running it.

![Sunfin Bay's three product cards and session balance in Studio](images/shop-desktop.jpg)

## Build in an empty file

1. Start with this checkout and a separate empty local Studio file. A Baseplate or SpawnLocation counts as content. Use only a new scratch file. The installer requires Edit, zero place and universe IDs, an empty Workspace apart from Camera and Terrain, and empty StarterGui, StarterPlayerScripts, ReplicatedStorage and ServerScriptService. It adjusts demo lighting, camera and screen orientation. If a guard fails, use a different empty file. Keep existing projects intact.
2. Review the [installation wrapper](../demo/Install.luau), [scene](../demo/Scene.luau), [editable UI](../demo/Interface.luau), [client](../demo/Controls.client.luau) and [server](../demo/Shop.server.luau). The [assembler](../demo/assemble.py) combines these with ten [UI modules](../skills/roblox-ui-auto-layout/references/modules.md) and the private [rate limiter](../skills/luau-server-authority/assets/templates/RateLimiter.luau). No third-party code, HTTP fetch or asset upload is part of assembly.
3. Both original Roblox image IDs were **Restricted** in Creator Hub. If you lack access, import the included [atlas](../skills/roblox-ui-auto-layout/assets/sunfin/Atlas.png) and [stud](../skills/roblox-ui-auto-layout/assets/sunfin/Stud.png) into an authorized account with permission. Preserve the pixel dimensions. Use their new numeric image IDs in place of `ATLAS_ID` and `STUD_ID` below. This substitutes the IDs in memory and resets the verification note. Omit the entire `--images` option only when the original IDs are available to you.

```sh
python demo/assemble.py --images ATLAS_ID STUD_ID > ../SunfinEdit.luau
```

Use Python 3.12+ in a UTF-8 shell from the repository root. Choose an unused destination before redirecting output. In PowerShell 7 you can pipe the command output to `Set-Clipboard` instead of redirecting it. Review the generated text. In the dedicated local file run the whole command **once** with Edit script-source write access, using the Studio Command Bar or an available `execute_luau` call targeting Edit. Rebuild in a fresh file. A second install refuses occupied roots.

4. Inspect `StarterGui.SunfinGui.Root`. The modal is hidden initially. For a design preview on a copy, reveal both `Overlay` and `Overlay.Panel` and hide Hero and Dock. Restore their original visibility before Play. In Play, use **Explore** to switch to the character and **Menu** to return. Buy Coral Board, try Duck Float, then use **Bag → Pin to HUD**. Toggle **Settings → Reduce motion**. Stop and check the authored values again.
5. Save locally if desired. Discard the scratch file to undo. No publish, data-store access, paid product, permission expansion or audio is required.

## Explorer ownership

| Edit path | Purpose |
| --- | --- |
| `Workspace.SunfinBay` | Island models, spawn and scenery |
| `StarterGui.SunfinGui` | Direct persistent ScreenGui with 218 authored descendants |
| `StarterPlayer.StarterPlayerScripts.SunfinClient.Controls` | One LocalScript binds the live PlayerGui copy and owns the menu camera |
| `ReplicatedStorage.Sunfin` | Client-readable presentation modules and the Request RemoteEvent |
| `ServerScriptService.SunfinServer` | Shop script and RateLimiter. Server checks the request and owns prices, balance, ownership and pin |

## Observations · 2026-12-25

Windows Studio 0.751.0.7511605, separate unpublished file, solo Play, simulated mouse input and Studio device profiles. Captures span development and retests. Dimensions below are logical root sizes, which can differ from screenshot pixels.

| Case | Evidence and scope |
| --- | --- |
| A · editable UI | [Edit](images/menu-edit.jpg) and [Play](images/menu.jpg). After Stop the original hierarchy still had 218 descendants, 350 coins and no runtime binding. A deliberate late build error removed the staged roots and restored the test clock and camera field of view. |
| B · original art | Nine icon crops in image `80591341535183` and tile `72939595953404`. Both returned as Image assets. Preload used representative instances. All 18 image views reported loaded after visiting the shop, pinning and entering Explore. Some hidden views load only once shown. Both IDs were Restricted. Moderation verdict and use by another experience remain unverified. |
| C · studs | Five tiled layers with 32 × 32 local pitch across the action, header and item wells. Resizing retained the pattern. One label per surface. |
| D · button motion | Hover and selection reached 1.025, press 0.955, idle 1. A twice-bound probe recorded 10 actions from 10 rapid clicks. Toggling Active refreshed once, then zero times after disposal. |
| E · transitions | Five shop and five bag cycles produced 10 Open and 10 Closed states, with 218 descendants before and after. Eight rapid reversal pairs ended Closed on a separate probe. [Reduced motion](images/settings.jpg) settled at scale 1. These are behavior checks, not a heap profile. |
| F · layout | [Desktop 1583 × 706](images/shop-desktop.jpg), [phone 750 × 323](images/shop-landscape.jpg), [phone 401 × 720](images/shop-portrait.jpg) and [tablet 1375 × 974](images/shop-tablet.jpg). Each visible shop had 14 text objects, nine loaded images and four buttons. No reported text overflow or button collision at the tested sizes. The first portrait menu overlapped mobile controls. [Retest after moving the dock](images/menu-portrait.jpg). Also inspected the shop at 374 × 608 and 666 × 316. |
| G · respawn | The first session lost the menu camera on character reload. After camera rebinding a server-triggered respawn kept one marked screen and one marked controller, restored Scriptable at (0, 11, 39), retained 100 coins and accepted subsequent input. |
| H · placement | An isolated Edit fixture and offline mocks found 15 expected issues, no findings in the control group and an explicit partial result on a capped scan. An audit of the final five demo roots visited 788 instances with no findings and no truncation. [Audit contract and limits](../skills/roblox-ui-auto-layout/references/explorer-architecture.md). |
| I · server decisions | Rapid double purchase charged 250 once, leaving 100 from 350. Duck Float at 175 showed [insufficient funds](images/rejection.jpg). An extra price argument and an unowned pin returned invalid. Triggering a locked bag action in the test client showed “Request rejected. Nothing changed.” and restored the lock. A legal pin [updated the bag](images/bag.jpg). |
| J · paired task | See the [two independent favorite-toggle outputs and observed differences](benchmarks.md). |

## Limits

The pictures are Studio captures. Device profiles cannot establish physical touch, gamepad comfort or behavior on low-memory hardware. Selection was exercised via Studio, without a hardware controller. The demo uses English copy and fixed card counts. A full localization, maximum text-size and assistive technology matrix remains open. No live multiplayer, production persistence, network-loss endurance or published-experience permission test was performed.

### Local regression run

All eight skill folders passed skill-creator validation. Luau compilation covered the standalone files and documentation examples, plus the assembled Edit command in the Python suite. The offline run included 14 layout cases, invalid dimensions, the earlier security, profile and Terrain fixtures, and installer migrations from extracted v0.1.0 and v0.2.0 trees. Both upgrades ended with eight managed packages. The workflow file was linted locally. For subsequent pushes, check [hosted results](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml) by commit. CI runs offline checks only.

For art provenance and exact prompts see [artwork](../skills/roblox-ui-auto-layout/references/artwork.md). For reproducible offline checks see [testing](testing.md).
