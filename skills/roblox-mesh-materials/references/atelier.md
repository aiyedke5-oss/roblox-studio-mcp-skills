# Optional studies

## Curved weapon and articulated creature study

This optional Tidebound fixture exercises a curved prop and articulated sections. Check for Blender and a Studio preview target first. Compare the icon and the equipped silhouette at gameplay scale. From this skill directory, run [forge.py](../scripts/forge.py) with Blender 5.2 in a new work directory.

```sh
blender -b --factory-startup --python-exit-code 1 -P scripts/forge.py -- --dest Study --review --sabre Study
```

Optionally open the generated Regent.blend in background mode with `--python-exit-code 1 -P scripts/finish_sabre.py`. [finish_sabre.py](../scripts/finish_sabre.py) preserves the component collection and produces a separate Riptide.blend with a packed UV copy, baked color, roughness and metallic channels. Its optional Geometry Nodes modifier previews smooth normals. Split the green and blue channels of ORM for separate roughness and metalness maps. The red channel is constant white.

Inspect Regent.blend, the turntable frames and Enamel.luau. The sabre extends along local +Y with the palm at zero. Tune the two boundaries of the cardinal spline independently. Sample each section across the bevel, ridge and edge. Mirror the grind depth and follow the same section order through the tip. Use a separate rounded cross section along the guard and seat the stone on stepped rings. Keep the winding check, UV projection and per-object pivot before staging the turntable. Copy the generated module alongside [Inlay](../assets/templates/Inlay.luau) in a scratch place. The first function decodes a named entry and recenters its mesh. Reapply the stored center in joint space on each instance. Use one shared source per articulated section and clone for repeated segments. Adapt the wardrobe and boss bindings to the target hierarchy.

The stream holds little-endian XYZ int16 coordinates in 1/2048 stud units, then triangles of three zero-based uint16 indices and a palette byte. The demonstration carries palette colors and split normals. Blender material nodes and UVs remain in the source. For texture-driven assets export UVs and maps separately. Budget memory on the actual client, inspect winding from both sides, and keep a fallback if mesh allocation fails. A visual blade should be massless with touch, collision and query off. Verify the separate hit geometry on the server.


For a four-stud glazed urn, generate the closed profile first. Verify its proportions and hard rim, place a tileable band across the side strip, then check the join at +X under grazing light. An open pot needs an inner wall, rim and floor.

Use [Lathe](../assets/templates/Lathe.luau) and [geometry](geometry.md) for the urn and [transfer](import.md) for its independent FBX and GLB checks. The palette interchange is specific to this demo. For ordinary production choose the deliverable with the intended consumer first.
