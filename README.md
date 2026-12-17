# Pale Echoes

[Next Context 1](Next%20Context%201.md) covers completed milestones, deferred feedback and the proposed Windows playtest.

## Milestone 8 — Playable greybox

Open project.godot in Godot 4.8 stable with GL Compatibility and press F5. If the editor was already open during setup, accept the external project settings reload or reopen the project before running. The main scene is Scenes/Main/Main.tscn.

Start at camp and choose **Enter the mansion**. Click a button or navigate with the arrow keys, D-pad or left stick. Confirm with Enter, E or the south face button.

Focus the game window. Walk towards all four walls and try diagonal movement. Aim the gold pointer with the mouse while walking sideways. Move the left stick to face the direction of travel, then release it to check that facing holds. Move the mouse again to resume cursor aim. The bottom overlay reports aim source, movement, facing and stick activity.

Face the red Chaser and click once per strike. The gold arc shows your reach. Three basic hits defeat an opening Chaser. Leave the red circle before the attack lands. Dash while moving to dodge in that direction, or dash from rest to follow your aim.

Defeat every Chaser to unlock the gold chest. Approach it and press E or the south face button. Gameplay pauses while you choose one Echo. Click a card or use Left/Right, the D-pad or left stick and confirm with Enter, E or the south face button. Choosing unlocks the exit. Walk over turquoise crystals to collect five Aura Shards each. Approach the green EXIT sign and press E or the south face button. Leaving removes any uncollected drops. Health and collected shards carry between rooms.

The first three rooms introduce the Entrance Hall, Library and Ballroom in a seeded order. Subsequent draws use relative weights and avoid consecutive repeats whenever possible. Each encounter samples distinct authored spawn positions. To replay an order, set Main’s Fixed Seed in the inspector to the displayed seed before launching. Zero requests a random seed. Press Escape or Start during a run to pause and review your Echoes. Press it again or select Resume to continue. Chest choices pause the game independently.

Defeat returns you to camp with a summary of depth, rooms cleared, enemies defeated, shards spent and shards banked. Your leftover run shards are banked once. Every new run starts at full health with zero run shards.

### Camp purchases and saves

Hearthstone costs 10 banked shards per level and adds 5 starting and maximum HP. Wind Charm costs 15 per level and adds 20% of the original selection weight to each Mobility Echo. Both cap at five levels. The chance of seeing a Mobility card also depends on the other eligible cards.

The game writes a versioned profile to `user://camp.json` after defeat and successful purchases. It retains banked shards, purchase levels and unlock IDs. Closing during a run discards the unfinished attempt. A damaged profile is backed up before starting fresh. Unsupported versions stay untouched. Watch the camp message for save errors.

On macOS the usual profile directory is `~/Library/Application Support/Godot/app_userdata/Pale Echoes/`. Tests use separate profiles.

For the original single-enemy practice and retry loop, open Scenes/Main/Training.tscn and press F6.

| Action | Keyboard or mouse | Controller |
| --- | --- | --- |
| Move | WASD | Left stick |
| Attack | Left click | West face button |
| Dash | Space | East face button |
| Open / confirm / exit / start again | E | South face button |
| Pause | Escape | Start/Menu |

Movement displays move_*_kbm or move_*_pad. The left stick uses a 0.22 deadzone. A centred stick and the right stick should leave the last action unchanged. Use F8 in the editor to stop.

## Rerolling Echoes

Collect crystals before opening the chest. Click Reroll or move down from the cards and confirm with Enter, E or the south face button. The first reroll costs 5 run shards. Each additional reroll at that chest costs 2 more. Each new chest starts at 5. Tune Base Cost and Cost Step on UpgradeChest.tscn.

The panel shows your remaining run balance. When two new Echoes are available, both cards change. With one alternative, one card changes. The button disables if you cannot afford the price or no different pair exists. Rerolling leaves camp shards alone. Only unspent run shards reach the camp on defeat.

## Echoes

All six starter cards are Common. Rarity and category weights modify individual draw weights. Percentage bonuses add against starting stats. The HUD reports the last selection and its current rank. Echoes reset at the start of the next run.

| Echo | Benefit per selection | Cap |
| --- | --- | --- |
| Sharpened Resolve | +3 damage (25% of starting damage) | 5 |
| Restless Hands | +20% attack rate | 4 |
| Fortified Soul | +20 max HP and heal 20 | 5 |
| Second Wind | Heal up to 35 when injured | 99 uses |
| Weightless Steps | +15% speed | 3 |
| Fleeting Shadow | −25% of base dash cooldown | 2 |

The other nine Echoes are Rare or Epic. Each can be taken once except Spectral Edge, which stacks four times.

| Echo | Tier | Effect |
| --- | --- | --- |
| Spectral Edge | Rare | +15% chance to double strike damage |
| Executioner’s Whisper | Rare | +50% strike damage against enemies below 30% HP |
| Veil of Protection | Rare | Reduce incoming damage by 15% |
| Soul Siphon | Epic | Heal 3 HP per kill |
| Phantom Stride | Epic | Store two dash charges, recharged one at a time |
| Echo Strike | Epic | Repeat the original strike after 0.3 seconds at half power |
| Haunting Presence | Rare | Deal 8 damage within 3.6 units every 3 seconds |
| Soul Rupture | Epic | Defeated enemies burst for 16 damage within 2.8 units |
| Soul Magnet | Rare | +25% pickup sphere radius and shard yield. Fractional shards accumulate during the run |

Edit Resources/Upgrades/Definitions and the UpgradeManager pool to tune offers. A lone eligible Echo appears by itself. With no eligible Echoes the chest releases the exit immediately.

## Room and encounter tuning

RunDirector registers RoomDefinition resources from Resources/Rooms/Definitions. Depth bounds are inclusive and -1 removes the upper limit. Required tags must all match and excluded tags must all be absent. If nothing qualifies, the director logs a warning and loads a separate emergency Entrance Hall.

Resources/Difficulty/Mansion.tres controls progression. At depths 4, 7 and 10 add one Chaser per step up to four and increase health and damage by 10% of their original values per step, rounded to integers. Difficulty stays capped after depth 10. The seed reproduces the room and spawn sequence within this build.

## Developer overrides

Select the root of Scenes/Main/Main.tscn in Godot. Under Developer Overrides, set Fixed Seed, First Room, Start Depth or Grant Shards and run the project. The room override applies only to the first room. Any non-default override in a debug build starts an isolated test session with a temporary bank. The normal save remains untouched. Restore defaults (0, random, 1, 0) to return to the saved profile. Release builds ignore these overrides.

## Command line

From the project root, use the Godot 4.8 executable as godot. Check the version first because multiple installations may exist.

```sh
godot --version
godot --path .
godot --headless --path . --quit-after 5
godot --headless --path . --script Tests/TestInputMap.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestInputAndAim.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestCombat.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestDashCollision.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestRun.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestCamp.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestSlice.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestFullLoop.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestRoomGenerator.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestUpgradeSelection.gd
godot --headless --fixed-fps 60 --path . --script Tests/TestReroll.gd
```

The tests send synthetic events through the main viewport. Check actual controller hardware separately. See [the development pack](haunted_mansion_dev_pack/README.md) and [project instructions](AGENTS.md) for scope and milestones.
