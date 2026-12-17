extends SceneTree

var failures := 0

func _initialize() -> void:
	run.call_deferred()

func verify(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await physics_frame
	await physics_frame

func key(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.pressed = down
	await send(e)

func stick(value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = JOY_AXIS_LEFT_X
	e.axis_value = value
	await send(e)

func mouse(point: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = root.get_final_transform() * point
	e.relative = Vector2(20, 0)
	await send(e)

func run() -> void:
	var main: Node = load("res://Scenes/Main/Training.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	var player: CharacterBody3D = main.get_node("Player")
	var camera: Camera3D = main.get_node("Camera")
	var controls := player.get_node("PlayerInput")
	var initial := camera.global_transform
	var arena: Node3D = main.get_node("Arena")
	var view := camera.get_viewport().get_visible_rect()
	verify(camera.global_basis.z.is_equal_approx(Vector3.ONE.normalized()), "Isometric view")
	for x in [-12.5, 12.5]:
		for z in [-7.75, 7.75]:
			for y in [-0.4, 1.4]:
				verify(view.has_point(camera.unproject_position(arena.to_global(Vector3(x,y,z)))), "Room framing")
	verify(arena.global_basis.x.dot(camera.global_basis.x) > 0.9, "Long edge runs across screen")
	var edge := camera.unproject_position(arena.to_global(Vector3.RIGHT)) - camera.unproject_position(arena.global_position)
	verify(edge.x > 0 and edge.y < 0, "Long edge rises toward screen right")
	var codes := [KEY_W, KEY_S, KEY_A, KEY_D]
	var directions := [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]
	for i in 4:
		var direction: Vector3 = directions[i]
		var limit := 7.0 if i < 2 else 12.0
		player.position = Vector3.ZERO
		var start := camera.unproject_position(player.position)
		await key(codes[i], true)
		var screen := camera.unproject_position(player.position) - start
		verify(screen.normalized().dot(Vector2(direction.x,direction.z)) > 0.999, "Screen direction %s" % i)
		await key(codes[i], false)
		direction = arena.global_basis * direction
		player.position = direction * (limit - 0.45)
		await key(codes[i], true)
		for frame in 4:
			await physics_frame
		verify(absf(player.position.dot(direction) - limit + 0.4) < 0.01, "Wall %s" % i)
		await key(codes[i], false)
	player.position = Vector3.ZERO
	await mouse(camera.unproject_position(Vector3(5,0,0)))
	await key(KEY_W,true)
	await key(KEY_D,true)
	verify(is_equal_approx(player.velocity.length(), player.speed), "Diagonal speed")
	verify(controls.aim.dot(player.position.direction_to(Vector3(5,0,0))) > 0.99, "Mouse projection")
	await key(KEY_W,false)
	await key(KEY_D,false)
	await stick(-1)
	verify(player.velocity.x < 0 and controls.aim.dot(-camera.global_basis.x) > 0.99, "Stick movement and facing")
	await stick(0)
	verify(player.velocity.is_zero_approx() and controls.aim.dot(-camera.global_basis.x) > 0.99, "Neutral retention")
	await mouse(camera.unproject_position(player.position + Vector3.BACK * 4))
	await stick(0.1)
	verify(controls.source == 0 and controls.aim.z > 0.99 and player.velocity.is_zero_approx(), "Mouse switch and drift")
	verify(camera.global_transform == initial and is_zero_approx(player.position.y), "Fixed view and floor")
	if failures == 0:
		print("PASS: movement, walls, speed, floor, camera, mouse, stick, retention and drift")
	quit(1 if failures else 0)
