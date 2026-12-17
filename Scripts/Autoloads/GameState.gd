extends Node

const SaveManager := preload("res://Scripts/Autoloads/SaveManager.gd")
@export var purchases: Array[CampUpgradeDefinition] = [
	preload("res://Resources/CampUpgrades/Definitions/Vitality.tres"),
	preload("res://Resources/CampUpgrades/Definitions/Mobility.tres")
]
var save := SaveManager.new()
var banked_shards := 0
var levels := {}
var unlocked: Array[StringName] = []
var at_camp := true

func _number(value: Variant, limit: int) -> int:
	if (value is float or value is int) and is_finite(value):
		return int(clampf(value, 0, limit))
	return 0

func load_progress() -> void:
	var data := save.load_profile()
	banked_shards = _number(data.get("banked_shards"), 2147483647)
	var saved: Dictionary = data.get("camp_purchase_levels", {})
	levels.clear()
	for item in purchases:
		levels[item.purchase_id] = _number(saved.get(String(item.purchase_id)), item.maximum_level)
	unlocked.clear()
	if data.get("unlocked_upgrade_ids") is Array:
		for id in data.unlocked_upgrade_ids:
			if id is String and not id.is_empty() and not unlocked.has(StringName(id)):
				unlocked.append(StringName(id))

func bonus_for(target: StringName) -> float:
	var amount := 0.0
	for item in purchases:
		if item.target_id == target:
			amount += levels[item.purchase_id] * item.amount_per_level
	return amount

func _persist() -> bool:
	# Purchase levels are the source of truth for category investments.
	return save.store({
		"schema_version": SaveManager.VERSION,
		"banked_shards": banked_shards,
		"camp_purchase_levels": levels,
		"unlocked_upgrade_ids": unlocked
	})

func return_to_camp(amount: int) -> void:
	if at_camp:
		return
	at_camp = true
	banked_shards += maxi(0, amount)
	_persist()

func can_buy(item: CampUpgradeDefinition) -> bool:
	return at_camp and item in purchases and item.cost >= 0 and banked_shards >= item.cost and levels[item.purchase_id] < item.maximum_level and not save.blocked

func purchase(item: CampUpgradeDefinition) -> bool:
	if not can_buy(item):
		return false
	banked_shards -= item.cost
	levels[item.purchase_id] += 1
	if _persist():
		return true
	levels[item.purchase_id] -= 1
	banked_shards += item.cost
	return false

func prepare_run(health: Node, upgrades: Node) -> void:
	at_camp = false
	health.maximum += roundi(bonus_for(&"max_health"))
	health.current = health.maximum
	upgrades.unlocked.assign(unlocked)
	upgrades.category_bonuses = {UpgradeDefinition.Category.MOBILITY: bonus_for(&"mobility")}
