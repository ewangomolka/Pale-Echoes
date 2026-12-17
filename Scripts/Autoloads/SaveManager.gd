extends RefCounted

const VERSION := 1
var path := "user://camp.json"
var notice := ""
var blocked := false

func load_profile() -> Dictionary:
	if path.is_empty() or not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		blocked = true
		notice = "Cannot read profile. Progress is temporary."
		return {}
	var json := JSON.new()
	var valid := json.parse(file.get_as_text()) == OK
	file.close()
	if valid and json.data is Dictionary:
		var data: Dictionary = json.data
		if data.get("schema_version") == VERSION:
			if (data.get("banked_shards") is float or data.get("banked_shards") is int) and data.get("camp_purchase_levels") is Dictionary:
				return data
		elif data.has("schema_version"):
			blocked = true
			notice = "Unsupported save version. Progress is temporary."
			return {}
	# Keep the original bytes before allowing another save.
	var backup := path + ".invalid-" + str(Time.get_ticks_usec())
	if DirAccess.copy_absolute(path, backup) != OK:
		blocked = true
		notice = "Damaged profile. Progress is temporary."
	else:
		notice = "Damaged profile backed up. Starting fresh."
	return {}

func store(data: Dictionary) -> bool:
	if path.is_empty():
		return true
	if blocked:
		return false
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "  "))
		file.flush()
		var ok := file.get_error() == OK
		file.close()
		if ok and DirAccess.rename_absolute(temporary, path) == OK:
			notice = ""
			return true
	notice = "Save failed. Progress is temporary."
	return false
