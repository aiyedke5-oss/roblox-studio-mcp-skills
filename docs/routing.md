# Choose a creative workflow

Run `python3 scripts/route.py "Roblox sword model, trail particles and inventory GUI" --json`. The local helper suggests [Modeling](../skills/roblox-mesh-materials/SKILL.md), [VFX](../skills/roblox-vfx/SKILL.md) and [GUI](../skills/roblox-gui-design/SKILL.md) in that order. Agree on the object's scale and pivot before placing trails or framing its icon.

Use `--include` or `--exclude` with one catalog name per flag. Report available tools with repeated `--available` options. The helper recommends steps using a limited vocabulary. It cannot inspect Studio, grant access or activate a skill.

## Local client enumeration

With a trusted Codex CLI available, run `python3 scripts/check_discovery.py` from the checkout. This optional check creates temporary projects and verifies the reported skill paths. Test a real request separately to confirm selection.
