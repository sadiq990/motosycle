extends SceneTree
## Writes every stored value of every level, resource, and scene to a file.
## Tools/check_export.sh compares the project with an exported pack this way.
##
##   godot --headless --path GameProject --script res://tests/dump_resources.gd -- <output file>

const FOLDERS: PackedStringArray = ["res://levels", "res://resources", "res://scenes"]
## Left out of the export on purpose.
const NOT_SHIPPED: String = "test_track.tres"

var _out: FileAccess
var _seen: Dictionary[Resource, bool] = {}


func _initialize() -> void:
	_out = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	for folder: String in FOLDERS:
		_write_folder(folder)
	# Rides are plain files, so an export filter could lose them without a word.
	for rival: Rival in (load("res://resources/rivals.tres") as RivalList).rivals:
		_out.store_line("%s %s" % [rival.ride_path(), FileAccess.get_md5(rival.ride_path())])
	_out.store_line("END")
	_out.close()
	quit()


func _write_folder(folder: String) -> void:
	for child: String in DirAccess.get_directories_at(folder):
		_write_folder(folder.path_join(child))
	var names: Dictionary[String, bool] = {}
	for file: String in DirAccess.get_files_at(folder):
		# A pack may list a converted file under another name.
		names[file.trim_suffix(".remap")] = true
	for file: String in names:
		if file.get_extension() in ["tres", "tscn"] and file != NOT_SHIPPED:
			_write_value(folder.path_join(file), load(folder.path_join(file)), true)


func _write_value(path: String, value: Variant, is_file: bool = false) -> void:
	if value is PackedScene:
		if is_file:
			_write_scene(path, value as PackedScene)
		else:
			_out.store_line("%s -> %s" % [path, (value as PackedScene).resource_path])
	elif value is Resource:
		var resource: Resource = value
		if not is_file and resource.resource_path != "" and not "::" in resource.resource_path:
			_out.store_line("%s -> %s" % [path, resource.resource_path])
		elif not _seen.has(resource):
			_seen[resource] = true
			_write_properties(path, resource)
	elif value is Object:
		_out.store_line("%s is %s" % [path, (value as Object).get_class()])
	elif value is Array:
		_out.store_line("%s size %d" % [path, (value as Array).size()])
		for i: int in (value as Array).size():
			_write_value("%s[%d]" % [path, i], value[i])
	else:
		_out.store_line("%s = %s" % [path, var_to_str(value).replace("\n", " ")])


## Compares the nodes, because the packed form orders its data differently.
func _write_scene(path: String, scene: PackedScene) -> void:
	var top: Node = scene.instantiate()
	_write_properties(path, top)
	for node: Node in top.find_children("*", "", true, false):
		_write_properties("%s/%s" % [path, top.get_path_to(node)], node)
	top.free()


func _write_properties(path: String, object: Object) -> void:
	for property: Dictionary in object.get_property_list():
		if property["usage"] & PROPERTY_USAGE_STORAGE and property["name"] not in [
				"script", "resource_scene_unique_id"]:
			_write_value("%s:%s" % [path, property["name"]], object.get(property["name"]))
