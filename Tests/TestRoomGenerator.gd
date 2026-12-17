extends SceneTree

const Generator := preload("res://Scripts/Generation/RoomGenerator.gd")
var failures := 0
var pool: Array
var profile: Resource

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func route(seed_value: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var generator := Generator.new()
	var ids := []
	for depth in range(1, 35):
		var room := generator.choose(pool, depth, rng)
		check(ids.is_empty() or room.room_id != ids.back(), "Repeat")
		ids.append(room.room_id)
	return ids

func run() -> void:
	var main = load("res://Scenes/Main/Main.tscn").instantiate()
	var director = main.get_node("RunDirector")
	pool = director.pool.duplicate()
	profile = director.profile
	check(route(42) == route(42) and route(42) != route(43), "Room seeds")
	var rng := RandomNumberGenerator.new()
	rng.seed = 51
	var gen := Generator.new()
	var limited: RoomDefinition = pool[0].duplicate()
	limited.minimum_depth = 3
	limited.maximum_depth = 5
	for depth in range(1,8):
		check((gen.choose([limited],depth,rng) != null) == (depth >= 3 and depth <= 5), "Depth filter")
	check(gen.choose(pool,1,rng,[&"library"]).room_id == &"library", "Required tag")
	check(gen.choose(pool,1,rng,[&"combat"],[&"entrance",&"library"]).room_id == &"ballroom", "Excluded tags")
	check(gen.choose([],1,rng) == null, "Empty pool")
	limited.base_weight = 0
	check(gen.choose([limited],4,rng) == null, "Zero weight")
	limited.base_weight = 9
	var hits := 0
	for i in 1000:
		if Generator.new().choose([limited,pool[1]],4,rng) == limited:
			hits += 1
	check(hits > 850 and hits < 950, "9:1 weighting")
	main.fixed_seed = 42
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	var history := []
	for replay in 2:
		for depth in range(1,16):
			var room = director.room
			var step := mini(3, floori((depth-1)/3.0))
			var enemies: Array = room.encounter.get_children()
			check(enemies.size() == mini(room.base_count + step, 4), "Count at depth %d" % depth)
			var positions := []
			for enemy in enemies:
				var health = enemy.get_node("Health")
				check(health.current == roundi(36*(1+step*0.1)) and health.current == health.maximum, "Health")
				check(enemy.damage == roundi(15*(1+step*0.1)), "Damage")
				check(not positions.has(enemy.position) and enemy.position.distance_to(room.spawn.position) > 4, "Spawn spacing")
				positions.append(enemy.position)
			var entry := [room.room_id, positions]
			if replay == 0:
				history.append(entry)
			else:
				check(history[depth-1] == entry, "Encounter replay")
			director._enter_room()
		main.get_node("RunState").finish_run()
		await process_frame
		await process_frame
		main._begin()
	director.pool.clear()
	director._enter_room()
	check(director.room.room_id == &"entrance" and director.room.encounter.remaining > 0, "Playable fallback")
	await process_frame
	if failures == 0:
		print("PASS: seeds, eligibility, weights, repeats, 15-depth encounter replay, caps and emergency room")
	quit(1 if failures else 0)
