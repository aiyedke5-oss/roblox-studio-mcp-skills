# GUI component verification

## Offline

Follow the [offline prerequisites](../docs/testing.md) first. From the checkout root run these commands with Python 3.12+.

```sh
python3 -B scripts/validate.py
python3 -B -m unittest discover -s tests -v
```

The validator checks relative links with case, reference discovery, frontmatter, approved media, media separation and common private-path or token patterns. Review staged files and decoded images manually as well. The tests install into temporary directories, preserve edited or unmanaged copies, run the preview builder and exercise removal.

## Play Client

```sh
python3 skills/roblox-gui-design/scripts/bundle.py tests/Play.client.luau ../probe.luau
python3 skills/roblox-gui-design/scripts/bundle.py tests/Input.client.luau ../input.luau
```

Start a disposable Play session. Run the resulting chunk once in the client, with normal motion enabled. The [probe](Play.client.luau) checks classic style defaults and overrides, interrupted counters, crop position, cancelled and completed flights, three-source merge, ring and particle cleanup and fast page reversal. It destroys only its temporary ScreenGui. Confirm the returned PASS result and inspect Output.

Run the [miniature](Input.client.luau) separately using the [preview instructions](../skills/roblox-gui-design/references/modules.md). Select 15, 30 and 60 rapidly. Only 60 should remain marked. Press 15, drag out and release. The value must stay 60 and scale should return to 1. Close and reopen.

## Visual acceptance

Try these in independent sessions with the installed skill. Check the [classic design guide](../skills/roblox-gui-design/references/classic.md) both with personal examples available and with a clean profile.

| Brief or fixture | Expected result |
|---|---|
| “Bana Rebirth GUI oluştur” in a simulator with one gain and no paid skip | One paired row, prominent arrow, real reset consequence, labeled meter and one centered action. |
| The same request with two distinct gains | Two aligned pairs with a meaningful icon and color per stat. |
| “Klasik simülatör için envanter ve HUD yap” | Matching art direction across an item grid and compact HUD, each with its own composition. |
| “Stud olmasın” | Plain surfaces, preserving the remaining design choices. |
| A rounded, minimal design explicitly requested or a scoped fix to one | Honor that style and scope. |
| Racing HUD with no decorative motion | Keep the road visible and the split time stable across digit changes. |
| Horror journal with an existing paper style | Preserve the paper treatment, skip ambient effects and restore focus on close. |
| Portrait strategy research comparison | Keep costs and penalties paired with their values. Reach the last choice by touch. |
| Rejected reward followed by a confirmed retry | Show one success, no duplicate credit and no stale error after reopen. |

Inspect rest, hover, press, action and interruption in Play. Repeat with wide, short and portrait viewports. A resized GUI root checks layout only. Physical input, account-specific image grants and live persistence require separate verification. Compare a real frame with the [review guide](../skills/roblox-gui-design/references/quality.md) before recording a new demo. GitHub automation only runs the offline checks.
