class_name UpgradeDefinition
extends Resource

## Data-only definition for a run upgrade. Create .tres assets from this class.
## Numeric/stat upgrades should normally reuse an EffectType rather than use a
## bespoke script per upgrade.

enum Category {
	OFFENSE,
	DEFENSE,
	MOBILITY,
	ABILITY,
	UTILITY,
	SYNERGY,
}

enum Rarity {
	COMMON,
	RARE,
	EPIC,
	LEGENDARY,
}

enum EffectType {
	ADD_MAX_HEALTH,
	HEAL_FLAT,
	ADD_ATTACK_DAMAGE,
	MULTIPLY_MOVE_SPEED,
	MULTIPLY_ATTACK_SPEED,
	ADD_CRITICAL_CHANCE,
	MULTIPLY_DASH_COOLDOWN,
}

@export var id: StringName
@export var display_name: String = "Unnamed Upgrade"
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var category: Category = Category.OFFENSE
@export var rarity: Rarity = Rarity.COMMON
@export_range(0.01, 100.0, 0.01) var base_weight: float = 1.0
@export_range(0, 999, 1) var minimum_depth: int = 0
## Use -1 if this upgrade has no maximum depth, if that convention is adopted.
@export_range(-1, 999, 1) var maximum_depth: int = -1
@export_range(1, 99, 1) var maximum_stacks: int = 1
@export var effect_type: EffectType = EffectType.ADD_ATTACK_DAMAGE
@export var effect_value: float = 1.0
@export var requires_unlock: bool = false
@export var unlock_id: StringName
