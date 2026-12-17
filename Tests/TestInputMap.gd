extends SceneTree

var failed := false
var status: Label

func _initialize() -> void:
	run.call_deferred()

func check(event: InputEvent, action: String) -> void:
	status.text = ""
	root.push_input(event)
	if status.text.get_slice("·", 1).strip_edges() != action:
		push_error("Expected '%s', got '%s'" % [action, status.text])
		failed = true

func run() -> void:
	var main: Node = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	main.get_node("GameState").save.path = ""
	root.add_child(main)
	main.get_node("Camp").start.pressed.emit()
	main.set_process_unhandled_input(false) # Check all bindings without opening a modal.
	status = main.get_node("%Status")
	await process_frame
	var keys := [KEY_A, KEY_D, KEY_W, KEY_S, KEY_SPACE, KEY_E, KEY_ESCAPE]
	var actions := ["move_left_kbm", "move_right_kbm", "move_up_kbm", "move_down_kbm", "dash", "interact", "pause"]
	for i in keys.size():
		var key := InputEventKey.new()
		key.physical_keycode = keys[i]
		key.pressed = true
		check(key, actions[i])
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	check(click, "attack")
	var buttons := [JOY_BUTTON_X, JOY_BUTTON_B, JOY_BUTTON_A, JOY_BUTTON_START]
	for i in buttons.size():
		var button := InputEventJoypadButton.new()
		button.button_index = buttons[i]
		button.pressed = true
		check(button, ["attack", "dash", "interact", "pause"][i])
	for i in 4:
		var stick := InputEventJoypadMotion.new()
		stick.axis = JOY_AXIS_LEFT_X if i < 2 else JOY_AXIS_LEFT_Y
		stick.axis_value = -1.0 if i % 2 == 0 else 1.0
		check(stick, actions[i].replace("_kbm", "_pad"))
		stick.axis_value *= 0.1
		check(stick, "")
		stick.axis = JOY_AXIS_RIGHT_X if i < 2 else JOY_AXIS_RIGHT_Y
		stick.axis_value *= 10
		check(stick, "")
	if not failed:
		print("PASS: 16 bindings, 4 drift checks, 4 ignored right-stick directions")
	quit(1 if failed else 0)
