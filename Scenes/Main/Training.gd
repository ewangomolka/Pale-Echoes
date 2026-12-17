extends Node

# Keep the last detected binding visible during control tests.
func _input(event: InputEvent) -> void:
	for action in InputMap.get_actions():
		if action.begins_with("ui_"):
			continue
		if event.is_action_pressed(action, false, true):
			var device := "Controller" if event is InputEventJoypadButton or event is InputEventJoypadMotion else "Keyboard / mouse"
			%Status.text = "%s   ·   %s" % [device, action]
			return

func _process(_delta: float) -> void:
	$HUD.dash_changed($Player/Combat.cooldown)
	var input := $Player/PlayerInput
	var raw: Vector2 = input.stick if input.pad_moves else input.movement
	$HUD/Debug.text = "%s    |    Move  %.2f, %.2f    |    Aim XZ  %.2f, %.2f    |    Stick  %.2f    /    Deadzone  %.2f" % [
		input.Source.keys()[input.source], raw.x, raw.y, input.aim.x, input.aim.z, input.stick.length(), input.deadzone]

func _ready() -> void:
	$Player/Health.changed.connect($HUD.health_changed)
	$HUD.health_changed($Player/Health.current, $Player/Health.maximum)
	$Encounter.shards_changed.connect($HUD.shards_changed)
	$Encounter.message_changed.connect($HUD/Message.set_text)
	$Encounter.setup($Player, $Chaser)
	get_viewport().size_changed.connect(_frame_arena)
	_frame_arena()

func _frame_arena() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	$Camera.size = maxf(17.5, 31.0 * viewport_size.y / maxf(viewport_size.x, 1.0))
