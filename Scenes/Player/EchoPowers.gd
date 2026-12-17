extends Node

const Zone := preload("res://Scripts/Combat/StrikeZone.gd")
@export var pulse_interval := 3.0
@export var pulse_radius := 3.6
@export var rupture_radius := 2.8
@export var repeat_delay := 0.3
var values := {}
var rng := RandomNumberGenerator.new()
var pulse_left := 0.0
var shard_fraction := 0.0
var repeats: Array[Dictionary] = []
var effects: Array[Node3D] = []
@onready var actor: CharacterBody3D = get_parent()
@onready var combat := $"../Combat"

func grant(power: StringName, value: float) -> void:
	values[power] = value
	if power == &"phantom_stride":
		combat.extra_charges = 1
	if power == &"haunting_presence":
		pulse_left = pulse_interval

func reset_room() -> void:
	repeats.clear()
	for effect in effects:
		if is_instance_valid(effect):
			effect.queue_free()
	effects.clear()
	pulse_left = pulse_interval

func incoming(amount: int) -> int:
	return maxi(1, roundi(amount * (1.0 - values.get(&"veil", 0.0)))) if amount > 0 else 0

func outgoing(target: Node, amount: int) -> int:
	var hp := target.get_node("Health")
	var result := float(amount)
	if hp.current < hp.maximum * 0.3:
		result *= 1.0 + values.get(&"execution", 0.0)
	if values.has(&"critical") and rng.randf() < values[&"critical"]:
		result *= 2.0
	return roundi(result)

func on_strike(facing: Vector3) -> void:
	if values.has(&"repeat"):
		repeats.append({"time": repeat_delay, "facing": facing, "at": actor.global_position})

func on_kill(at: Vector3) -> void:
	if values.has(&"siphon"):
		$"../Health".heal(int(values[&"siphon"]))
	if values.has(&"rupture"):
		_burst(at, rupture_radius, int(values[&"rupture"]))

func shard_yield(amount: int) -> int:
	shard_fraction += amount * values.get(&"magnet", 0.0)
	var extra := floori(shard_fraction)
	shard_fraction -= extra
	return amount + extra

func _physics_process(delta: float) -> void:
	if $"../Health".current <= 0:
		return
	if values.has(&"haunting_presence"):
		pulse_left -= delta
		if pulse_left <= 0:
			pulse_left = pulse_interval
			_burst(actor.global_position, pulse_radius, int(values[&"haunting_presence"]))
	for entry in repeats:
		entry.time -= delta
	while not repeats.is_empty() and repeats[0].time <= 0:
		var echo: Dictionary = repeats.pop_front()
		_flash(echo.at, combat.reach, deg_to_rad(combat.half_angle), echo.facing)
		combat.resolve_hit(echo.at, echo.facing, roundi(combat.damage * values[&"repeat"]))

func _burst(at: Vector3, radius: float, amount: int) -> void:
	_flash(at, radius, PI, Vector3.FORWARD)
	for enemy in get_tree().get_nodes_in_group(&"enemies"):
		if enemy.is_inside_tree() and enemy.global_position.distance_to(at) <= radius:
			enemy.take_damage(amount)

func _flash(at: Vector3, radius: float, angle: float, facing: Vector3) -> void:
	var zone := Zone.new()
	actor.add_child(zone)
	zone.top_level = true
	zone.global_position = at + Vector3.UP * 0.09
	zone.configure(radius, angle, Color(0.42,0.87,1,0.45))
	zone.show_direction(facing)
	effects.append(zone)
	var fade := zone.create_tween()
	fade.tween_property(zone,"transparency",1.0,0.28)
	fade.tween_callback(zone.queue_free)
