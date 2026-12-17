extends RefCounted

var previous: StringName
var visited: Dictionary = {}

func choose(pool: Array, depth: int, rng: RandomNumberGenerator, required: Array = [], excluded: Array = []) -> RoomDefinition:
	var eligible: Array[RoomDefinition] = []
	for room: RoomDefinition in pool:
		if not room or not room.scene or not room.scene.can_instantiate() or room.room_id.is_empty():
			continue
		if depth < room.minimum_depth or (room.maximum_depth >= 0 and depth > room.maximum_depth):
			continue
		if not is_finite(room.base_weight) or room.base_weight <= 0:
			continue
		if not required.all(func(tag): return tag in room.tags):
			continue
		if excluded.any(func(tag): return tag in room.tags):
			continue
		eligible.append(room)
	if eligible.is_empty():
		# The director supplies a separate safe room outside the filtered pool.
		return null
	var alternatives := eligible.filter(func(r): return r.room_id != previous)
	if not alternatives.is_empty():
		eligible = alternatives
	# Introduce every eligible template before allowing weighted revisits.
	var unseen := eligible.filter(func(r): return not visited.has(r.room_id))
	if not unseen.is_empty():
		eligible = unseen
	var weights := PackedFloat32Array()
	for definition in eligible:
		weights.append(definition.base_weight)
	var selected: RoomDefinition = eligible[rng.rand_weighted(weights)]
	previous = selected.room_id
	visited[previous] = true
	return selected
