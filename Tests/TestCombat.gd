extends SceneTree

var failures := 0
var main: Node
var player: CharacterBody3D
var enemy: CharacterBody3D
var deaths := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await frames(2)

func click(direction: Vector3) -> void:
	var event := InputEventMouseButton.new()
	event.position = root.get_final_transform() * main.get_node("Camera").unproject_position(player.position + direction * 3)
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	await send(event)
	event.pressed = false
	await send(event)

func setup() -> void:
	main = load("res://Scenes/Main/Training.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	player = main.get_node("Player")
	enemy = main.get_node("Chaser")
	await frames(3)

func run() -> void:
	await setup()
	enemy.set_physics_process(false)
	enemy.position = Vector3.RIGHT * 2
	await frames(2)
	var hp := enemy.get_node("Health")
	await click(Vector3.LEFT)
	check(hp.current == 36, "Miss behind player")
	await frames(22)
	await click(Vector3.RIGHT)
	check(hp.current == 24, "Mouse attack")
	await click(Vector3.RIGHT)
	check(hp.current == 24, "Cooldown")
	await frames(22)
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = -1
	await send(stick)
	stick.axis_value = 0
	await send(stick)
	var left: Vector3 = -main.get_node("Camera").global_basis.x
	enemy.position = player.position + left * 2
	await frames(2)
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_X
	button.pressed = true
	await send(button)
	check(hp.current == 12, "Stationary controller attack")
	button.pressed = false
	await send(button)
	await frames(22)
	enemy.defeated.connect(func(_pos, _count): deaths += 1)
	button.pressed = true
	await send(button)
	button.pressed = false
	await send(button)
	var encounter := main.get_node("Encounter")
	check(deaths == 1 and encounter.get_child_count() == 1 and encounter.run_shards == 0, "Single drop")
	if encounter.get_child_count() == 1:
		player.position = encounter.get_child(0).position
		await frames(6)
		check(encounter.get_child_count() == 0 and encounter.run_shards == 5, "Pickup once")
		check(main.get_node("HUD/Shards").text.ends_with("5"), "HUD balance")
	var origin := player.position
	var dash := InputEventKey.new()
	dash.physical_keycode = KEY_SPACE
	dash.pressed = true
	await send(dash)
	player.take_damage(10)
	check(player.get_node("Health").current == 100, "Dash immunity")
	dash.pressed = false
	await send(dash)
	await frames(10)
	check(player.position.distance_to(origin + left * 3.2) < 0.01, "Dash along retained aim")
	origin = player.position
	dash.pressed = true
	await send(dash)
	dash.pressed = false
	await send(dash)
	check(player.position.is_equal_approx(origin), "Dash cooldown")
	await frames(55)
	var move := InputEventKey.new()
	move.physical_keycode = KEY_D
	move.pressed = true
	await send(move)
	origin = player.position
	dash.pressed = true
	await send(dash)
	check((player.position - origin).dot(-left) > 0.3, "Dash follows movement over opposite aim")
	move.pressed = false
	dash.pressed = false
	await send(move)
	await send(dash)
	main.queue_free()
	await frames(2)
	await setup()
	var distance := enemy.position.length()
	await frames(10)
	check(enemy.position.length() < distance, "Chase")
	enemy.position = Vector3.RIGHT * 1.2
	await frames(3)
	check(enemy.get_node("VisualRoot/Warning").visible, "Warning before damage")
	await frames(40)
	check(player.get_node("Health").current == 85, "Enemy damage")
	player.take_damage(100)
	await frames(10)
	check(main.get_node("Encounter").finished, "Defeat")
	var retry := InputEventKey.new()
	retry.physical_keycode = KEY_E
	retry.pressed = true
	await send(retry)
	await frames(6)
	check(current_scene != main and current_scene.get_node("Player/Health").current == 100, "Retry")
	if failures == 0:
		print("PASS: strikes, cooldowns, controller, drop, pickup, HUD, dash, pursuit, warning, damage, defeat and retry")
	quit(1 if failures else 0)
