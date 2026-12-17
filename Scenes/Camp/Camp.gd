extends CanvasLayer

signal enter_requested
@onready var stack := $Center/Panel/Stack
@onready var start := $Center/Panel/Stack/Start
var game
var buttons: Array[Button] = []
var stick_held := false

func setup(profile: Node) -> void:
	game = profile
	start.pressed.connect(_enter)
	buttons.append(start)
	for item in game.purchases:
		var button := Button.new()
		button.custom_minimum_size.y = 74
		button.pressed.connect(_buy.bind(item))
		stack.get_node("Shop").add_child(button)
		buttons.append(button)
	for button in buttons:
		var focus := StyleBoxFlat.new()
		focus.bg_color = Color("473443")
		focus.border_color = Color("ffcb79")
		focus.set_border_width_all(2)
		focus.set_corner_radius_all(6)
		button.add_theme_stylebox_override("focus",focus)
		button.add_theme_color_override("font_disabled_color",Color("a7aabd"))
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func present(summary: String) -> void:
	show()
	$VisualRoot.show()
	$VisualRoot/View.make_current()
	stack.get_node("Summary").text = summary
	_refresh("Up / Down to browse   ·   Enter or South to confirm")
	start.grab_focus()

func _refresh(message: String) -> void:
	stack.get_node("Balance").text = "Banked Aura Shards   ·   %d" % game.banked_shards
	stack.get_node("Feedback").text = game.save.notice if game.save.notice else message
	for i in game.purchases.size():
		var item: CampUpgradeDefinition = game.purchases[i]
		var level: int = game.levels[item.purchase_id]
		var button := buttons[i+1]
		button.disabled = not game.can_buy(item)
		var price := "Complete" if level >= item.maximum_level else "%d shards" % item.cost
		button.text = "%s   ·   %d/%d   ·   %s\n%s" % [item.display_name, level, item.maximum_level, price, item.description]
		if button.disabled and button.has_focus():
			start.grab_focus()

func _buy(item: CampUpgradeDefinition) -> void:
	if game.purchase(item):
		_refresh("%s upgraded. Applies to every new run." % item.display_name)
	else:
		_refresh("Purchase unavailable.")
	if not get_viewport().gui_get_focus_owner():
		start.grab_focus()

func _enter() -> void:
	if visible:
		hide()
		$VisualRoot.hide()
		enter_requested.emit()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var focus := get_viewport().gui_get_focus_owner()
	var index := maxi(0, buttons.find(focus))
	var step := 0
	if event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_Y:
		if absf(event.axis_value) < 0.3:
			stick_held = false
		elif not stick_held and absf(event.axis_value) > 0.6:
			step = signi(int(signf(event.axis_value)))
			stick_held = true
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_down"):
		step = 1
	elif event.is_action_pressed("ui_up"):
		step = -1
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if not buttons[index].disabled:
			buttons[index].pressed.emit()
	if step:
		get_viewport().set_input_as_handled()
		for i in buttons.size():
			index = posmod(index + step, buttons.size())
			if not buttons[index].disabled:
				buttons[index].grab_focus()
				break
