extends SceneTree

var failures := 0
var main
var game
var camp
var state

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func boot(path: String) -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	game = main.get_node("GameState")
	camp = main.get_node("Camp")
	state = main.get_node("RunState")
	game.save.path = path
	root.add_child(main)
	current_scene = main
	await process_frame
	await process_frame
	check(camp.visible and not state.active and root.get_camera_3d() == camp.get_node("VisualRoot/View"), "Launch at camp")

func pad(button: JoyButton) -> void:
	for down in [true,false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame
		await process_frame

func restart(path: String) -> void:
	main.queue_free()
	await process_frame
	await process_frame
	await boot(path)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var path := "user://camp-test-%d.json" % OS.get_process_id()
	if args.size() == 2 and args[1].is_valid_int():
		path = "user://camp-test-%s.json" % args[1]
	await boot(path)
	if args.is_empty() or args[0] == "write":
		check(game.banked_shards == 0 and camp.buttons[1].disabled, "Missing profile")
		check(not game.purchase(game.purchases[0]), "No overdraft")
		await pad(JOY_BUTTON_A)
		check(state.active and not camp.visible and root.get_camera_3d() == main.get_node("Camera"), "Controller starts run")
		game.unlocked.append(&"example")
		state.add_run_shards(32)
		check(not game.purchase(game.purchases[0]), "Camp only")
		main.player.take_damage(1000)
		state.finish_run()
		await process_frame
		await process_frame
		check(game.banked_shards == 32 and camp.visible, "Bank only once")
		await pad(JOY_BUTTON_DPAD_DOWN)
		await pad(JOY_BUTTON_A)
		check(game.banked_shards == 22 and game.levels[&"vitality"] == 1, "Pad purchase")
		for pressed in [true,false]:
			var event := InputEventMouseButton.new()
			event.position = root.get_final_transform() * camp.buttons[2].get_global_rect().get_center()
			event.button_index = MOUSE_BUTTON_LEFT
			event.pressed = pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await process_frame
		check(game.banked_shards == 7 and game.levels[&"wind_charm"] == 1, "Mouse purchase")
		camp.start.pressed.emit()
		state.add_run_shards(99)
		if args.is_empty():
			await restart(path)
	if args.is_empty() or args[0] == "read":
		check(game.banked_shards == 7 and game.unlocked.has(&"example"), "Reload bank and unlock")
		camp.start.pressed.emit()
		check(state.run_shards == 0 and main.player.get_node("Health").current == 105, "Interrupted run discarded, permanent HP applied")
		check(is_equal_approx(main.get_node("UpgradeManager").category_bonuses[2],0.2), "Mobility investment")
		var file := FileAccess.open(path,FileAccess.WRITE)
		file.store_string("{broken")
		file.close()
		await restart(path)
		check(game.banked_shards == 0 and not game.save.notice.is_empty() and not game.save.blocked, "Bad save recovery")
		game.banked_shards = 100
		for i in 5:
			check(game.purchase(game.purchases[0]), "Purchase")
		check(not game.purchase(game.purchases[0]) and game.banked_shards == 50, "Level cap")
		var folder := DirAccess.open("user://")
		for name in folder.get_files():
			if name == path.get_file() or name.begins_with(path.get_file()+".invalid-"):
				folder.remove(name)
	if failures == 0:
		print("PASS: camp profile ", args)
	quit(1 if failures else 0)
