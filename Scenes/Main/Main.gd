extends Node

const PlayerScene := preload("res://Scenes/Player/Player.tscn")
@export_group("Developer overrides")
@export var fixed_seed := 0
@export_enum("random","entrance","library","ballroom") var first_room := "random"
@export_range(1,999) var start_depth := 1
@export_range(0,9999) var grant_shards := 0
var testing := false
var arrival: Tween
var player: CharacterBody3D


# Keep the last detected binding visible during control tests.
func _input(event: InputEvent) -> void:
	for action in InputMap.get_actions():
		if action.begins_with("ui_"):
			continue
		if event.is_action_pressed(action, false, true):
			var device := "Controller" if event is InputEventJoypadButton or event is InputEventJoypadMotion else "Keyboard / mouse"
			%Status.text = "%s   ·   %s" % [device, action]
			return

func _ready() -> void:
	$EchoPanel.reroll_requested.connect(_reroll)
	$EchoPanel.selected.connect(_select_echo)
	$RunState.shards_changed.connect($HUD.shards_changed)
	$RunState.finished.connect(_return_to_camp)
	$RunDirector.room_entered.connect(_show_room)
	get_viewport().size_changed.connect(_frame_arena)
	_frame_arena()
	testing = OS.is_debug_build() and (fixed_seed != 0 or first_room != "random" or start_depth != 1 or grant_shards > 0)
	if testing:
		$GameState.save.path = ""
	$GameState.load_progress()
	$Camp.setup($GameState)
	$Camp.enter_requested.connect(_begin)
	$HUD.hide()
	$Camp.present("Test session   ·   Saving disabled" if testing else "Campsite   /   Outside the mansion")

func _begin() -> void:
	if $RunState.active:
		return
	$Camp.hide()
	$Camp/VisualRoot.hide()
	$Camera.make_current()
	$HUD.show()
	player = PlayerScene.instantiate()
	add_child(player)
	var health := player.get_node("Health")
	$GameState.prepare_run(health, $UpgradeManager)
	health.changed.connect($HUD.health_changed)
	health.died.connect($RunState.finish_run)
	$HUD.health_changed(health.current, health.maximum)
	$RunState.begin_new_run(fixed_seed if testing and fixed_seed != 0 else randi())
	if testing:
		$RunState.mansion_depth = start_depth - 1
		$RunState.add_run_shards(grant_shards)
		$RunDirector.forced_first_room = first_room if first_room != "random" else ""
	$UpgradeManager.begin($RunState, player)
	$HUD/Reward.text = ""
	$RunDirector.start($RunState, player, $Camera)

func _show_room(title: String) -> void:
	if arrival:
		arrival.kill()
	$HUD/Arrival.text = "%02d   /   %s" % [$RunState.mansion_depth,title]
	$HUD/Arrival.modulate.a = 0
	arrival = create_tween()
	arrival.tween_property($HUD/Arrival,"modulate:a",1.0,0.15)
	arrival.tween_interval(0.85)
	arrival.tween_property($HUD/Arrival,"modulate:a",0.0,0.4)
	$HUD/Info.text = "Depth %d   ·   %s\nSeed %d" % [$RunState.mansion_depth, title, $RunState.run_seed]

func _return_to_camp(amount: int) -> void:
	$GameState.return_to_camp(amount)
	$HUD.hide()
	var summary := "Depth %d   ·   %d rooms cleared   ·   %d defeated
%d spent   ·   %d banked" % [
		$RunState.mansion_depth, $RunState.clears, $RunState.kills, $RunState.spent, amount]
	$Camp.present(summary + ("   ·   Test only" if testing else ""))
	player.queue_free()
	$RunDirector.clear_room.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and $RunState.active:
		get_viewport().set_input_as_handled()
		$PausePanel.present($RunState,$UpgradeManager.pool)
		return
	if event.is_action_pressed("interact"):
		if $RunState.active:
			var chest = $RunDirector.room.chest
			if chest.try_open(player):
				var items: Array = $UpgradeManager.draw()
				if items.is_empty():
					$HUD/Reward.text = "No eligible Echoes"
					chest.consume()
				else:
					_show_offers(chest)
			else:
				$RunDirector.try_exit()


func _process(_delta: float) -> void:
	if not $RunState.active:
		return
	var room = $RunDirector.room
	if room.chest.phase == room.chest.Phase.READY:
		$HUD/Message.text = "E / South button   ·   Open chest" if room.chest.nearby(player) else "Room clear   ·   Find the gold chest"
	elif room.encounter.is_cleared:
		$HUD/Message.text = "E / South button   ·   Next room" if room.near_exit(player) else "Room clear   ·   Collect shards and reach the exit"
	else:
		$HUD/Message.text = "Chasers remaining   ·   %d" % room.encounter.remaining
	var combat := player.get_node("Combat")
	$HUD.dash_changed(combat.cooldown)
	if combat.extra_charges:
		$HUD/Dash.text = "Dash   %d / 2" % (2 - combat.pending_charges)
	var input := player.get_node("PlayerInput")
	var raw: Vector2 = input.stick if input.pad_moves else input.movement
	$HUD/Debug.text = "%s    |    Move  %.2f, %.2f    |    Aim XZ  %.2f, %.2f    |    Stick  %.2f    /    Deadzone  %.2f" % [
		input.Source.keys()[input.source], raw.x, raw.y, input.aim.x, input.aim.z, input.stick.length(), input.deadzone]

func _frame_arena() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	$Camera.size = maxf(17.5, 31.0 * viewport_size.y / maxf(viewport_size.x, 1.0))

func _select_echo(index: int) -> void:
	var chest = $RunDirector.room.chest
	if chest.phase != chest.Phase.OPEN:
		return
	var item: UpgradeDefinition = $UpgradeManager.offers[index]
	if $UpgradeManager.choose(index):
		chest.consume()
		$HUD/Reward.text = "%s   ×%d" % [item.display_name, $RunState.upgrades[item.id]]

func _show_offers(chest: Node) -> void:
	$EchoPanel.present($UpgradeManager.offers, $RunState.upgrades, $RunState.run_shards,
		chest.reroll_cost(), $UpgradeManager.has_alternative())

func _reroll() -> void:
	if not $RunState.active or not $EchoPanel.visible:
		return
	var chest = $RunDirector.room.chest
	if $UpgradeManager.reroll(chest):
		_show_offers(chest)
