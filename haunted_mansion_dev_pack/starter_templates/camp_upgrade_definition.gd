class_name CampUpgradeDefinition
extends Resource

## Data-only definition for a persistent campsite purchase.

enum PurchaseType {
	PERMANENT_STAT,
	UNLOCK_UPGRADE,
	CATEGORY_WEIGHT_BONUS,
	UPGRADE_FAMILY_WEIGHT_BONUS,
}

@export var purchase_id: StringName
@export var display_name: String = "Unnamed Camp Upgrade"
@export_multiline var description: String = ""
@export_range(0, 999999, 1) var cost: int = 10
@export_range(1, 99, 1) var maximum_level: int = 1
@export var purchase_type: PurchaseType = PurchaseType.PERMANENT_STAT
@export var target_id: StringName
@export var amount_per_level: float = 1.0
