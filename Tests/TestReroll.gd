extends SceneTree

var failures := 0
var main
var director
var manager
var state
var panel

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

func open_chest() -> void:
	for enemy in director.room.encounter.get_children():
		enemy.take_damage(1000)
	main.player.position = director.room.chest.global_position
	await pad(JOY_BUTTON_A)
	check(paused and panel.visible, "Chest opens")

func run() -> void:
	main = load("res://Scenes/Main/Main.tscn").instantiate()
	main.fixed_seed = 55
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	current_scene = main
	main.get_node("GameState").banked_shards = 100
	director = main.get_node("RunDirector")
	state = main.get_node("RunState")
	panel = main.get_node("EchoPanel")
	manager = main.get_node("UpgradeManager")
	state.add_run_shards(12)
	var chest = director.room.chest
	check(not manager.reroll(chest) and not state.spend_run_shards(-1), "Closed and negative cost")
	await open_chest()
	var before: Array = manager.offers.duplicate()
	var room_rng: int = state.rng.state
	await pad(JOY_BUTTON_DPAD_DOWN)
	check(root.gui_get_focus_owner() == panel.reroll, "Reroll focus")
	await pad(JOY_BUTTON_A)
	check(paused and state.run_shards == 7 and chest.reroll_cost() == 7, "First cost")
	check(main.get_node("HUD/Shards").text.ends_with("7") and not panel.reroll.disabled, "HUD and exact affordability")
	check(manager.offers.size() == 2 and manager.offers[0] != manager.offers[1] and manager.offers[0] not in before and manager.offers[1] not in before, "Fresh pair")
	for down in [true,false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = root.get_final_transform() * panel.reroll.get_global_rect().get_center()
		click.pressed = down
		await send(click)
	check(state.run_shards == 0 and panel.reroll.disabled and chest.reroll_cost() == 9, "Second cost and disabled")
	before = manager.offers.duplicate()
	var old_rng: int = manager.rng.state
	main._reroll()
	check(manager.offers == before and manager.rng.state == old_rng and state.run_shards == 0 and chest.rerolls == 2, "No overdraft or redraw")
	check(state.rng.state == room_rng and main.get_node("GameState").banked_shards == 100, "Independent room seed and bank")
	await pad(JOY_BUTTON_A)
	check(not paused and state.upgrades.size() == 1 and not manager.reroll(chest), "Choose once")
	director._enter_room()
	state.add_run_shards(20)
	manager.pool = manager.pool.slice(0,3)
	await open_chest()
	chest = director.room.chest
	check(chest.reroll_cost() == 5, "Price resets")
	before = manager.offers.duplicate()
	main._reroll()
	check(manager.offers.size() == 2 and manager.offers[0] != manager.offers[1] and manager.offers[0] not in before and manager.offers[1] in before, "One alternative")
	manager.pool = manager.offers.duplicate()
	main._show_offers(chest)
	main._reroll()
	check(panel.reroll.disabled and state.run_shards == 15, "Exhausted pool")
	await pad(JOY_BUTTON_A)
	state.finish_run()
	state.finish_run()
	check(main.get_node("GameState").banked_shards == 115, "Bank remainder once")
	await process_frame
	if failures == 0:
		print("PASS: mouse and pad rerolls, prices, HUD, no overdraft, eligibility, reset and bank")
	quit(1 if failures else 0)
