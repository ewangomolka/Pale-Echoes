extends Node

enum Source { MOUSE, CONTROLLER_STICK }
@export var activity_margin := 0.035
@export var mouse_threshold := 1.5
var deadzone := InputMap.action_get_deadzone("move_left_pad")
var source := Source.MOUSE
var pad_moves := false
var movement := Vector2.ZERO
var stick := Vector2.ZERO
var aim := Vector3.FORWARD
var cursor := Vector2.ZERO
var has_cursor := false
var last_mouse := Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		cursor = event.position
		var clicked := event.is_action_pressed("attack")
		if clicked or (event is InputEventMouseMotion and cursor.distance_to(last_mouse) >= mouse_threshold):
			source = Source.MOUSE
			last_mouse = cursor
			has_cursor = true
	elif event is InputEventKey and event.pressed and not event.echo:
		for direction in ["left", "right", "up", "down"]:
			if event.is_action_pressed("move_" + direction + "_kbm"):
				pad_moves = false
	elif event is InputEventJoypadMotion:
		if event.axis != JOY_AXIS_LEFT_X and event.axis != JOY_AXIS_LEFT_Y:
			return
		var raw := raw_stick()
		if raw.length() > deadzone + activity_margin:
			source = Source.CONTROLLER_STICK
			pad_moves = true
			aim = world_direction(raw, get_viewport().get_camera_3d())

func raw_stick() -> Vector2:
	return Vector2(Input.get_axis("move_left_pad", "move_right_pad"),
		Input.get_axis("move_up_pad", "move_down_pad"))

func world_direction(value: Vector2, camera: Camera3D) -> Vector3:
	# Flatten camera axes separately so pitch cannot distort diagonals.
	var right := camera.global_basis.x.slide(Vector3.UP).normalized()
	var down := camera.global_basis.z.slide(Vector3.UP).normalized()
	return (right * value.x + down * value.y).normalized()

func sample(camera: Camera3D, feet: Vector3) -> Vector3:
	stick = raw_stick()
	var keys := Input.get_vector("move_left_kbm", "move_right_kbm", "move_up_kbm", "move_down_kbm")
	var pad := Input.get_vector("move_left_pad", "move_right_pad", "move_up_pad", "move_down_pad", deadzone)
	if pad.is_zero_approx():
		pad_moves = false
	movement = pad if pad_moves else keys
	if source == Source.CONTROLLER_STICK:
		if not pad.is_zero_approx():
			aim = world_direction(pad, camera)
	elif has_cursor:
		# Reproject each tick so moving past a stationary cursor changes facing.
		var hit = Plane(Vector3.UP, feet.y).intersects_ray(camera.project_ray_origin(cursor), camera.project_ray_normal(cursor))
		if hit != null and feet.distance_squared_to(hit) > 0.0001:
			aim = feet.direction_to(hit)
	return world_direction(movement, camera) * movement.length()

func get_aim_direction() -> Vector3:
	return aim
