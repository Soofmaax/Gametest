extends RefCounted

const PATH := "user://blackout-v1.save"
var snapshot := {}
var path: String

func _init(filename := PATH):
	path = filename

func freeze(s: Dictionary) -> bool:
	snapshot = s.duplicate(true)
	# Les ordres ponctuels du mixeur n'appartiennent pas à la simulation.
	snapshot.events.clear()
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file:
		return false
	file.store_var(snapshot)
	file.flush()
	if file.get_error() != OK:
		return false
	file.close()
	return DirAccess.rename_absolute(path+".tmp",path) == OK

func load_disk() -> bool:
	if not FileAccess.file_exists(path):
		return false
	var file := FileAccess.open(path,FileAccess.READ)
	if not file:
		return false
	var data = file.get_var(false)
	if data is Dictionary and data.get("version") == 1 and data.has("p") and data.has("slot"):
		# Les parties du premier prototype se déroulaient sous la pluie.
		data.merge({"found":[],"note_left":0.,"rain":true})
		snapshot = data
		return true
	return false

func restore() -> Dictionary:
	return snapshot.duplicate(true)
