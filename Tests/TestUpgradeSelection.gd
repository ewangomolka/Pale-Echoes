extends SceneTree

var failures := 0
var main
var manager
var state

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func send(event: InputEvent) -> void:
	Input.parse_input_event(event)
	Input.flush_buffered_events()
	await process_frame
	await process_frame

func pad(button: JoyButton) -> void:
	for down in [true,false]:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.pressed = down
		await send(event)

func run() -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	current_scene = main
	manager = main.get_node("UpgradeManager")
	state = main.get_node("RunState")
	var actor = main.player
	var combat = actor.get_node("Combat")
	var health = actor.get_node("Health")
	var room = main.get_node("RunDirector").room
	var panel = main.get_node("EchoPanel")
	actor.position = room.chest.global_position
	await pad(JOY_BUTTON_A)
	check(not paused and room.chest.phase == 0, "Locked before clear")
	for enemy in room.encounter.get_children():
		enemy.take_damage(100)
	await pad(JOY_BUTTON_A)
	check(paused and panel.visible and manager.offers.size() == 2, "Controller open")
	var before: Vector3 = actor.position
	await pad(JOY_BUTTON_X)
	await pad(JOY_BUTTON_B)
	await pad(JOY_BUTTON_DPAD_RIGHT)
	check(root.gui_get_focus_owner() == panel.cards.get_child(1), "Controller right")
	for value in [-1.0,1.0,0.0]:
		var axis := InputEventJoypadMotion.new()
		axis.axis = JOY_AXIS_LEFT_X
		axis.axis_value = value
		await send(axis)
		check(root.gui_get_focus_owner() == panel.cards.get_child(0 if value < 0 else 1), "Stick focus")
	var chosen = manager.offers[1]
	await pad(JOY_BUTTON_A)
	check(not paused and state.upgrades.get(chosen.id,0) == 1, "Controller select")
	check(actor.position == before and combat.attack_left == 0 and combat.cooldown == 0, "No input leak")
	await pad(JOY_BUTTON_A)
	check(not paused and not manager.choose(0) and state.upgrades.size() == 1, "No second reward")
	main.queue_free()
	await process_frame
	await process_frame
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	current_scene = main
	manager = main.get_node("UpgradeManager")
	actor = main.player
	state = main.get_node("RunState")
	health = actor.get_node("Health")
	combat = actor.get_node("Combat")
	var all_items: Array = manager.pool.slice(0,6)
	for i in 100:
		var pair: Array = manager.draw()
		check(pair.size() == 2 and pair[0].id != pair[1].id, "Distinct choices")
		check(pair[0].id != &"second_wind" and pair[1].id != &"second_wind", "No overheal offer")
	var gated = all_items[0].duplicate()
	gated.requires_unlock = true
	gated.unlock_id = &"unlock"
	check(not manager.eligible(gated), "Unlock filter")
	manager.unlocked.append(&"unlock")
	gated.minimum_depth = 2
	check(not manager.eligible(gated), "Depth filter")
	gated.minimum_depth = 1
	gated.prerequisites.append(&"required")
	check(not manager.eligible(gated), "Prerequisite filter")
	state.upgrades[&"required"] = 1
	check(manager.eligible(gated), "Eligible after prerequisite")
	health.damage(40)
	for item in all_items:
		manager.pool.clear()
		manager.pool.append(item)
		manager.pool.append(item)
		check(manager.draw().size() == 1 and manager.choose(0), "Single option " + item.display_name)
		check(not manager.choose(0), "Once")
	check(health.maximum == 120 and health.current == 115, "Health effects")
	check(combat.damage == 15 and is_equal_approx(combat.attack_delay,0.35/1.2), "Attack effects")
	check(is_equal_approx(actor.speed,6.9) and is_equal_approx(combat.dash_cooldown,0.675), "Movement effects")
	manager.draw()
	manager.choose(0)
	check(manager.draw().is_empty() and is_equal_approx(combat.dash_cooldown,0.45), "Stack cap")
	manager.pool.clear()
	manager.pool.append(all_items[0])
	room = main.get_node("RunDirector").room
	for enemy in room.encounter.get_children():
		enemy.take_damage(100)
	actor.position = room.chest.global_position
	await pad(JOY_BUTTON_A)
	var card = main.get_node("EchoPanel").cards.get_child(0)
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = root.get_final_transform() * card.get_global_rect().get_center()
		click.pressed = down
		await send(click)
	check(not paused and combat.damage == 18 and combat.attack_left == 0, "Click card without attack")
	main.get_node("RunDirector")._enter_room()
	room = main.get_node("RunDirector").room
	manager.pool.clear()
	for enemy in room.encounter.get_children():
		enemy.take_damage(100)
	actor.position = room.chest.global_position
	await pad(JOY_BUTTON_A)
	check(not paused and room.chest.phase == room.chest.Phase.TAKEN, "Empty pool permits exit")
	if failures == 0:
		print("PASS: all six Echoes, filtering, caps, mouse, controller, modal and chest locks")
	quit(1 if failures else 0)
