# Roblox Studio MCP Skills

[![CI status on main][ci-badge]][ci-runs] · [GitHub Actions][ci-runs] · [Test results](#test-results) · [Six-month roadmap](ROADMAP.md) · [Asset licenses and permissions](ASSET_LICENSES.md)

[ci-badge]: https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml/badge.svg?branch=main
[ci-runs]: https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/workflows/validate.yml

Use **Codex or Claude Code** to create visual effects, interfaces and 3D models in Roblox Studio. Install one skill or combine all three.

**[Download for Codex + Claude Code](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/archive/refs/heads/main.zip)** · [Quick setup](#install) · [Upgrade guide](docs/install.md#upgrade-to-the-three-skill-collection)

**Windows** · Extract the ZIP, double-click `Install-Windows.cmd` and choose **1** Codex, **2** Claude Code or **3** both. Requires Python 3.12+. [Claude Code plugin setup](#claude-code-without-python) also works without Python.

**Türkçe** · ZIP’i çıkar, `Install-Windows.cmd` dosyasına çift tıkla. Codex için **1**, Claude Code için **2**, ikisi için **3** seç. Kurulumdan sonra uygulamayı yeniden aç.

**[Featured VFX](#featured-vfx)** · **[GUI Showcase](#gui-showcase)** · **[3D Modeling](#3d-modeling)** · [Install](#install) · [Choose a skill](#choose-a-skill) · [Community](#community-adoption--recognition)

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

“Bana kılıç VFX yap” · “Make a sword VFX”. Compare the swing, impact and fade against the frame library. Adapt a VFX Studio preset or build an original effect. Each reference sequence lists its own frame rate, which can differ from the showcase downloads.

## GUI Showcase

Explore five Roblox Studio interfaces at **2304 × 1440**. The [GUI design skill](skills/roblox-gui-design/SKILL.md) includes nine optional references. It can use Codex Image Gen, a connected image tool in Claude, your own artwork or native Studio components.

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

Choose one installation method per client. Both methods include all reference images and frame sheets. [Connect Roblox Studio](#connect-roblox-studio) separately.

Some reference media have unverified redistribution permissions. See the [asset register](ASSET_LICENSES.md) for project work, third-party credits and open questions.

### Windows, macOS and Linux

Extract the [current ZIP](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/archive/refs/heads/main.zip). On Windows, double-click `Install-Windows.cmd`. Alternatively run one command from the folder containing `INSTALL.txt`. The offline installer uses Python 3.12+ and backs up recognized older copies before upgrading. It preserves local edits.

| Install or update | Windows PowerShell | macOS / Linux |
| --- | --- | --- |
| Codex | `./install.ps1 update -Client codex` | `sh install.sh update --client codex` |
| Claude Code | `./install.ps1 update -Client claude` | `sh install.sh update --client claude` |
| Both | `./install.ps1 update -Client both` | `sh install.sh update --client both` |

Restart the client. In Codex CLI type `$roblox-3d-modeling`, in Claude Code type `/roblox-3d-modeling`. You can also select `roblox-vfx` or `roblox-gui-design`. See [single-skill and project installation](docs/install.md) for more options.

### Claude Code without Python

Run these commands in Claude Code, one at a time.

```text
/plugin marketplace add aiyedke5-oss/roblox-studio-mcp-skills
/plugin install roblox-studio@roblox-studio-skills
```

Restart Claude Code. Plugin commands use a prefix, for example `/roblox-studio:roblox-vfx`. See the [Claude Code plugin guide](https://code.claude.com/docs/en/discover-plugins).

## 3D Modeling

The [modeling skill](skills/roblox-3d-modeling/SKILL.md) uses **Blender + Roblox Studio**. You choose the subject, style and features. The six images offer inspiration for shapes, colors, materials and details, even when your model looks completely different.

| Colossus | Griffin | Mimic |
| :---: | :---: | :---: |
| ![Armored machine seen from several angles](skills/roblox-3d-modeling/examples/Colossus_Gorunusler.png) | ![Griffin with layered wing armor](skills/roblox-3d-modeling/examples/Griffin_Gorunusler.png) | ![Treasure chest with articulated legs](skills/roblox-3d-modeling/examples/Mimic_Chest.png) |

[Pumpkin King](skills/roblox-3d-modeling/examples/Pumpkin_King.png) · [Pumpkin King turnaround](skills/roblox-3d-modeling/examples/Gorunusler.png) · [Mimic turnaround](skills/roblox-3d-modeling/examples/Mimic_Gorunusler.png)

### Reference & Credits

We created the Colossus, Griffin, Mimic and Pumpkin King models shown above using our **3D Modeling skill**. Other artists created the original images we used as visual references. Credit for those images belongs to their respective creators.

## Choose a skill

| Skill | Example request | What to check |
| --- | --- | --- |
| [VFX](skills/roblox-vfx/SKILL.md) | Bana kılıç VFX yap / Make a sword VFX. | Check that the trail follows the blade and the light peaks on contact. |
| [GUI](skills/roblox-gui-design/SKILL.md) | Design a seasonal rewards panel with touch controls and gamepad focus. | Check hierarchy, safe areas, input and interrupted transitions. |
| [3D Modeling](skills/roblox-3d-modeling/SKILL.md) | Turn my sketch into a 3D model in the style I described. | Check that the model matches the requested subject, style and features. |

The [task router](docs/routing.md) suggests a starting point. Each skill includes its own instructions, references and tools. Review the [test guide](docs/testing.md) before integrating generated work.

### More GUI examples

[Studio recordings and interaction details](showcase/README.md) · [Image archive](docs/gallery.md)

| Daily Rewards | Pet Fusion |
| :---: | :---: |
| [![Daily Rewards in Turkish with six daily cards and a seventh-day chest](docs/images/gui/daily-rewards.png)](docs/images/gui/daily-rewards.png) | [![Pet Fusion inventory with twelve pets, three slots and a mystery egg](docs/images/gui/pet-fusion.png)](docs/images/gui/pet-fusion.png) |
| **Update Log** | **In-game HUD** |
| [![Update Log in Turkish with four chapters and a treasure event](docs/images/gui/update-log.png)](docs/images/gui/update-log.png) | [![The in-game sidebar with Rewards, Fusion and News shortcuts](docs/images/gui/hud.png)](docs/images/gui/hud.png) |

## Community Adoption & Recognition

### NoniDev’s showcase

Independent creator [NoniDev](https://www.tiktok.com/@nonidev50) chose to feature this project on TikTok and YouTube. The TikTok video reached at least **147,700 views** by January 2, 2027.

<p align="center">
  <a href="docs/images/community/tiktok-feature.png"><img src="docs/images/community/tiktok-feature.png" width="68%" alt="NoniDev showcasing the Nova black hole effect and linking to this repository on TikTok"></a>
  <a href="docs/images/community/tiktok-preview.png"><img src="docs/images/community/tiktok-preview.png" width="29%" alt="TikTok preview showing the VFX and GUI examples with 149.1K views"></a>
</p>

[Watch on TikTok](https://www.tiktok.com/@nonidev50/video/7725638270520003892) · [Watch on YouTube Shorts](https://www.youtube.com/shorts/Jr_aLNmEhPo) · [NoniDev’s YouTube channel](https://www.youtube.com/@NoniDev1)

NoniDev regularly uses the [VFX](skills/roblox-vfx/SKILL.md) and [GUI Design](skills/roblox-gui-design/SKILL.md) skills. After testing the new [3D Modeling](skills/roblox-3d-modeling/SKILL.md) skill, NoniDev shared positive feedback and recommended **blocking out the model’s overall silhouette before adding fine details**.

### GitHub activity

On **January 2, 2027**, the [repository](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills) had **16 stars** and **4 forks**.

| GitHub traffic · 14-day snapshot | Total | Unique |
| --- | ---: | ---: |
| Clones | 8,288 | 1,008 cloners |
| Page views | 2,928 | 928 visitors |

GitHub traffic measures repository activity. It does not show how many people actively use the skills.

<details>
<summary>View GitHub traffic screenshots captured on January 2, 2027</summary>

[![GitHub charts for clones, unique cloners, page views and unique visitors](docs/images/community/github-traffic.png)](docs/images/community/github-traffic.png)

[![GitHub visitor charts, referring sites and popular repository pages](docs/images/community/github-referrals.png)](docs/images/community/github-referrals.png)

</details>

## Test results

On January 2, 2027, **42 of 42 tests passed** locally on Windows with Python 3.12.6 at [`9c83535`](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/commit/9c8353562b8990b28684ac213ad820f6f39a967b), with no skips. [GitHub Actions passed on Ubuntu and Windows](https://github.com/aiyedke5-oss/roblox-studio-mcp-skills/actions/runs/53350745738) for the same commit. The current suite discovers 42 tests, so the earlier 94/94 figure does not apply to this version.

Run `python -m unittest discover -s tests -v` after [setting up the QA tools](docs/testing.md). The [live workflow][ci-runs] also checks repository files, installation and release archives on Ubuntu and Windows. These checks are separate from the test count. See the [Studio checklist](tests/README.md) for visual and device testing.

## Connect Roblox Studio

1. Install Roblox Studio and Codex or Claude Code with local MCP support. Only connect clients you trust.
2. In Studio, open **Assistant Settings → MCP Servers** and enable Studio as an MCP server. Labels may vary by build.
3. Select your client in **Quick connect** if available. Otherwise follow the [Studio MCP setup](https://create.roblox.com/docs/studio/mcp) and the [Codex](https://developers.openai.com/codex/mcp/) or [Claude Code](https://code.claude.com/docs/en/mcp) instructions. Restart the client.
4. Open a disposable local place. Ask your client to run this read-only check before editing.

> List connected Roblox Studio instances. Identify my test place and its mode. Make no changes.

See [package verification](docs/releasing.md), [contributing](CONTRIBUTING.md) and [security](SECURITY.md).
