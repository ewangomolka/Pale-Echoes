extends SceneTree

var failures := 0
var main
var state
var director

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func settle() -> void:
	for i in 4:
		await physics_frame

func interact() -> void:
	var event := InputEventKey.new()
	event.physical_keycode = KEY_E
	event.pressed = true
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await settle()

func run() -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	main.fixed_seed = 2026
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	current_scene = main
	director = main.get_node("RunDirector")
	state = main.get_node("RunState")
	await settle()
	var actor: CharacterBody3D = main.player
	actor.take_damage(8)
	state.upgrades["test"] = 1
	var sequence := []
	var expected_hp := 92
	for i in 6:
		var room: Node3D = director.room
		sequence.append(room.room_id)
		check(state.mansion_depth == i+1, "Depth")
		check(main.player == actor and actor.get_node("Health").current == expected_hp, "Same player and health")
		check(actor.global_position.is_equal_approx(room.spawn.global_position), "Player spawn")
		check(main.get_node("Camera").global_basis.z.is_equal_approx(Vector3.ONE.normalized()), "Camera anchor")
		check(room.has_node("ChestSpawn") and director.get_child_count() == 1, "Room contract")
		var encounter: Node = room.encounter
		actor.position = room.exit.global_position
		director.try_exit()
		check(director.room == room, "Locked exit")
		var targets := encounter.get_children()
		for target in targets:
			check(not encounter.is_cleared, "No early clear")
			target.take_damage(100)
		await settle()
		check(encounter.is_cleared and encounter.get_child_count() == targets.size(), "Clear and drops")
		var pickup := encounter.get_child(0)
		actor.position = pickup.global_position
		await settle()
		check(state.run_shards == (i+1)*5, "Shard carry")
		actor.position = room.exit.global_position
		director.try_exit()
		check(director.room == room, "Exit requires chest")
		actor.position = room.chest.global_position
		await interact()
		check(paused and main.get_node("EchoPanel").visible, "Open chest")
		await interact()
		check(not paused and room.chest.phase == room.chest.Phase.TAKEN, "Choice consumed")
		expected_hp = actor.get_node("Health").current
		actor.position = room.spawn.global_position
		director.try_exit()
		check(director.room == room, "Exit proximity")
		actor.position = room.exit.global_position
		await interact()
		check(not is_instance_valid(room) and not is_instance_valid(encounter), "Old room cleanup")
	check(sequence.slice(0,3).has(&"library") and sequence.slice(0,3).has(&"entrance") and sequence.slice(0,3).has(&"ballroom"), "Three templates")
	check(sequence[2] != sequence[3], "No immediate repeat")
	actor.take_damage(1000)
	state.finish_run()
	await settle()
	check(main.get_node("GameState").banked_shards == 30 and not state.active and state.run_shards == 0, "Bank once")
	check(main.get_node("Camp").visible and director.get_child_count() == 0, "Camp")
	await interact()
	check(state.active and state.run_shards == 0 and state.upgrades.is_empty() and main.get_node("GameState").banked_shards == 30, "Fresh run")
	for id in sequence:
		check(director.room.room_id == id, "Seed replay")
		director._enter_room()
	await settle()
	if failures == 0:
		print("PASS: six rooms, replay, gates, cleanup, pickups, camp, banking and reset ", sequence)
	quit(1 if failures else 0)
