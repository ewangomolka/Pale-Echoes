class_name RoomDefinition
extends Resource

## Data-only definition for a handcrafted modular room template.

@export var room_id: StringName
@export var display_name: String = "Unnamed Room"
@export var scene: PackedScene
@export_range(0, 999, 1) var minimum_depth: int = 0
## Use -1 to mean there is no maximum depth.
@export_range(-1, 999, 1) var maximum_depth: int = -1
@export_range(0.01, 100.0, 0.01) var base_weight: float = 1.0
@export var tags: Array[StringName] = []
@export_range(0, 10, 1) var difficulty_tier: int = 0
@export var allow_repeat: bool = false
