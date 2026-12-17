# Pale Echoes

## Working agreement

- Wait for the owner's approval of the development plan before starting implementation. The handoff prompt in the pack does not grant approval.
- Inspect the project and active Godot MCP session before editing. Preserve existing files, the development pack and MCP integration. Ask before destructive changes. Never edit generated .godot caches.
- Confirm the target project path and editor version. This project targets Godot 4.8 with GL Compatibility and Jolt. Check any CLI separately because the installed applications differ. Verify version-sensitive APIs.
- Work in the approved scope, one runnable milestone at a time. State intended files and acceptance tests first. After each milestone stop and report changes, launch steps, checks performed, errors, unverified items and next steps.
- Keep prototype defaults configurable. Record owner-confirmed decisions with date and context in OPEN_DECISIONS.md. Flag unresolved choices without silently settling them.

## Read before implementation

The specification is in [haunted_mansion_dev_pack](haunted_mansion_dev_pack/). Its working title refers to Pale Echoes. Paths below are relative to that folder.

- `README.md` and `GAME_DESIGN_DOCUMENT.md` cover the premise, gameplay pillars and complete playable loop.
- `OPEN_DECISIONS.md` distinguishes requirements from provisional tuning and future questions.
- `TECHNICAL_BLUEPRINT.md` defines scene contracts, data ownership and architecture.
- `CODEX_IMPLEMENTATION_PLAN.md` sets milestone order and acceptance criteria. `CODEX_PROMPT.md` describes the handoff and reporting expectations.
- `docs/INPUT_AND_CONTROLS.md`, `docs/TEST_PLAN.md` and `docs/GODOT_REFERENCE_NOTES.md` cover controls, verification and API references.
- `starter_templates/{room_definition,upgrade_definition,camp_upgrade_definition}.gd` already register global Resource classes. Reuse them without declaring duplicate class names.

## Design and engineering rules

- Build an original gothic 2.5D action roguelike. The investigator enters a changing mansion rumoured to hold spirits and wakes at camp after defeat. Leave the cause open. Prioritize readable silhouettes, attack cues and responsive movement. Use original placeholder assets.
- Use GDScript, CharacterBody3D actors on X/Z with Y vertical, replaceable visuals under VisualRoot and fixed angled room cameras. Start orthographic. No orbit or continuous follow.
- Centralize Input Map handling. Use camera-relative movement with normalized diagonals. WASD and mouse floor projection are independent. Controller left stick alone moves and faces. Keep the last direction at rest. Never add right-stick aim bindings, logic or prompts. Ignore drift and switch on meaningful directional input. Give menus visible controller focus and block gameplay under modals.
- Use typed signals and reusable health, attack, dash and pickup components. Hit each target once per basic attack. Resolve each defeat and pickup once.
- Use stable IDs, custom .tres definitions and reusable effect handlers. Keep tuning separate from behaviour. Seed room and upgrade choices reproducibly.
- Keep one player across sequential handcrafted rooms. Separate selection from loading. Require player and enemy spawns, camera anchor, one chest, exit and collision. Track required enemies explicitly. Clean up old rooms. Avoid immediate repeats when possible, handle empty pools safely and scale encounter composition with depth.
- Unlock the chest on clear. Filter by depth, unlocks, prerequisites and stack caps. Draw two distinct weighted options without replacement, handle small pools safely and apply one choice once. Unaffordable rerolls leave options and balances unchanged.
- RunState owns temporary upgrades, seed, depth and run shards. Start every run at zero. Only run shards pay for rerolls. Guard finish_run before emitting signals, bank leftovers once on defeat, clear run currency and persist before returning to camp.
- GameState owns banked shards, unlocks and camp investments. Spend banked shards only at camp. Preference purchases change weights without guaranteeing offers. SaveManager validates versioned JSON under user:// using primitive values and stable IDs. Recover safely from missing or invalid saves. Exclude unfinished runs.

## Verification

Follow milestones 0–8 and defer milestone 9. Run relevant test-plan checks in the matching editor or headless engine. Record version, seed, room and input device for failures. Distinguish simulated input from physical controller tests. Verify repeatable generation, duplicate defeat signals, reroll affordability, modal input isolation and a second run after saving and restarting. Provide manual steps for anything untested.
