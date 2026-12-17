extends Node

const Effect = UpgradeDefinition.EffectType
@export var pool: Array[UpgradeDefinition] = [
	preload("res://Resources/Upgrades/Definitions/sharpened_resolve.tres"),
	preload("res://Resources/Upgrades/Definitions/restless_hands.tres"),
	preload("res://Resources/Upgrades/Definitions/fortified_soul.tres"),
	preload("res://Resources/Upgrades/Definitions/second_wind.tres"),
	preload("res://Resources/Upgrades/Definitions/weightless_steps.tres"),
	preload("res://Resources/Upgrades/Definitions/fleeting_shadow.tres"),
	preload("res://Resources/Upgrades/Definitions/spectral_edge.tres"),
	preload("res://Resources/Upgrades/Definitions/executioners_whisper.tres"),
	preload("res://Resources/Upgrades/Definitions/veil_of_protection.tres"),
	preload("res://Resources/Upgrades/Definitions/soul_siphon.tres"),
	preload("res://Resources/Upgrades/Definitions/phantom_stride.tres"),
	preload("res://Resources/Upgrades/Definitions/echo_strike.tres"),
	preload("res://Resources/Upgrades/Definitions/haunting_presence.tres"),
	preload("res://Resources/Upgrades/Definitions/soul_rupture.tres"),
	preload("res://Resources/Upgrades/Definitions/soul_magnet.tres")
]
@export var rarity_weights := PackedFloat32Array([55,30,12,3])
var category_bonuses := {}
var unlocked: Array[StringName] = []
var rng := RandomNumberGenerator.new()
var state
var actor
var base_speed: float
var base_delay: float
var base_cooldown: float
var offers: Array[UpgradeDefinition] = []

func begin(run: Node, player: CharacterBody3D) -> void:
	state = run
	actor = player
	offers.clear()
	# Keep draws independent of procedural room selection.
	rng.seed = run.run_seed ^ 0x4543484F
	actor.get_node("EchoPowers").rng.seed = run.run_seed ^ 0xFACE
	base_speed = actor.speed
	base_delay = actor.get_node("Combat").attack_delay
	base_cooldown = actor.get_node("Combat").dash_cooldown

func eligible(item: UpgradeDefinition) -> bool:
	if not item or item.id.is_empty() or not state.active:
		return false
	if state.mansion_depth < item.minimum_depth or (item.maximum_depth >= 0 and state.mansion_depth > item.maximum_depth):
		return false
	if item.requires_unlock and item.unlock_id not in unlocked:
		return false
	if "prerequisites" in item:
		for required in item.prerequisites:
			if state.upgrades.get(required, 0) < 1:
				return false
	if state.upgrades.get(item.id, 0) >= item.maximum_stacks:
		return false
	var hp := actor.get_node("Health") as Node
	if item.effect_type == Effect.HEAL_FLAT and hp.current >= hp.maximum:
		return false
	return item.effect_type != Effect.ADD_CRITICAL_CHANCE

func _candidates() -> Dictionary:
	var weights := {}
	var seen := {}
	for item in pool:
		if not eligible(item) or seen.has(item.id) or item.rarity >= rarity_weights.size():
			continue
		var bonus: float = category_bonuses.get(item.category, 0.0)
		var weight := item.base_weight * rarity_weights[item.rarity] * (1.0 + bonus)
		if weight > 0 and is_finite(weight):
			seen[item.id] = true
			weights[item] = weight
	return weights

func _sample(weights: Dictionary) -> Array[UpgradeDefinition]:
	var result: Array[UpgradeDefinition] = []
	while result.size() < 2 and not weights.is_empty():
		var index := rng.rand_weighted(PackedFloat32Array(weights.values()))
		var item: UpgradeDefinition = weights.keys()[index]
		result.append(item)
		weights.erase(item)
	return result

func draw() -> Array[UpgradeDefinition]:
	offers = _sample(_candidates())
	return offers

func _alternatives() -> Dictionary:
	var choices := _candidates()
	var previous := {}
	for offer in offers:
		previous[offer.id] = true
	var fresh := {}
	for item in choices:
		if not previous.has(item.id):
			fresh[item] = choices[item]
	return fresh

func has_alternative() -> bool:
	return not offers.is_empty() and not _alternatives().is_empty()

func reroll(chest: Node) -> bool:
	if not state.active or chest.phase != chest.Phase.OPEN or offers.is_empty():
		return false
	var cost: int = chest.reroll_cost()
	if cost <= 0 or state.run_shards < cost:
		return false
	var fresh := _alternatives()
	if fresh.is_empty():
		return false
	var next := _sample(fresh)
	# With only one unseen Echo, retain one weighted card from the old pair.
	if next.size() == 1:
		var old := _candidates()
		for item in old.keys():
			if item.id == next[0].id:
				old.erase(item)
		if old.is_empty():
			return false
		next.append(_sample(old)[0])
	if not state.spend_run_shards(cost):
		return false
	chest.rerolls += 1
	offers = next
	return true

func choose(index: int) -> bool:
	if index < 0 or index >= offers.size() or not eligible(offers[index]):
		return false
	var item := offers[index]
	offers.clear()
	var count: int = state.upgrades.get(item.id, 0) + 1
	state.upgrades[item.id] = count
	var combat = actor.get_node("Combat")
	var health = actor.get_node("Health")
	var value := item.effect_value
	if "power" in item and not item.power.is_empty():
		actor.get_node("EchoPowers").grant(item.power, count * value)
		return true
	match item.effect_type:
		Effect.ADD_ATTACK_DAMAGE:
			combat.damage += roundi(value)
		Effect.ADD_MAX_HEALTH:
			health.maximum += roundi(value)
			health.heal(roundi(value))
		Effect.HEAL_FLAT:
			health.heal(roundi(value))
		Effect.MULTIPLY_MOVE_SPEED:
			actor.speed = base_speed * (1.0 + count * value)
		Effect.MULTIPLY_ATTACK_SPEED:
			combat.attack_delay = base_delay / (1.0 + count * value)
		Effect.MULTIPLY_DASH_COOLDOWN:
			combat.dash_cooldown = maxf(combat.dash_duration, base_cooldown * (1.0 - count * value))
	return true
