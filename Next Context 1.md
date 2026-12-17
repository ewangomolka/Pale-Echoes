# Pale Echoes — Next Context 1

**17 December 2026 · Milestones 0–8 complete · Playable greybox**

The next proposed goal is a private Windows playtest build labelled **v0.1.0**. The owner has asked how to distribute a build. Export, distribution and the next phase of development still need approval.

## Where to start

Open `project.godot` in Godot 4.8 stable and press F5 (Fn + F5 on some Macs). Start at camp and choose **Enter the mansion**. See the [README](README.md) for controls, tuning, save locations and test commands. Read [AGENTS.md](AGENTS.md) before editing. Preserve existing work and ask before destructive changes.

Pale Echoes is a gothic 2.5D action roguelike. An investigator explores a mansion rumoured to trap spirits and wakes at camp after defeat. The reason for the return and the final objective remain open. The prototype continues until defeat.

## Work completed

| Milestones | What a player can do |
| --- | --- |
| 0–1 · Foundation and movement | Move in a 3D world on the X/Z plane with a fixed isometric camera. Aim independently with the mouse or use the left stick for both movement and facing. |
| 2 · Combat | Fight Chasers, dodge their warning circles, dash through enemies and collect Aura Shards. The original practice arena remains in `Scenes/Main/Training.tscn`. |
| 3–4 · Mansion | Explore the Entrance Hall, Library and Ballroom in seeded sequences. Spawn positions vary. Difficulty rises at depths 4, 7 and 10, then caps. |
| 5–6 · Echoes | Clear an encounter, open the chest and choose one of two eligible Echoes from a pool of 15. Rerolls cost 5 run shards, then 2 more per repeat at that chest. |
| 7 · Camp | Bank leftover shards exactly once on defeat. Spend them on Hearthstone for health or Wind Charm for Mobility weighting. Purchases and banked shards persist in `user://camp.json`. |
| 8 · Integration | Pause to review the build, see room and chest feedback, and review the run summary at camp. Debug overrides support seed, first room, depth and test shards in an isolated session. |

## Playtest decisions to preserve

- The owner likes the camp and the current camera. Keep the fixed orthographic view at 45° yaw and 35.264° downward pitch. The arena rotates separately by 65° so its long edge rises to the right.
- Keep screen-relative controls, retained controller facing at rest and no right-stick aiming. Dashes pass through enemies only during movement. Walls stay solid and occupied endpoints use the last clear position.
- Keep run and banked balances separate. A normal run starts with zero shards. Closing mid-run discards the attempt.
- **Deferred feedback:** The owner would like chests to become less frequent as difficulty rises. Leave the current one-chest-per-room rule in place for now. If revisited, design the reward schedule and exit unlock together. The current exit waits for chest consumption, so a room without a chest would otherwise block progression.

## Verification and repository notes

All 11 headless suites passed at the Milestone 8 checkpoint, including a separate-process save and reload check. The full-loop test simulated encounter completion. Combat has its own tests. Check physical controllers, visuals and Windows performance manually. The macOS headless runs logged a certificate lookup error while tests completed successfully.

The repository tracks the three Resource scripts and their UIDs under `haunted_mansion_dev_pack/starter_templates/`. Keep these dependencies available. The pack's Markdown documents are excluded locally by `.gitignore` and may be absent from a fresh clone. Keep a separate copy of the design pack. At this checkpoint the local `.gitignore`, `.gitattributes` and `.editorconfig` were untracked. Review them before the next commit.

## Proposed next milestone — private Windows playtest

1. **Agree the scope.** Confirm the tester group and version label. Decide whether the existing campsite can serve as the start screen. Add a controls reference, version label and quit option. A custom icon is optional.
2. **Prepare a release configuration.** Hide diagnostic overlays, reset developer overrides and check that the build runs without editor tooling. Review both the Godot AI plugin and its runtime helper autoload in `project.godot` before excluding files. Preserve local MCP access.
3. **Export on the Mac.** Install matching Godot 4.8 export templates if needed. Add a Windows Desktop x86_64 preset and export with debugging off into an ignored builds folder. No project export preset or Windows build was present at this checkpoint.
4. **Test on Windows.** Extract the complete build on a PC without Godot. Check launch, keyboard/mouse and controller input, pause, all three rooms, chests, rerolls, defeat, purchases and persistence after relaunch. Verify the second run starts with zero run shards.
5. **Package and review.** Zip the full export folder with the executable, PCK if separate, required libraries and short tester instructions. Get approval before sharing. Ask testers for the build version, seed, depth, room, input device, expected behaviour and what happened.

**Ready to share when** a tester can complete the loop from the extracted ZIP and retain a camp purchase across restarts without needing the editor or development files.

## After the playtest

Review feedback with the owner before prioritising further work. Candidates include reward pacing, combat balance, ranged and elite enemies, room variety, bosses, story, art direction and audio. Branching routes and the victory condition remain undecided.
