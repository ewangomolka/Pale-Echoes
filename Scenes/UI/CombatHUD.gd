extends CanvasLayer

func health_changed(current: int, maximum: int) -> void:
	$Health.max_value = maximum
	$Health.value = current
	$Title.text = "Health   %d / %d" % [current, maximum]

func shards_changed(amount: int) -> void:
	$Shards.text = "Aura Shards   %d" % amount

func dash_changed(seconds: float) -> void:
	$Dash.text = "Dash   Ready" if seconds <= 0 else "Dash   %.1fs" % seconds
