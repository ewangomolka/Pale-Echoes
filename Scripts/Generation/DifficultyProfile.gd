extends Resource

@export_range(1, 20) var rooms_per_step := 3
@export_range(0, 10) var max_steps := 3
@export_range(1, 8) var enemy_cap := 4
@export_range(0.0, 1.0) var health_step := 0.1
@export_range(0.0, 1.0) var damage_step := 0.1

func step_at(depth: int) -> int:
	return clampi(floori(float(depth - 1) / rooms_per_step), 0, max_steps)

func spawns(markers: Node3D, base_count: int, depth: int, rng: RandomNumberGenerator) -> Array:
	var choices := markers.get_children()
	var count := mini(choices.size(), clampi(base_count + step_at(depth), 1, enemy_cap))
	# Choose distinct authored positions without consuming global randomness.
	for i in count:
		var j := rng.randi_range(i, choices.size() - 1)
		var original := choices[i]
		choices[i] = choices[j]
		choices[j] = original
	return choices.slice(0, count)

func configure(enemy: Node, depth: int) -> void:
	# Configure before entering the tree so health initializes at the new maximum.
	var step := step_at(depth)
	var health := enemy.get_node("Health")
	health.maximum = roundi(health.maximum * (1.0 + step * health_step))
	enemy.damage = roundi(enemy.damage * (1.0 + step * damage_step))
