# One preference check before design

Resolve each relevant field from the user's request, prior answers, supplied references and target game. Explicit choices take priority. Leave established details alone on a scoped repair. A delegated decision is resolved. If nothing is missing, proceed without asking.

For classic simulator work, the [classic guide](classic.md) already resolves style, frame geometry, stud intensity, panel opacity and icon treatment. Apply each override independently. For example, “stud olmasın” removes the texture while keeping the angular frame, illustrated icons and outlined type. “Sana bırakıyorum” keeps the defaults. Use the game's language and interaction conventions when present.

For a short simulator GUI request on a blank baseplate, use the user's language, balanced motion and unchanged world lighting unless directed otherwise. Ask only about mechanics that materially change what must be shown and cannot be inferred. For a visual prototype with no backend, use replaceable preview data and identify it as such. Never copy gameplay rules from an example screenshot.

Ask only unresolved questions together in one batch, in the user's language. Offer a few relevant choices per question and allow custom answers. Include “Sana bırakıyorum” in Turkish or its equivalent in the user's language on every question where possible. Allow one answer delegating all remaining choices. Use a multi-question picker when available or a compact numbered list if a picker cannot fit the batch. Wait for the answers before design and generation. Never treat silence or a preselected option as consent. Do not ask again about answered fields.

Select the palette independently. Never ask about colors, even as part of a style question. Honor any colors the user already specified.

Use the choices below only for fields still open after applying the project and style defaults.

| Field | Possible choices or question |
|---|---|
| Game genre and theme | Offer plausible genres and settings together or ask only for the missing part. |
| GUI purpose and mechanics | What can players do and what changes? Offer actions from the game. |
| Visual style | Offer contrasting treatments suited to the game, including matching existing UI when applicable. |
| Frame geometry | Angular, softly rounded, rounded or mixed. |
| Stud intensity | None, subtle, moderate or prominent. |
| Panel opacity | Opaque, lightly translucent or transparent. |
| Icon style | Illustrated, dimensional, graphic or another approach. |
| Motion intensity | Minimal, balanced, lively or off. |
| World behind the GUI | Unchanged, slightly dimmed or dimmed. This is independent of panel opacity. |
| Interface language | Offer relevant languages and the game's localization system where available. |

Apply the decisions consistently across screens and states. Use user-directed dimming only as a reversible UI overlay. Delegation covers creative choices, never real charges or invented production rules.
