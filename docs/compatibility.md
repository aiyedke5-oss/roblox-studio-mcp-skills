# Studio MCP capability audit

Checked 2026-12-25 on Windows. Studio reported `0.751.0.7511605` in a disposable local file. The installed stdio bridge and the updated build both reported `RobloxStudio 1.0.0` on MCP `2025-06-18` and listed 50 tools. This is a snapshot. At runtime prefer the current client's schema over examples or [the Studio guide](https://create.roblox.com/docs/studio/mcp). For instance the guide's `skill` entry was absent here. The bridge exposed separate list and load calls and a separate video tool.

The [Sunfin run](sunfin.md) verified local image handles, two approved uploads and local Edit and Play rendering separately. These observations do not establish moderation status or public access. For local imports use Asset Manager or a currently supported workflow. Never treat a temporary tool URI as a persistent content ID.

## v0.4.0 development pass

The same Windows build exposed 50 bridge tools. The local [Tidebound](../demo/tidebound/README.md) tests used a local file, separate Edit, Server and Client calls, real input events, video capture, Studio device emulation and temporary network shaping. On reopening a place the first Studio ID could go stale. Re-enumerate by exact file and mode and verify state before repeating a mutation. A successful mouse request left a phone-emulated panel closed on one attempt. Read back the visible state.

The bridge's single play toggle still lacks a player count. The separately guarded [integration runner](../tests/qa_tidebound.luau) used [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService) from Edit to start a local server and two clients. See [measured scope and teardown](qa.md). Device simulator service details are build-specific. Recheck the current API before using saved commands.

## Recheck on 2026-12-27

A fresh Windows Studio connection exposed the same 50 names. The original table below is a schema inventory. The [field report](field-report.md) records the new Edit and Play checks. Opening a local unpublished file, checking Studio state, inspecting the tree, creating a script through multi_edit, running Luau in Edit, Server and Client, mouse input, console output, viewport capture and returning to Edit were exercised. The device simulator was accessed through Luau in this build. It had no separate preset tool. A reported input success could still miss the target.

