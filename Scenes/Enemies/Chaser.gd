extends "res://Scenes/Enemies/EnemyBase.gd"

@export var speed := 2.5
@export var reach := 1.85
@export var windup := 0.65
@export var recovery := 0.85
@export var damage := 15
enum Phase { PURSUE, WARN, RECOVER }
var phase := Phase.PURSUE
var remaining := 0.0

func _ready() -> void:
	super()
	$VisualRoot/Warning.configure(reach, PI, Color(1,0.11,0.09,0.56))
	_show_health($Health.current, $Health.maximum)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target) or target.get_node("Health").current <= 0:
		$VisualRoot/Warning.hide()
		return
	var offset := target.global_position - global_position
	remaining -= delta
	match phase:
		Phase.PURSUE:
			if offset.length() > reach * 0.78:
				velocity = offset.normalized() * speed
				move_and_slide()
			else:
				velocity = Vector3.ZERO
				phase = Phase.WARN
				remaining = windup
				$VisualRoot/Warning.show()
		Phase.WARN:
			if remaining <= 0:
				$VisualRoot/Warning.hide()
				phase = Phase.RECOVER
				remaining = recovery
				if offset.length() <= reach:
					target.take_damage(damage)
		Phase.RECOVER:
			if remaining <= 0:
				phase = Phase.PURSUE
