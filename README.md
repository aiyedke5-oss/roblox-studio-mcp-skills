# Roblox Studio MCP Skills

Three AI skills for creating **visual effects, game interfaces and 3D models** in Roblox Studio. Install one for a specific task or combine them to take an asset from a Blender study to a playable Studio preview.

**[Featured VFX](#featured-vfx)** · **[GUI Showcase](#gui-showcase)** · [Modeling](skills/roblox-mesh-materials/SKILL.md) · [Install](#install) · [Choose a skill](#choose-a-skill)

## Featured VFX

Select a preview to download the full **2560 × 1440 · 60 fps** MP4. These silent Roblox Studio reels use stepped capture. The previews loop and contain bright flashes.

| **Nova** · Galaxy collapse | **Tutulma** · Rift blade |
| :---: | :---: |
| [![A black hole pulls five figures into a spiral of blue starlight](showcase/vfx/nova.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Nova-1440p60.mp4) | [![An eye opens in a rift and releases a violet blade](showcase/vfx/tutulma.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Tutulma-1440p60.mp4) |
| [↓ Nova · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Nova-1440p60.mp4) | [↓ Tutulma · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Tutulma-1440p60.mp4) |
| **Kor** · Fire wheels | **Kutup** · Frost slashes |
| [![Three wheels of fire carve burning paths across the ground](showcase/vfx/kor.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kor-1440p60.mp4) | [![Blue crescents trace a rapid sequence of sword cuts](showcase/vfx/kutup.webp)](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kutup-1440p60.mp4) |
| [↓ Kor · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kor-1440p60.mp4) | [↓ Kutup · 1440p60](https://raw.githubusercontent.com/aiyedke5-oss/roblox-studio-mcp-skills/vfx-media/Kutup-1440p60.mp4) |

### Reference & Credits

These VFX showcases are AI-assisted technical studies inspired by third-party visual references.

We developed the VFX code, geometry, particle systems, and animations for this project and created custom textures for the showcases.

The original visual concepts belong to their respective creators. These showcases are intended to demonstrate the capabilities of the Roblox Studio MCP Skills project, not to claim ownership of the original designs.

**Original VFX References**

- **Nova · Galaxy collapse** — [@candyousee](https://www.tiktok.com/@candyousee)
- **Tutulma · Rift blade** — [@mostnormalofficial](https://www.tiktok.com/@mostnormalofficial)
- **Kor · Fire wheels** — Original VFX creator: Park Hyun-jun · Reference video: [@lokio289](https://www.tiktok.com/@lokio289)
- **Kutup · Frost slashes** — [@mos2good](https://www.tiktok.com/@mos2good)

**Blender + Roblox Studio + VFX Studio** · [2,700 frames / 2.700 kare](skills/roblox-vfx/frames/index.md) · [Türkçe / English](skills/roblox-vfx/SKILL.md)

“Bana kılıç VFX yap” · “Make a sword VFX”. Önce dört videoyu kare kare incele, ardından Roblox Studio içindeki VFX Studio eklentisinin hazır efektlerini uyarla. Review all four sequences before adapting built-in presets from the VFX Studio plugin. The frame library uses the supplied recordings, with their own frame rates, separately from the showcase downloads.

To use the updated VFX skill, run `python3 scripts/install.py install --skill roblox-vfx` from a checkout of `main`. For an existing installation, follow the [upgrade guide](docs/install.md).

## GUI Showcase

Explore five Roblox Studio interfaces built with custom artwork and native controls. Select a capture to view it at **2304 × 1440**. The [GUI design skill](skills/roblox-gui-design/SKILL.md) explains the workflow, with [implementation notes](skills/roblox-gui-design/references/field-notes.md) from three of these previews.

**Christmas Pass** · Free and premium rewards, quests and a seasonal shop

[![Christmas Pass with a crowned snow lion, XP bar and two reward tracks](docs/images/gui/winter-pass.png)](docs/images/gui/winter-pass.png)

| **Pet Index** | **Daily Rewards** |
| :---: | :---: |
| [![Farm collection with two discoveries, silhouettes and a chick portrait](docs/images/gui/pet-index.png)](docs/images/gui/pet-index.png) | [![Seven daily rewards with the third day ready and a winged chest](docs/images/gui/daily-bonus.png)](docs/images/gui/daily-bonus.png) |
| **Rebirth** | **Update Logs** |
| [![Before and after speed and cash multipliers with a reset warning](docs/images/gui/rebirth.png)](docs/images/gui/rebirth.png) | [![Release archive with a featured Obsidian King encounter and patch notes](docs/images/gui/patch-notes.png)](docs/images/gui/patch-notes.png) |

### Reference & Credits

Inspired by visual references, with custom UI components, icons, layouts, and animations developed for this project.

## Install

Use a checkout of `main` or the [current source ZIP](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/archive/refs/heads/main.zip). Extract it and run these commands from the project folder with Python 3.12 or newer. On Windows use `py -3` for `python3`.

```sh
python3 scripts/install.py doctor
python3 scripts/install.py install --dry-run
python3 scripts/install.py install
python3 scripts/install.py check
```

The default destination is `~/.agents/skills`. For one skill, add `--skill roblox-vfx`, `--skill roblox-gui-design` or `--skill roblox-mesh-materials` to each command. For a project, pass `--root my-project/.agents/skills` consistently.

**Upgrading an existing installation?** Preview `python3 scripts/install.py update --dry-run` and follow the [upgrade and backup guide](docs/install.md). Updates cover these three skills only. Other installed folders stay in place.

## Choose a skill

| Skill | Example request | What to check |
| --- | --- | --- |
| [VFX](skills/roblox-vfx/SKILL.md) | Bana kılıç VFX yap / Make a sword VFX. | Compare all four sequences, adapt VFX Studio presets and check the slash in Play. |
| [GUI](skills/roblox-gui-design/SKILL.md) | Design a seasonal rewards panel with touch controls and gamepad focus. | Check hierarchy, safe areas, input and interrupted transitions. |
| [3D Modeling](skills/roblox-mesh-materials/SKILL.md) | Model a glazed vase with a broad shoulder and a narrow rim. | Inspect topology, scale, UVs and the imported material. |

The [task router](docs/routing.md) suggests a starting point. Each skill includes its own instructions, references and tools. Review the [test guide](docs/testing.md) before integrating generated work.

### More GUI examples

[Studio recordings and interaction details](showcase/README.md) · [Image archive](docs/gallery.md)

| Daily Rewards | Pet Fusion |
| :---: | :---: |
| [![Daily Rewards in Turkish with six daily cards and a seventh-day chest](docs/images/gui/daily-rewards.png)](docs/images/gui/daily-rewards.png) | [![Pet Fusion inventory with twelve pets, three slots and a mystery egg](docs/images/gui/pet-fusion.png)](docs/images/gui/pet-fusion.png) |
| **Update Log** | **In-game HUD** |
| [![Update Log in Turkish with four chapters and a treasure event](docs/images/gui/update-log.png)](docs/images/gui/update-log.png) | [![The in-game sidebar with Rewards, Fusion and News shortcuts](docs/images/gui/hud.png)](docs/images/gui/hud.png) |

## Connect Roblox Studio

1. Install the latest Roblox Studio and a Codex client with local stdio MCP support. Only connect clients you trust. The server can access other places available to your Studio account.
2. In Studio, open **Assistant Settings → MCP Servers** and enable Studio as an MCP server. Labels may vary by build.
3. Select **Codex CLI** in **Quick connect** if available. Otherwise follow the [official Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and [Codex MCP configuration](https://developers.openai.com/codex/mcp/). Restart the client after configuring the connection.
4. Open a disposable local place. Ask Codex to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my test place and its mode. Make no changes.

See [package verification](docs/releasing.md), [contributing](CONTRIBUTING.md) and [security](SECURITY.md).
