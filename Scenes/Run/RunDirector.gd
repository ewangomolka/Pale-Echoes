extends Node

signal room_entered(room_name: String)
const Generator := preload("res://Scripts/Generation/RoomGenerator.gd")
const Fallback := preload("res://Scenes/Rooms/Entrance.tscn")
@export var pool: Array[RoomDefinition] = [
	preload("res://Resources/Rooms/Definitions/Entrance.tres"),
	preload("res://Resources/Rooms/Definitions/Library.tres"),
	preload("res://Resources/Rooms/Definitions/Ballroom.tres")
]
@export var required_tags: Array[StringName] = [&"combat"]
@export var excluded_tags: Array[StringName] = []
@export var profile: Resource = preload("res://Resources/Difficulty/Mansion.tres")
var forced_first_room := ""
var generator := Generator.new()
var room
var player: CharacterBody3D
var camera: Camera3D
var state

func start(run_state: Node, actor: CharacterBody3D, view: Camera3D) -> void:
	state = run_state
	player = actor
	camera = view
	generator = Generator.new()
	_enter_room()

func clear_room() -> void:
	if is_instance_valid(room):
		remove_child(room)
		room.queue_free()
		room = null

func try_exit() -> void:
	if state.active and room.encounter.is_cleared and room.chest.phase == room.chest.Phase.TAKEN and room.near_exit(player):
		_enter_room()

func _enter_room() -> void:
	clear_room()
	var depth: int = state.mansion_depth + 1
	var candidates := pool
	if not forced_first_room.is_empty():
		candidates = pool.filter(func(item): return item.room_id == StringName(forced_first_room))
		forced_first_room = ""
	var definition := generator.choose(candidates, depth, state.rng, required_tags, excluded_tags)
	if definition:
		room = definition.scene.instantiate()
	else:
		push_warning("No eligible rooms at depth %d. Using emergency Entrance Hall." % depth)
		room = Fallback.instantiate()
		generator.previous = room.room_id
	add_child(room)
	state.mansion_depth += 1
	camera.global_transform = room.anchor.global_transform
	player.global_position = room.spawn.global_position
	player.get_node("EchoPowers").reset_room()
	player.velocity = Vector3.ZERO
	player.get_node("Combat").dash_left = 0.0
	player.get_node("Strike").hide()
	player.reset_physics_interpolation()
	room.encounter.enemy_defeated.connect(func(): state.kills += 1)
	room.encounter.cleared.connect(func(): state.clears += 1)
	room.encounter.collected.connect(state.add_run_shards)
	var markers: Array = profile.spawns(room.get_node("EnemySpawns"), room.base_count, depth, state.rng)
	room.encounter.start(player, markers, profile, depth)
	room_entered.emit(room.display_name)
