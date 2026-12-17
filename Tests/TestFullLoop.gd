extends SceneTree

var failed := false
var main
var camp
var state
var game

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true

func settle() -> void:
	for i in 4:
		await physics_frame

func pad(button: JoyButton) -> void:
	for down in [true, false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await settle()

func boot(path: String) -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	game = main.get_node("GameState")
	game.save.path = path
	camp = main.get_node("Camp")
	state = main.get_node("RunState")
	root.add_child(main)
	current_scene = main
	await settle()
	check(camp.visible, "Boot at camp")
	await pad(JOY_BUTTON_A)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var path := "user://loop-check-%d.json" % OS.get_process_id()
	if args.size() == 2 and args[1].is_valid_int():
		path = "user://loop-check-%s.json" % args[1]
	await boot(path)
	if args.is_empty() or args[0] == "write":
		for i in 3:
			var room = main.get_node("RunDirector").room
			var actor = main.player
			# Isolate progression from combat timing, tested separately.
			for enemy in room.encounter.get_children():
				enemy.take_damage(1000)
			await settle()
			for drop in room.encounter.get_children():
				if is_instance_valid(drop):
					actor.position = drop.global_position
					await settle()
			actor.position = room.chest.global_position
			await pad(JOY_BUTTON_A)
			check(paused, "Open chest")
			if i == 0:
				await pad(JOY_BUTTON_DPAD_DOWN)
				await pad(JOY_BUTTON_A)
				check(state.spent == 5, "Paid reroll")
			await pad(JOY_BUTTON_A)
			check(not paused and room.chest.phase == room.chest.Phase.TAKEN, "Take reward")
			actor.position = room.exit.global_position
			await pad(JOY_BUTTON_A)
			check(state.mansion_depth == i + 2, "Progress")
		check(state.kills == 5 and state.clears == 3 and state.run_shards >= 20, "Three-room totals")
		var remaining: int = state.run_shards
		main.player.take_damage(9999)
		await settle()
		check(game.banked_shards == remaining and camp.visible, "Return to camp")
		await pad(JOY_BUTTON_DPAD_DOWN)
		await pad(JOY_BUTTON_A)
		check(game.banked_shards == remaining - 10 and game.levels[&"vitality"] == 1, "Purchase")
		if args.is_empty():
			main.queue_free()
			await settle()
			await boot(path)
	if args.is_empty() or args[0] == "read":
		check(game.banked_shards >= 10 and state.run_shards == 0 and state.upgrades.is_empty(), "Fresh balances")
		check(main.player.get_node("Health").current == 105, "Persistent purchase")
		DirAccess.remove_absolute(path)
	if not failed:
		print("PASS: full loop ", args)
	quit(1 if failed else 0)
