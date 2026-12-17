extends Node

signal shards_changed(amount: int)
signal message_changed(text: String)
const Pickup := preload("res://Scenes/Pickups/AuraShardPickup.tscn")
var run_shards := 0
var finished := false

func setup(player: CharacterBody3D, enemy: CharacterBody3D) -> void:
	enemy.target = player
	enemy.defeated.connect(_drop)
	player.get_node("Health").died.connect(_finish.bind("Defeated"))
	shards_changed.emit(run_shards)

func _drop(at: Vector3, amount: int) -> void:
	if finished:
		return
	var pickup := Pickup.instantiate()
	pickup.amount = amount
	pickup.position = at
	pickup.collected.connect(_collect, CONNECT_ONE_SHOT)
	add_child(pickup)
	message_changed.emit("Collect the turquoise shard")

func _collect(amount: int) -> void:
	if finished:
		return
	run_shards += amount
	shards_changed.emit(run_shards)
	_finish("+%d Aura Shards" % amount)

func _finish(result: String) -> void:
	finished = true
	message_changed.emit(result + "    ·    E / South button to retry")

func _unhandled_input(event: InputEvent) -> void:
	if finished and event.is_action_pressed("interact"):
		get_tree().reload_current_scene.call_deferred()
