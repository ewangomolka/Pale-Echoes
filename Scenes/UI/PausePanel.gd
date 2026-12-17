extends CanvasLayer

@onready var stack := $Shade/Center/Panel/Stack

func present(state: Node, pool: Array) -> void:
	var names := PackedStringArray()
	for item in pool:
		if state.upgrades.has(item.id):
			names.append("%s ×%d" % [item.display_name, state.upgrades[item.id]])
	stack.get_node("Stats").text = "Depth %d   ·   %d defeated   ·   %d run shards" % [
		state.mansion_depth, state.kills, state.run_shards]
	stack.get_node("Build").text = "No Echoes collected yet" if names.is_empty() else "    /    ".join(names)
	get_tree().paused = true
	show()
	stack.get_node("Resume").grab_focus()

func _ready() -> void:
	stack.get_node("Resume").pressed.connect(resume)

func _input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("pause") or event.is_action_pressed("ui_accept") or event.is_action_pressed("interact")):
		get_viewport().set_input_as_handled()
		resume()

func resume() -> void:
	hide()
	get_tree().paused = false
