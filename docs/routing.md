# Choose a creative workflow

Run `python3 scripts/route.py "Roblox sword model, trail particles and inventory GUI" --json`. The local helper suggests [Modeling](../skills/roblox-3d-modeling/SKILL.md), [VFX](../skills/roblox-vfx/SKILL.md) and [GUI](../skills/roblox-gui-design/SKILL.md) in that order. Agree on the object's scale and pivot before placing trails or framing its icon.

Use `--include` or `--exclude` with one catalog name per flag. Report available tools with repeated `--available` options. The helper recommends steps using a limited vocabulary. It cannot inspect Studio, grant access or activate a skill.

## Example requests

| Request | Recommended reading |
| --- | --- |
| Bana bir hazine sandığı modelle | 3D Modeling |
| Türkçe günlük ödül menüsü tasarla | GUI Design |
| Make a sword VFX | VFX |
| Kılıç modeli, ateş efekti ve envanter arayüzü yap | 3D Modeling → VFX → GUI Design |

A missing tool in the inventory is a status for the user to review. It does not suppress a matching skill. To focus on a specific part of a combined request, try `python3 scripts/route.py "Roblox sword model and inventory GUI" --exclude roblox-gui-design`.

## Local client enumeration

Use `python3 scripts/check_discovery.py --client both` with both CLIs available, or select `codex` or `claude`. The check installs into temporary projects and requests the Codex skill list and Claude Code command inventory without a model prompt. Test Studio access separately.

Use `python3 scripts/route.py "Roblox HUD" --client claude` for tool suggestions without Codex Image Gen.
