extends SceneTree

var failed := false
var main
var player
var manager
var director
var combat
var powers

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failed = true

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func toggle(pad: bool) -> void:
	for down in [true,false]:
		var event
		if pad:
			event = InputEventJoypadButton.new()
			event.button_index = JOY_BUTTON_START
		else:
			event = InputEventKey.new()
			event.physical_keycode = KEY_ESCAPE
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func grant(id: StringName) -> void:
	for item in manager.pool:
		if item.id == id:
			manager.offers.clear()
			manager.offers.append(item)
			check(manager.choose(0), "Apply " + id)
			return
	check(false,"Missing " + id)

func run() -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	main.first_room = "library"
	main.start_depth = 4
	main.grant_shards = 17
	main.fixed_seed = 48
	root.add_child(main)
	current_scene = main
	main.get_node("Camp").start.pressed.emit()
	await frames(3)
	player = main.player
	manager = main.get_node("UpgradeManager")
	director = main.get_node("RunDirector")
	combat = player.get_node("Combat")
	powers = player.get_node("EchoPowers")
	var state = director.state
	check(main.get_node("GameState").save.path == "" and state.run_shards == 17, "Sandbox")
	check(state.mansion_depth == 4 and state.run_seed == 48 and director.room.room_id == &"library", "Forced start")
	check(manager.pool.size() == 15, "15 Echoes")
	var enemies: Array = director.room.encounter.get_children()
	await toggle(false)
	var pos: Vector3 = enemies[0].position
	await frames(8)
	check(paused and enemies[0].position == pos and main.get_node("PausePanel").visible, "Escape pause")
	await toggle(true)
	check(not paused, "Controller resume")
	await toggle(true)
	check(paused, "Controller pause")
	await toggle(false)
	check(not paused, "Escape resume")
	for e in enemies:
		e.set_physics_process(false)
	player.position = Vector3.ZERO
	enemies[0].global_position = Vector3.RIGHT * 2
	enemies[1].global_position = Vector3.LEFT * 6
	enemies[2].global_position = Vector3.LEFT * 8
	await frames(2)
	grant(&"echo_strike")
	combat.strike(Vector3.RIGHT)
	await frames(22)
	check(enemies[0].get_node("Health").current == 22, "12 damage plus six delayed")
	grant(&"veil_of_protection")
	player.take_damage(20)
	check(player.get_node("Health").current == 83, "Veil")
	grant(&"haunting_presence")
	powers.pulse_left = 0.01
	await frames(3)
	check(enemies[0].get_node("Health").current == 14, "Pulse")
	enemies[0].take_damage(4)
	grant(&"executioners_whisper")
	check(powers.outgoing(enemies[0],12) == 18, "Execution")
	grant(&"spectral_edge")
	check(is_equal_approx(powers.values[&"critical"],0.15), "Critical chance")
	grant(&"soul_siphon")
	grant(&"soul_rupture")
	grant(&"soul_magnet")
	enemies[1].take_damage(100)
	await frames(2)
	check(enemies[2].get_node("Health").current == 24 and player.get_node("Health").current == 86, "Rupture and siphon")
	check(powers.shard_yield(20) == 25, "Bonus yield")
	grant(&"phantom_stride")
	for i in 2:
		combat.wants_dash = true
		await frames(11)
	check(combat.pending_charges == 2, "Two dashes")
	await frames(110)
	check(combat.pending_charges == 0, "Both recover")
	director.state.finish_run()
	await frames(3)
	check(main.get_node("Camp").stack.get_node("Summary").text.contains("17 banked"), "Summary")
	if not failed:
		print("PASS: developer overrides, isolated profile, pause, nine new powers, summary")
	quit(1 if failed else 0)
