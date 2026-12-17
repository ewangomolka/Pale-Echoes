extends "res://Scenes/Rooms/TestArena.gd"

var chest := preload("res://Scenes/Chests/UpgradeChest.tscn").instantiate()
@export_range(1, 4) var base_count := 1
@export var room_id: StringName
@export var display_name: String
@onready var encounter := $EncounterController
@onready var spawn := $PlayerSpawn
@onready var anchor := $CameraAnchor
@onready var exit := $ExitPoint

func _ready() -> void:
	super()
	# Keep the pursuit lanes open until obstacle navigation is available.
	match room_id:
		&"entrance":
			block(Vector3(0,0.018,0), Vector3(22,0.01,3), Color("733b52"))
			for z in [-1.4,1.4]:
				block(Vector3(0,0.03,z), Vector3(22,0.01,0.06), Color("cca360"))
		&"library":
			for x in range(-10,11,4):
				block(Vector3(x,1.1,-7.25), Vector3(3.4,2.2,0.5), Color("493044"))
				for y in [0.6,1.25,1.9]:
					for i in 12:
						var color := Color("854747") if i % 3 else Color("508689")
						block(Vector3(x-1.43+i*0.26,y,-6.98),Vector3(0.22,0.5,0.08),color)
			for z in [-3,3]:
				block(Vector3(0,0.018,z), Vector3(21,0.01,2), Color("235559"))
		&"ballroom":
			for x in range(-5,5):
				for z in range(-3,3):
					var tint := Color("756c85") if (x+z)%2 else Color("373146")
					block(Vector3(x*2+1,0.018,z*2+1),Vector3(1.97,0.01,1.97),tint)
	$ChestSpawn.add_child(chest)
	encounter.cleared.connect(chest.unlock)
	chest.consumed.connect(_unlock)

func _unlock() -> void:
	$ExitPoint/Beacon.modulate = Color("65ffce")
	$ExitPoint/Beacon.text = "◆  EXIT"

func near_exit(player: Node3D) -> bool:
	return player.global_position.distance_to(exit.global_position) <= 2.0
