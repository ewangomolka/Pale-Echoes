extends Node

signal shards_changed(amount: int)
signal finished(amount: int)
var kills := 0
var clears := 0
var spent := 0
var active := false
var run_seed: int
var mansion_depth := 0
var run_shards := 0
var upgrades := {}
var rng := RandomNumberGenerator.new()

func begin_new_run(seed_value: int) -> void:
	if active:
		return
	kills = 0
	clears = 0
	spent = 0
	run_seed = seed_value
	rng.seed = run_seed
	mansion_depth = 0
	run_shards = 0
	upgrades.clear()
	active = true
	shards_changed.emit(0)

func add_run_shards(amount: int) -> void:
	if active and amount > 0:
		run_shards += amount
		shards_changed.emit(run_shards)

func spend_run_shards(cost: int) -> bool:
	if not active or cost <= 0 or cost > run_shards:
		return false
	spent += cost
	run_shards -= cost
	shards_changed.emit(run_shards)
	return true

func finish_run() -> void:
	if not active:
		return
	active = false
	var remaining := run_shards
	run_shards = 0
	shards_changed.emit(0)
	finished.emit(remaining)
