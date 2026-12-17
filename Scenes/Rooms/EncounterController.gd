extends Node3D

signal enemy_defeated
signal cleared
signal collected(amount: int)
const Chaser := preload("res://Scenes/Enemies/Chaser.tscn")
const Pickup := preload("res://Scenes/Pickups/AuraShardPickup.tscn")
var powers: Node
var remaining := 0
var is_cleared := false

func start(player: CharacterBody3D, markers: Array, profile: Resource, depth: int) -> void:
	powers = player.get_node("EchoPowers")
	remaining = markers.size()
	for marker in markers:
		var enemy := Chaser.instantiate()
		profile.configure(enemy, depth)
		enemy.target = player
		enemy.position = to_local(marker.global_position)
		enemy.defeated.connect(_defeated, CONNECT_ONE_SHOT)
		add_child(enemy)

func _defeated(at: Vector3, amount: int) -> void:
	var pickup := Pickup.instantiate()
	pickup.amount = amount
	if powers.values.has(&"magnet"):
		var collider := pickup.get_node("CollisionShape3D")
		collider.shape = collider.shape.duplicate()
		collider.shape.radius *= 1.0 + powers.values[&"magnet"]
	pickup.position = to_local(at)
	pickup.collected.connect(collected.emit, CONNECT_ONE_SHOT)
	add_child(pickup)
	remaining -= 1
	enemy_defeated.emit()
	if remaining == 0:
		is_cleared = true
		cleared.emit()
