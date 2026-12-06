extends SceneTree

func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() != 2:
		printerr("Provide the absolute loose mod directory and packed install output directory.")
		quit(2)
		return
	var result := build(arguments[0], arguments[1])
	quit(0 if result == OK else 1)


static func build(source_dir: String, output_dir: String) -> Error:
	var pack_dir := output_dir.path_join("mods")
	var error := DirAccess.make_dir_recursive_absolute(pack_dir)
	if error != OK:
		return error

	var pack_path := pack_dir.path_join("lucid-blocks-vr.pck")
	var packer := PCKPacker.new()
	error = packer.pck_start(pack_path)
	if error != OK:
		return error
	for resource_dir in ["xr_injector", ".godot/imported"]:
		error = _pack_directory(packer, source_dir, resource_dir)
		if error != OK:
			return error
	error = packer.flush()
	if error != OK:
		return error

	for directory in ["XRConfigs", "xr_injector"]:
		error = DirAccess.make_dir_recursive_absolute(output_dir.path_join(directory))
		if error != OK:
			return error
	error = DirAccess.copy_absolute(
		source_dir.path_join("xr_injector/openxr_action_map.tres"),
		output_dir.path_join("xr_injector/openxr_action_map.tres")
	)
	if error != OK:
		return error
	for file in DirAccess.get_files_at(source_dir.path_join("XRConfigs")):
		if file.get_extension() != "cfg":
			continue
		error = DirAccess.copy_absolute(
			source_dir.path_join("XRConfigs").path_join(file),
			output_dir.path_join("XRConfigs").path_join(file)
		)
		if error != OK:
			return error

	var override := ConfigFile.new()
	error = override.load(source_dir.path_join("override.cfg"))
	if error != OK:
		return error
	# OpenXR reads this path during engine startup, before the game's mod loader runs.
	override.set_value("xr", "openxr/default_action_map", "res://xr_injector/openxr_action_map.tres")
	error = override.save(output_dir.path_join("override.cfg"))
	if error == OK:
		print("Built Lucid Blocks VR package: ", pack_path)
	return error


static func _pack_directory(packer: PCKPacker, source_dir: String, relative_dir: String) -> Error:
	var directory := DirAccess.open(source_dir.path_join(relative_dir))
	if directory == null:
		printerr("Cannot open mod directory: ", relative_dir)
		return DirAccess.get_open_error()
	for file in directory.get_files():
		var relative_path := relative_dir.path_join(file)
		var error := packer.add_file("res://".path_join(relative_path), source_dir.path_join(relative_path))
		if error != OK:
			printerr("Cannot pack mod resource: ", relative_path)
			return error
	for child in directory.get_directories():
		var error := _pack_directory(packer, source_dir, relative_dir.path_join(child))
		if error != OK:
			return error
	return OK
