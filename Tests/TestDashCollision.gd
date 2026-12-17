extends SceneTree

var failures := 0
var actor
var foe
var direction: Vector3

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func frames(count: int) -> void:
	for i in count:
		await physics_frame

func dash(distance: float, origin := Vector3.ZERO) -> void:
	actor.position = origin
	foe.position = origin + direction * distance
	actor.controls.aim = direction
	actor.get_node("Combat").cooldown = 0
	actor.get_node("Combat").wants_dash = true
	await frames(11)

func run() -> void:
	var main = load("res://Scenes/Main/Training.tscn").instantiate()
	root.add_child(main)
	actor = main.get_node("Player")
	foe = main.get_node("Chaser")
	foe.set_physics_process(false)
	direction = main.get_node("Arena").global_basis.x
	await frames(2)
	await dash(1.5)
	check(actor.position.distance_to(direction * 3.2) < 0.01, "Pass through Chaser")
	check(actor.get_collision_exceptions().is_empty() and foe.get_collision_exceptions().is_empty(), "Restore both bodies")
	check(actor.test_move(actor.global_transform, -direction * 2), "Normal movement blocked again")
	await dash(3.2)
	check(actor.position.distance_to(foe.position) >= 0.86 and actor.position.dot(direction) > 1.9, "Clear landing")
	await dash(1.1, direction * 9)
	check(absf(actor.position.dot(direction)-11.6) < 0.02, "Wall blocks dash")
	actor.dash_through_enemies = false
	await dash(1.5)
	check(actor.position.dot(direction) < 0.66, "Disabled setting")
	if failures == 0:
		print("PASS: dash traversal, restoration, walking collision, occupied landing, wall and toggle")
	quit(1 if failures else 0)