- **Startup**. With no file open the connected skill list returned a place error. Match the intended instance, open only a scoped file or template, re-list and check the returned ID. Read the available skill list and best practices before implementation.
- **External effects**. The connected rbx-generate-animation guidance warns that external-client generation also attempts to publish a new Animation. Confirm scope before every new job, including regeneration. Inspect publishedAssetId and publishError separately. Local temporary clip registration was sufficient for the tests.
- **Import**. Use the Importer for local OBJ. In this schema the Open Cloud file types included FBX, glTF and GLB. Check [Open Cloud through Studio](https://create.roblox.com/docs/studio/mcp-open-cloud) and permissions before an authorized upload. A temporary IMAGEID handle does not grant an asset ID. Never publish a place to satisfy a check.
- **Troubleshooting**. See [device and race probes](../skills/mcp-playtest-debugger/references/probes.md). The [older standalone bridge](https://github.com/Roblox/studio-rust-mcp-server/releases) is archived. Use current Studio Assistant settings to configure the built-in server.

## Connection contract

1. Call `list_roblox_studios` first. Match file or place and re-list after closing, switching or losing a connection. Pass the returned `studio_id` to every other call. Inspect available Roblox guidance and best practices when required by the server.
2. Check `get_studio_state`. Choose exactly one `datamodel_type` from `Edit`, `Client` or `Server` as available. Edit changes may persist across Stop even when made during Play. The running client and server do not pick them up automatically. Recheck after every transition. Runtime objects disappear on Stop, external side effects may persist.
3. Read the current `tools/list` input schema for types, enums and nested structures. The inventory below records all top-level arguments other than `studio_id`. A question mark marks an optional field. For example, each `multi_edit` edit specifies `old_string` and `new_string`, optionally `replace_all`. For an existing script omit `className` and verify a unique exact match first. Job-capable tools may return a job ID. Check that job before resubmitting.
4. Access labels below are practical prerequisites, not named OAuth scopes. Read needs access to the target, write/code needs explicit editing or execution scope, input/session changes the active session. Assets may require rights, quotas or uploads. External, file, delegated and cloud operations require appropriate separate authorization. Check client policy and actual denials. `get_permissions` returned `PLACE_NOT_PUBLISHED` here. Never publish or broaden access to unblock a check.

The bridge declared **no output schemas**. Result summaries below describe tool contracts or expected effects. Unspecified means the signature gives no mode selector and we did not establish a universal mode. [Test evidence](verification.md) distinguishes observed results from schema-only coverage. We did not run all 50 tools, request privileges or invoke paid generation.

| Tool | Additional arguments | Context / access | Result or effect to verify |
| --- | --- | --- | --- |
| `auto_setup_avatar` | `align_front_angle?, async?, classifications?, decal_to_dynamic_head?, enable_additional_head_processing?, instance_path?, non_humanoid_rigging?, r15_plus?, reduce_triangles?, setup_type?` | Unspecified / asset | Rigged model beside source |
| `capture_plugin_gui` | `plugin_gui_id` | Visible widget / read | Widget image |
| `character_navigation` | `datamodel_type, instance_path?, speed_multiplier?, x?, y?, z?` | Client / input | Movement request, verify final position |
| `close_place` | — | Open / session | Close status, may prompt and invalidate ID |
| `create_skill` | `skill_body, skill_description, skill_name` | Unspecified / external | Publishes Studio skill, unrelated to local Codex installation |
| `edit_skill` | `new_description?, new_name?, new_skill_body?, skill_name` | Unspecified / external | Changes a user-created Studio skill |
| `execute_luau` | `code, datamodel_type, timeout?` | Edit, Client or Server / code | Returned value or execution error, no transaction |
| `generate_animation` | `datamodel_type, duration?, inputAssetId?, instance_path?, textPrompt?` | Edit / asset | Animation generation or conversion |
| `generate_animation_from_video` | `datamodel_type, instance_path?, video_path` | Edit / asset | KeyframeSequence from local video |
| `generate_avatar` | `async?, attachedImageUri?, avatarName?, dynamicHead?, pipelineName?, r15Plus?, textPrompt` | Unspecified / asset | Generated rig |
| `generate_material` | `async?, baseMaterial, materialDescription, materialId, materialPattern` | Unspecified / asset | MaterialVariant name and base material |
| `generate_mesh` | `async?, hintImage?, maxTriangles?, partNames?, segmentation?, size?, textPrompt?` | Unspecified / asset | Inserted model, verify children |
| `generate_procedural_model` | `async?, attachedImageUri?, partNames?, prompt, segmentation?` | Unspecified / asset | ProceduralModel |
| `generate_scene` | `async?, boundingBoxPosition?, boundingBoxSize?, images?, textPrompt?, useMeshGen?` | Unspecified / asset + code | Scene, generated script runs |
| `generate_texture` | `async?, hintImage?, instance_path?, keepExistingUv?, model?, textPrompt?` | Unspecified / asset | Replaces source in place |
| `get_best_practices` | `area?, query?` | Connected / read | Feature index or detailed guidance |
| `get_console_output` | — | Open / read | Output text, no side or time filter |
| `get_permissions` | `experience_id?` | Experience / read | Scopes and capabilities or denial for unpublished place |
| `get_roblox_skill` | `skill_name` | Connected / read | Named guidance |
| `get_studio_state` | — | Connected / read | Mode, available models and focus |
| `http_get` | `context_lines?, query?, return_full?, url` | Connected / read | Allowlisted documentation or matches |
| `insert_asset` | `assetId, assetName?, assetType?, datamodel_type, parentPath?` | Edit / asset | Inserted content, inspect descendants before Play |
| `inspect_instance` | `datamodel_type, path` | Edit, Client or Server / read | Properties, attributes, children or matches (up to 20) |
| `list_place` | `group_id?, page_index?, page_size?, query?, source, universe_id?` | Start page / read | Paged places or templates |
| `list_plugin_actions` | — | Studio / read | Toggle actions and IDs |
| `list_plugin_guis` | — | Studio / read | Visible widget IDs |
| `list_roblox_skills` | — | Connected / read | Names and descriptions |
| `list_roblox_studios` | — | Discovery / read | Instances with IDs and place or file hints |
| `multi_edit` | `className?, datamodel_type, edits, file_path` | Edit / write | Single script change or creation status |
| `open_cloud_invoke` | `body?, bodyEncoding?, endpoint, files?, method, scopes?` | Unspecified / cloud | HTTP status and body, endpoint-specific scopes |
| `open_place` | `file_path?, place_id?, universe_id?` | Start page / session | Opens file or place, can join Team Create |
| `open_plugin` | `data_model?, item_id, open?, plugin_id, plugin_type?` | Action-dependent / session | Changes Studio toggle |
| `request_permission_change` | `allowed?, changes?, experience_id?, http_domains?, permission?, reason` | Experience / external | User approval prompt for permissions |
| `save_place` | `notes?` | Open / write | Save status, local file or cloud version |
| `screen_capture` | `camera_position?, capture_id, datamodel_type, look_at_position?` | Edit or Client / read | Image of focused viewport |
| `script_grep` | `datamodel_type, query` | Edit, Client or Server / read | Up to 50 content matches |
| `script_read` | `datamodel_type, end_line_one_indexed_inclusive?, should_read_entire_file?, start_line_one_indexed?, target_file` | Edit, Client or Server / read | Line-numbered text, inclusive one-based ranges |
| `script_search` | `datamodel_type, keywords` | Edit, Client or Server / read | Up to 10 fuzzy script names |
| `search_asset` | `assetType?, audioMaxDuration?, audioMinDuration?, excludeSources?, facets?, groupId?, groupName?, includeSources?, maxPriceCents?, maxResults?, minPriceCents?, priceFilter?, query?, scope?, tags?, verifiedCreatorsOnly?` | Unspecified / asset read | Catalog or inventory metadata |
| `search_game_tree` | `datamodel_type, head_limit?, instance_type?, keywords?, max_depth?, path?` | Edit, Client or Server / read | Flat hierarchy, depth default 3, max 10, default 200 rows |
| `segment_mesh` | `instance_path?, parts` | Unspecified / asset | Named segments |
| `start_stop_play` | `is_start` | Edit to Play or back / session | Transition acknowledgment, check state |
| `store_image` | `filePath` | Unspecified / file | Local PNG or JPEG up to 5 MB to an `IMAGEID_` handle |
| `subagent` | `description, subagent_type, task` | Unspecified / delegation | Delegated task response |
| `submit_feedback` | `feedback` | Unspecified / external | Sends feedback to Roblox |
| `upload_image` | `imagePaths` | Unspecified / external | Reachable HTTP(S) URLs to uploaded content IDs |
| `user_keyboard_input` | `actions, datamodel_type, plugin_gui_id?` | Edit or Client / input | Input dispatch, verify effect |
| `user_mouse_input` | `actions, datamodel_type, plugin_gui_id?` | Edit or Client / input | Input dispatch, verify effect |
| `video_capture` | `datamodel_type, is_start` | Client / read | Recording start or stop result |
| `wait_job_finished` | `jobId, timeout?` | Job / read | Job state and details, can time out |

## Input details for common calls

- `search_game_tree` accepts a dot path, optional class or keyword filters and depth and result caps. Narrow a large subtree before inspecting ambiguous matches. With `script_read` set `should_read_entire_file` to false and supply both line bounds for a slice.
- Supply `code` as a Luau string and `timeout` in seconds for `execute_luau`. Prefer returning a small result to dumping the entire tree. A tool can return a text error or incomplete data. Verify side effects with a separate read.
- For `start_stop_play` send `is_start` as true or false. For `screen_capture` pass a unique string `capture_id`. Optional camera coordinates are numeric triples. Client focus is necessary to capture the running UI.
- Search metadata before inserting a numeric `assetId`. Specify a reviewed `parentPath` in Edit when supported. Some generation calls accept optional `async`. After an uncertain response inspect the job and the actual instance tree, without starting a second job.
- The Creator Hub [guide index](https://create.roblox.com/docs/llms.txt) and [Engine index](https://create.roblox.com/docs/reference/engine/llms.txt) locate current pages. The observed `http_get` accepts allowlisted Markdown or index URLs, not arbitrary sites.

## Fallbacks

- Missing connection or read tools → review supplied source, Explorer properties or exported logs only. With no Studio session, report live checks as NOT RUN.
- No edit or execution → propose a patch for the source of truth or document the Studio action. Never present it as applied. Split expensive work into bounded subtrees. The local `execute_luau` timeout defaults to 300 seconds with a maximum of 900. A frozen main thread can lose the connection even earlier.
- No play control or capture → specify a manual Studio mode, action, expected state and screenshot or Output evidence. Missing server visibility leaves server claims unverified.
- Asset creation unavailable → use an authorized library or a clearly labeled greybox. Use Studio's 3D Importer for local models. Asset ID insertion is a different operation. Check rights, object counts, scripts and collision in isolation before reuse.
