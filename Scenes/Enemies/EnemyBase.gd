extends CharacterBody3D

signal defeated(at: Vector3, shards: int)
@export var shards := 5
@export var target: CharacterBody3D

func _ready() -> void:
	add_to_group(&"enemies")
	$Health.died.connect(_defeat)
	$Health.changed.connect(_show_health)

func _show_health(current: int, maximum: int) -> void:
	$VisualRoot/HP.text = "%d / %d" % [current, maximum]

func take_damage(amount: int) -> void:
	if $Health.current <= 0:
		return
	$Health.damage(amount)
	$VisualRoot/Body.scale = Vector3(1.25,0.72,1.25)
	create_tween().tween_property($VisualRoot/Body, "scale", Vector3.ONE, 0.14)

func _defeat() -> void:
	set_physics_process(false)
	defeated.emit(global_position, shards)
	if is_instance_valid(target) and target.has_node("EchoPowers"):
		target.get_node("EchoPowers").on_kill(global_position)
	queue_free()
