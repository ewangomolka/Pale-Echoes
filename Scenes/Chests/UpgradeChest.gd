extends Node3D

signal consumed
enum Phase { LOCKED, READY, OPEN, TAKEN }
var phase := Phase.LOCKED

@export_range(1, 999) var base_cost := 5
@export_range(0, 999) var cost_step := 2
var rerolls := 0

func reroll_cost() -> int:
	return base_cost + cost_step * rerolls

func unlock() -> void:
	if phase == Phase.LOCKED:
		phase = Phase.READY
		$VisualRoot/Label.text = "◆  ECHO"
		$VisualRoot/Label.show()

func nearby(actor: Node3D) -> bool:
	return global_position.distance_to(actor.global_position) <= 2.0

func try_open(actor: Node3D) -> bool:
	if phase != Phase.READY or not nearby(actor):
		return false
	phase = Phase.OPEN
	var open := create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_parallel()
	open.tween_property($VisualRoot/Lid,"rotation:x",-1.2,0.24)
	open.tween_property($VisualRoot/Lid,"position",Vector3(0,0.96,-0.38),0.24)
	return true

func consume() -> void:
	if phase != Phase.OPEN:
		return
	phase = Phase.TAKEN
	$VisualRoot/Label.hide()
	consumed.emit()
