extends Area3D

signal collected(amount: int)
var amount := 0
var taken := false

func _ready() -> void:
	body_entered.connect(collect)

func _process(delta: float) -> void:
	$VisualRoot.rotate_y(delta * 2.5)

func collect(body: Node3D) -> void:
	if taken or not body.has_node("Combat") or body.get_node("Health").current <= 0:
		return
	taken = true
	collected.emit(body.get_node("EchoPowers").shard_yield(amount))
	queue_free()
