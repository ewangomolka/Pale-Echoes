extends CharacterBody3D

@export var speed := 6.0
@export var dash_through_enemies := true
var ignored: Array[PhysicsBody3D] = []
var dash_path := PackedVector3Array()
@onready var controls := $PlayerInput

func _physics_process(delta: float) -> void:
	if not dash_path.is_empty() and ($Combat.dash_left <= 0 or $Health.current <= 0):
		_restore_collisions()
	if $Health.current <= 0:
		$Strike.hide()
		velocity = Vector3.ZERO
		return
	var motion: Vector3 = controls.sample(get_viewport().get_camera_3d(), global_position) * speed
	velocity = $Combat.tick(delta, motion, controls.get_aim_direction())
	if dash_through_enemies and $Combat.dash_step and dash_path.is_empty():
		dash_path.append(global_position)
		for enemy in get_tree().get_nodes_in_group(&"enemies"):
			add_collision_exception_with(enemy)
			enemy.add_collision_exception_with(self)
			ignored.append(enemy)
	move_and_slide()
	if not dash_path.is_empty():
		dash_path.append(global_position)
		if $Combat.dash_left <= 0:
			_land_dash()
			_restore_collisions()
	var facing: Vector3 = controls.get_aim_direction()
	$VisualRoot.rotation.y = atan2(-facing.x, -facing.z)

func take_damage(amount: int) -> void:
	if $Combat.immune > 0 or $Health.current <= 0:
		return
	$Health.damage($EchoPowers.incoming(amount))
	$VisualRoot/Flash.show()
	await get_tree().create_timer(0.12).timeout
	$VisualRoot/Flash.hide()

func _land_dash() -> void:
	# Walk the actual path backwards, including wall slides, if the endpoint is occupied.
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = $CollisionShape3D.shape
	query.collision_mask = 4
	var space := get_world_3d().direct_space_state
	for i in range(dash_path.size() - 1, -1, -1):
		query.transform = $CollisionShape3D.global_transform.translated(dash_path[i] - global_position)
		if space.intersect_shape(query, 1).is_empty():
			global_position = dash_path[i]
			return

func _restore_collisions() -> void:
	for enemy in ignored:
		if is_instance_valid(enemy):
			remove_collision_exception_with(enemy)
			enemy.remove_collision_exception_with(self)
	ignored.clear()
	dash_path.clear()
