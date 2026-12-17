extends Node

@export var damage := 12
@export var reach := 2.7
@export var half_angle := 65.0
@export var attack_delay := 0.35
@export var dash_distance := 3.2
@export_range(0.05, 1.0) var dash_duration := 0.16
@export var dash_cooldown := 0.9
@export var invulnerable_time := 0.12
var attack_left := 0.0
var strike_visible := 0.0
var dash_step := false
var dash_left := 0.0
var extra_charges := 0
var pending_charges := 0
var cooldown := 0.0
var immune := 0.0
var direction := Vector3.ZERO
var wants_attack := false
var wants_dash := false
@onready var actor: CharacterBody3D = get_parent()
@onready var sector := $"../Strike"

func _ready() -> void:
	sector.configure(reach, deg_to_rad(half_angle), Color(1,0.77,0.3,0.6))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("attack"):
		wants_attack = true
	if event.is_action_pressed("dash"):
		wants_dash = true

func tick(delta: float, motion: Vector3, facing: Vector3) -> Vector3:
	cooldown = maxf(0, cooldown - delta)
	if pending_charges > 0 and cooldown <= 0:
		pending_charges -= 1
		if pending_charges > 0:
			cooldown = dash_cooldown
	immune = maxf(0, immune - delta)
	attack_left = maxf(0, attack_left - delta)
	strike_visible -= delta
	if strike_visible <= 0:
		sector.hide()
	if wants_dash and pending_charges <= extra_charges and dash_left <= 0:
		direction = facing if motion.is_zero_approx() else motion.normalized()
		dash_left = dash_duration
		if pending_charges == 0:
			cooldown = dash_cooldown
		pending_charges += 1
		immune = invulnerable_time
	elif wants_attack and attack_left <= 0 and dash_left <= 0:
		strike(facing)
	wants_attack = false
	wants_dash = false
	# Include the final partial tick even when its remaining time reaches zero.
	dash_step = dash_left > 0
	if not dash_step:
		return motion
	var step := minf(delta, dash_left)
	dash_left -= step
	return direction * dash_distance / dash_duration * (step / delta)

func strike(facing: Vector3) -> void:
	attack_left = attack_delay
	strike_visible = 0.14
	sector.show_direction(facing)
	$"../EchoPowers".on_strike(facing)
	resolve_hit(actor.global_position, facing, damage)

func resolve_hit(origin: Vector3, facing: Vector3, amount: int) -> void:
	var shape := CylinderShape3D.new()
	shape.radius = reach
	shape.height = 2.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = origin + Vector3.UP
	query.collision_mask = 4
	var hit := {}
	for result in actor.get_world_3d().direct_space_state.intersect_shape(query):
		var target: Node3D = result.collider
		var offset := target.global_position - origin
		if hit.has(target) or offset.length() > reach:
			continue
		if facing.dot(offset.normalized()) >= cos(deg_to_rad(half_angle)):
			hit[target] = true
			target.take_damage($"../EchoPowers".outgoing(target, amount))
