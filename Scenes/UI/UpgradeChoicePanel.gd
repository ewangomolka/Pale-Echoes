extends CanvasLayer

signal reroll_requested
signal selected(index: int)
const TINT := [Color("c7d4e6"), Color("77bfff"), Color("ca99ff"), Color("ffd07a")]
@onready var cards := $Shade/Center/Stack/Cards
@onready var reroll := $Shade/Center/Stack/Reroll
var accepting := false
var last_card := 0

func _ready() -> void:
	reroll.pressed.connect(_request_reroll)
	for i in 2:
		var button := Button.new()
		button.custom_minimum_size = Vector2(320,225)
		button.add_theme_font_size_override("font_size", 19)
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_pick.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		cards.add_child(button)

func present(items: Array, stacks: Dictionary, balance: int, cost: int, available: bool) -> void:
	$Shade/Center/Stack/Balance.text = "Run shards   ·   %d" % balance
	reroll.disabled = not available or balance < cost
	reroll.text = "Reroll   ·   %d Aura Shards" % cost
	if not available:
		reroll.text += "   /   No alternatives"
	elif balance < cost:
		reroll.text += "   /   Need %d more" % (cost - balance)
	last_card = 0
	if not visible:
		$Shade.modulate.a = 0.0
		create_tween().tween_property($Shade,"modulate:a",1.0,0.22)
	get_tree().paused = true
	show()
	for i in 2:
		var card: Button = cards.get_child(i)
		card.visible = i < items.size()
		if not card.visible:
			continue
		var item: UpgradeDefinition = items[i]
		var tier: String = UpgradeDefinition.Rarity.keys()[item.rarity]
		var category: String = UpgradeDefinition.Category.keys()[item.category]
		card.text = "%s   /   %s\n\n%s\n\n%s\n\nRank %d of %d" % [
			tier, category, item.display_name, item.description, stacks.get(item.id,0)+1, item.maximum_stacks]
		for style in ["normal","hover","focus","pressed","hover_pressed"]:
			var box := StyleBoxFlat.new()
			box.bg_color = Color("202138") if style == "normal" else Color("37304a")
			box.border_color = TINT[item.rarity] if style == "normal" else Color("ffca70")
			box.set_border_width_all(1 if style == "normal" else 4)
			box.set_corner_radius_all(10)
			card.add_theme_stylebox_override(style, box)
	cards.get_child(0).grab_focus()
	accepting = true

func _input(event: InputEvent) -> void:
	if not accepting:
		return
	var vertical: bool = event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_Y
	if vertical or event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		if vertical and absf(event.axis_value) < 0.55:
			return
		var down: bool = event.axis_value > 0 if vertical else event.is_action_pressed("ui_down")
		if down and not reroll.disabled:
			var current := get_viewport().gui_get_focus_owner()
			if current and current.get_parent() == cards:
				last_card = current.get_index()
			reroll.grab_focus()
		elif not down:
			cards.get_child(last_card).grab_focus()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadMotion and event.axis == JOY_AXIS_LEFT_X:
		if absf(event.axis_value) > 0.55:
			var target := 1 if event.axis_value > 0 and cards.get_child(1).visible else 0
			cards.get_child(target).grab_focus()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("ui_right"):
		var index := 1 if event.is_action_pressed("ui_right") and cards.get_child(1).visible else 0
		cards.get_child(index).grab_focus()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		var focus := get_viewport().gui_get_focus_owner()
		if focus == reroll:
			_request_reroll()
		elif focus and focus.get_parent() == cards:
			_pick(focus.get_index())

func _request_reroll() -> void:
	if accepting and not reroll.disabled:
		reroll_requested.emit()

func _pick(index: int) -> void:
	if not accepting:
		return
	accepting = false
	hide()
	selected.emit(index)
	get_tree().paused = false
