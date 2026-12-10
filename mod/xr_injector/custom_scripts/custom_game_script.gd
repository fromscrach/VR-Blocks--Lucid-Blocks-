extends Node

# Convenience Left VR controller reference, do not modify, will be set in xr_scene.gd automatically
var left_controller : XRController3D
# Convenience Right VR controller reference, do not modify, will be set in xr_scene.gd automatically
var right_controller : XRController3D
# Convenience VR Camera / HMD reference, do not modify, will be set in xr_scene.gd automatically
var hmd : XRCamera3D
# Convenience reference to Primary (weapon/turning hand) controller set by user, do not modify, will be set in xr_scene.gd automatically
var primary_controller
# Convenience reference to Secondary (movement/off-hand) controller set by user, do not modify, will be set in xr_scene.gd automatically
var secondary_controller
# Convenience XR Scene reference (the parent node of all of UGVR), do not modify, will be set in xr_scene.gd
var xr_scene : Node3D = null
# Convenience reference to the node at the top of the scene tree in any game, allows finding or getting other nodes in game scene tree
var scene_root = null
# Convenience reference to active flat screen game camera
var active_flat_screen_camera3D = null
# Variables to hold control map 3D label objects
var xr_primary_control_mapping_label3D : Label3D = null
var xr_secondary_control_mapping_label3D : Label3D = null
var xr_hmd_control_mapping_label3D : Label3D = null
# Track whether single use function has already been called
var on_xr_setup_already_run : bool = false
# Basic clear 2D shader (for use in trying to replace problematic canvas item shaders)
var default_2d_transparent_shader = """
shader_type canvas_item;

void fragment(){
  COLOR = vec4(1.0, 1.0, 1.0, 0.0);
}
"""
# Basic clear 3D mesh shader (for use in trying to replace problematic mesh shaders)
var default_3d_transparent_mesh_shader = """
shader_type spatial;
render_mode unshaded, transparent;

void fragment() {
	ALBEDO = vec3(1.0); // RGB = white
	ALPHA = 0.0;        // Fully transparent
}
"""

# Put game specific custom variables here for your code, e.g., var game_name_important_node = null


# Called when the node enters the scene tree for the first time.  Can't use convenience references yet as they will not be set up yet.
func _ready():
	process_priority = -100

# Called only once after xr scene and all convenience variables are set, insert any code you want to run then here
# Note that you can now access any of the xr scene variables directly at this point, example: xr_scene.xr_pointer.enabled=false
func _on_xr_setup_run_once():
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	_lucid_restore_volumetric_fog()
	# Don't try to run code if xr_scene not set yet
	if not xr_scene:
		return
	
	# Always make sure references to convenience variables are current
	left_controller = xr_scene.xr_left_controller
	right_controller = xr_scene.xr_right_controller
	hmd = xr_scene.xr_camera_3d
	primary_controller = xr_scene.primary_controller
	secondary_controller = xr_scene.secondary_controller
	active_flat_screen_camera3D = xr_scene.current_camera
	
	# If any of the references are invalid, return (may have to use not is_instance_valid() here instead)
	if not (left_controller and right_controller and hmd and primary_controller and secondary_controller):
		return
		
	# Run single use function the first time after all convenience variables are set up
	if not on_xr_setup_already_run:
		on_xr_setup_already_run = true
		_on_xr_setup_run_once()
	
	_update_lucid_blocks_vr()
	# Note that you can now access any of the xr scene variables directly, example: xr_scene.xr_pointer.enabled=false

# Called each physics frame
func _physics_process(delta):
	# Don't try to run code if xr_scene not set yet
	if not xr_scene:
		return
	
	# If any of the references are invalid, return
	if not (left_controller and right_controller and hmd and primary_controller and secondary_controller):
		return
	
	# Put any code you want to run each physics tick here
	



## Built in UGVR Convenience Functions for Your Potential Use
# But remember you have full access to all Godot GDSCript scripting for Godot 4 - just be mindful of game's Godot version.
# To be on the safe side, aim to use Godot 4.2 documentation when finding potential methods, properties and signals

# Convenience function to get node reference by absolute path to node
func get_node_reference_by_absolute_path(absolute_node_path : NodePath) -> Node:
	var node = get_node_or_null(absolute_node_path)
	return node

# Convenience function to get node from path relative to scene root 
func get_node_from_scene_root_relative_path(relative_path_from_scene_root : String) -> Node:
	if not scene_root:
		return null
	var node = scene_root.get_node_or_null(relative_path_from_scene_root)
	return node

# Convenience function to find the first game node with a certain name in the scene
# Use * to match any number of wildcard characters and ? to match any single wildcard character
func find_first_node_by_name(node_name_pattern : String) -> Node:
	if not scene_root:
		return null
	var found_node : Node = scene_root.find_child(node_name_pattern, true, false)
	return found_node

# Convenience function to find all game nodes with a name containing the pattern string in the scene
# Use * to match any number of wildcard characters and ? to match any single wildcard character
func find_all_nodes_with_pattern_in_name(pattern_in_name : String) -> Array:
	if not scene_root:
		return []
	var found_nodes : Array = scene_root.find_children(pattern_in_name, "", true, false)
	return found_nodes

# Convenience function to find all game nodes of a certain class in the scene
func find_nodes_by_class(class_type : String) -> Array:
	if not scene_root:
		return []
	var class_nodes : Array = scene_root.find_children("*", class_type, true, false)
	return class_nodes

# Convenience function to move game node to track controller, may not work in all instances, offset is x, y, z relative to controller
func reparent_game_node_to_controller(game_node : Node3D, controller : XRController3D, offset: Vector3 = Vector3(0,0,0)) -> void:
	var remote_transform : RemoteTransform3D = RemoteTransform3D.new()
	var node_holder : Node3D = Node3D.new()
	controller.add_child(node_holder)
	node_holder.transform.origin = offset
	node_holder.add_child(remote_transform)
	remote_transform.update_scale = false
	remote_transform.remote_path = game_node.get_path()

# Convenience function to move game node to track HMD, may not work in all instances, offset is x, y, z relative to HMD
func reparent_game_node_to_hmd(game_node : Node3D, hmd_node : XRCamera3D, offset: Vector3 = Vector3(0,0,0)) -> void:
	var remote_transform : RemoteTransform3D = RemoteTransform3D.new()
	var node_holder : Node3D = Node3D.new()
	hmd_node.add_child(node_holder)
	node_holder.transform.origin = offset
	node_holder.add_child(remote_transform)
	remote_transform.update_scale = false
	remote_transform.remote_path = game_node.get_path()

# Convenience function to try to delete a problematic shader from a 3D mesh, may cause game crashes if game code depends on setting variables in the shader
func remove_shader_from_mesh(mesh_node : MeshInstance3D)-> void :
	var surface_material = mesh_node.get_surface_override_material(0)
	if surface_material:
		if surface_material.is_class("ShaderMaterial"):
			surface_material.get_shader().set_code(default_3d_transparent_mesh_shader)

# Convenience funcrion to try to delete a problematic shader from a 2D canvas object (like a rectangle on the screen), may cause game crashes if game code depends on setting variables in the shader
func remove_shader_from_UI_object(canvas_item : CanvasItem)-> void :
	var surface_material = canvas_item.material
	if surface_material:
		if surface_material.is_class("ShaderMaterial"):
			surface_material.get_shader().set_code(default_2d_transparent_shader)

# Convenience function to completely remove a potential problematic material from a mesh.  May have unintended consequences or create unwarranted visual artifacts.
func remove_material_from_mesh(mesh_node : MeshInstance3D) -> void:
	var number_of_surface_materials = mesh_node.get_surface_override_material_count()
	for i in range(number_of_surface_materials):
		mesh_node.set_surface_override_material(i, null)
	var mesh = mesh_node.mesh	
	if mesh:
		var mesh_surface_count = mesh.get_surface_count()
		for i in range(mesh_surface_count):
			mesh.surface_set_material(i, null)

# Convenience function to completely remove a potential problematic material from a 2D item (like a UI item).  May have unintended consequences or create unwarranted visual artifacts.	
func remove_material_from_UI_object(canvas_item : CanvasItem) -> void:
	canvas_item.material = null

# Convenience function to hide a node.  May need to be run in _process if other game code may dynamically hide and show the element
func hide_node(node : Node) -> void:
	if node.has_method("hide"):
		node.hide()
	else:
		for property_dictionary in node.get_property_list():
			if "visible" in property_dictionary["name"]:
				node.visible = false
				break

# Convenience function to show a hidden node. May need to be run in _process if other game code may dynamically hide and show the element
func show_node(node : Node) -> void:
	if node.has_method("show"):
		node.show()
	else:
		for property_dictionary in node.get_property_list():
			if "visible" in property_dictionary["name"]:
				node.visible = true
				break

# Convenience function to print a scene tree of the scene at the time the function is called to the existing log for the game
# The log is usually found in Users/userscomputername/AppData/Roaming/Godot/app_userdata/game_name, but some games maintain their user data with logs in other folders
# This can be used to find potential nodes for reparenting, adjusting shaders, etc., without having to try to decompile the flat screen game
func print_scene_tree_pretty_to_game_log() -> void:
	get_tree().current_scene.print_tree_pretty()

# Convenience function to print a scene tree of the scene at the time the function is called to a text file dedicated to this purpose in the XRConfigs folder.  Note that by default the file does NOT clear.  Set to true instead when calling the function to just print the latest scene tree to the file.
# This can be used to find potential nodes for reparenting, adjusting shaders, etc., without having to try to decompile the flat screen game
func print_scene_tree_pretty_to_text_file(full_file_path : String = "", clear_previous_contents : bool = false) -> void:
	var text_file = full_file_path if full_file_path != "" else xr_scene.xr_config_handler.cfg_base_path + "/xr_scene_tree_print_log.txt"
	if clear_previous_contents == true and FileAccess.file_exists(text_file):
		OS.move_to_trash(text_file)
	var file = FileAccess.open(text_file, FileAccess.WRITE)
	var node_tree_string = get_tree().current_scene.get_tree_string_pretty() + "\n\n"
	file.store_string(node_tree_string)

# Convenience function to show a text message to the user for a designated time period at the location of a controller or the camera, with a designated offset
func show_text_in_vr(text_to_show : String, location : Node3D, offset : Vector3 = Vector3.ZERO, time_to_show : float = 15.0) -> void:
	var label = Label3D.new()
	location.add_child(label)
	label.transform.origin = offset
	label.set_width(800.0)
	label.render_priority = 2
	label.font_size = 24
	label.pixel_size = 0.0005
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.set_draw_flag(Label3D.DrawFlags.FLAG_DISABLE_DEPTH_TEST, true)
	label.set_draw_flag(Label3D.DrawFlags.FLAG_SHADED, false)
	label.text = text_to_show
	await get_tree().create_timer(time_to_show).timeout
	label.visible = false
	
# Convenience function to show VR control mapping (optionally for a designated time period)
func show_vr_control_mapping(time_to_show: float = 0.0) -> void:
	if not xr_scene:
		return

	# Only build the labels once
	if not is_instance_valid(xr_primary_control_mapping_label3D) and not is_instance_valid(xr_secondary_control_mapping_label3D) and not is_instance_valid(xr_hmd_control_mapping_label3D):
		if not is_instance_valid(xr_scene.xr_config_handler):
			return

		# Load the action map config
		var cfg = ConfigFile.new()
		var err = cfg.load(xr_scene.xr_config_handler.game_action_map_cfg_path)
		if err != OK:
			print("Failed to load VR control mapping config in custom_game_script show vr control mapping function: %s" % xr_scene.xr_config_handler.game_action_map_cfg_path)
			return

		# Prepare grouped control strings
		var primary_vr_controls = ""
		var secondary_vr_controls = ""
		var miscellaneous_controls = ""

		# Iterate each game action mapping
		for action_key in cfg.get_section_keys("GAME_ACTIONS"):
			var raw_value = cfg.get_value("GAME_ACTIONS", action_key)
			print("raw_value: ", raw_value)
			var mapping_str = ""
			var mapping_str_direction = ""
			if typeof(raw_value) == TYPE_ARRAY:
				mapping_str = str(raw_value[0])
				mapping_str_direction = str(raw_value[1])
			else:
				mapping_str = str(raw_value)
			var display_mapping = ""

			# Override stick & trigger mappings
			if mapping_str.contains("LeftStick"):
				display_mapping = "Secondary VR Controller Thumbstick Move"
			elif mapping_str.contains("LeftTrigger"):
				display_mapping = "Secondary VR Controller Trigger"
			elif mapping_str.contains("RightStick"):
				display_mapping = "Primary VR Controller Thumbstick Move"
				if mapping_str_direction:
					if mapping_str.contains("X"):
						display_mapping += " Left" if mapping_str_direction.contains("-1.0") else " Right"
					if mapping_str.contains("Y"):
						display_mapping += " Up" if mapping_str_direction.contains("-1.0") else " Down"
						
			elif mapping_str.contains("RightTrigger"):
				display_mapping = "Primary VR Controller Trigger"

			# Handle unmapped entries
			elif mapping_str == "needs_joypad_mapping":
				display_mapping = "Not Mapped"

			# All other joypad buttons
			else:
				display_mapping = mapping_str.replace("Joypad", "")
				display_mapping = display_mapping.replace("A/Cross", "Primary VR Controller A/X")
				display_mapping = display_mapping.replace("B/Circle", "Secondary VR Controller A/X")
				display_mapping = display_mapping.replace("X/Square", "Primary VR Controller B/Y")
				display_mapping = display_mapping.replace("Y/Triangle", "Secondary VR Controller B/Y")
				display_mapping = display_mapping.replace("RB", "Primary VR Controller Grip")
				display_mapping = display_mapping.replace("LB", "Secondary VR Controller Grip")
				display_mapping = display_mapping.replace("L3", "Secondary VR Controller Thumbstick Click")
				display_mapping = display_mapping.replace("R3", "Primary VR Controller Thumbstick Click")

			# Prepare a line for this action
			var line = "%s: %s\n" % [action_key, display_mapping]

			# Append into the appropriate group
			if display_mapping == "Not Mapped":
				miscellaneous_controls += line
			elif display_mapping.contains("Secondary VR Controller Thumbstick Move"):
				continue
			elif display_mapping.contains("Primary VR Controller"):
				primary_vr_controls += line
			elif display_mapping.contains("Secondary VR Controller"):
				secondary_vr_controls += line
			else:
				miscellaneous_controls += line

		# Add extra instructions to misc
		var added_control_info = """

Activate radial menu: Hold primary thumbstick down, hover over option and release
Start/Select: HOTKEY plus bound start / select key
DPad: HOTKEY plus directions on secondary thumbstick
Toggle VR pointer: Primary controller near head, press trigger
Reload controls: Secondary controller near head, press B/Y

**You can activate arm swing movement and jump, 
physical melee, and motion sickness vignette in config files**

		"""
		miscellaneous_controls += added_control_info

		# Create and configure the 3D labels
		xr_primary_control_mapping_label3D = Label3D.new()
		xr_secondary_control_mapping_label3D = Label3D.new()
		xr_hmd_control_mapping_label3D = Label3D.new()
		primary_controller.add_child(xr_primary_control_mapping_label3D)
		secondary_controller.add_child(xr_secondary_control_mapping_label3D)
		hmd.add_child(xr_hmd_control_mapping_label3D)
		
		for xr_control_mapping_label3D in [xr_primary_control_mapping_label3D, xr_secondary_control_mapping_label3D, xr_hmd_control_mapping_label3D]:
			xr_control_mapping_label3D.set_width(800.0)
			xr_control_mapping_label3D.render_priority = 2
			xr_control_mapping_label3D.font_size = 16
			xr_control_mapping_label3D.pixel_size = 0.0005
			xr_control_mapping_label3D.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			xr_control_mapping_label3D.set_draw_flag(Label3D.DrawFlags.FLAG_DISABLE_DEPTH_TEST, true)
			xr_control_mapping_label3D.set_draw_flag(Label3D.DrawFlags.FLAG_SHADED, false)
		xr_primary_control_mapping_label3D.transform.origin = Vector3(0, 0.1, 0.1)
		xr_secondary_control_mapping_label3D.transform.origin = Vector3(0, 0.1, 0.1)
		xr_hmd_control_mapping_label3D.transform.origin = Vector3(0,-0.2,-0.8)

		# Set text for each respective Label3D
		xr_primary_control_mapping_label3D.text = primary_vr_controls
		xr_secondary_control_mapping_label3D.text = secondary_vr_controls
		xr_hmd_control_mapping_label3D.font_size = 24
		xr_hmd_control_mapping_label3D.text = miscellaneous_controls

	else:
		xr_primary_control_mapping_label3D.visible = true
		xr_secondary_control_mapping_label3D.visible = true
		xr_hmd_control_mapping_label3D.visible = true
	
	# Optionally hide after a delay
	if time_to_show > 0.0:
		await get_tree().create_timer(time_to_show).timeout
		xr_primary_control_mapping_label3D.visible = false
		xr_secondary_control_mapping_label3D.visible = false
		xr_hmd_control_mapping_label3D.visible = false

# Convenience function to hide VR control mapping display if its visible
func hide_vr_control_mapping() -> void:
	if is_instance_valid(xr_primary_control_mapping_label3D) and is_instance_valid(xr_secondary_control_mapping_label3D) and is_instance_valid(xr_hmd_control_mapping_label3D):
		xr_primary_control_mapping_label3D.visible = false
		xr_secondary_control_mapping_label3D.visible = false
		xr_hmd_control_mapping_label3D.visible = false


	
# Setter function for xr_scene reference, called in xr_scene.gd automatically
func set_xr_scene(new_xr_scene) -> void:
	xr_scene = new_xr_scene
	scene_root = get_node("/root")


# Lucid Blocks uses fullscreen sky quads and camera-mounted gameplay rays.
const LUCID_SKY_SHADERS = [
	"res://main/world/rendering/sky/sky.gdshader",
	"res://main/fractal/shader/mandelbulb_sky.gdshader",
]
var lucid_camera: Camera3D
var lucid_rays: Array[RayCast3D] = []
var lucid_ray_lengths: Array[float] = []
var lucid_sky_hook_connected := false
var lucid_pointer_suspended := false
var lucid_game_menu: Control

func _update_lucid_blocks_vr() -> void:
	var interface := XRServer.find_interface("OpenXR")
	if interface == null or not interface.is_initialized():
		return

	if not lucid_sky_hook_connected:
		lucid_sky_hook_connected = true
		_lucid_patch_fractal_stereo()
		var hope_effect := preload("res://xr_injector/custom_scripts/lucid_hope_cube.gd").new()
		hope_effect.viewer = hmd
		add_child(hope_effect)
		get_tree().node_added.connect(_queue_lucid_sky_check)
		for mesh in get_tree().root.find_children("*", "MeshInstance3D", true, false):
			_hide_lucid_sky_quad(mesh)

	var mouse_handler := get_node_or_null("/root/MouseHandler")
	var playing := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if mouse_handler != null:
		playing = playing or mouse_handler.get("captured") == true
	var game_menu_open := _lucid_is_game_menu_open()
	playing = playing and not game_menu_open and not get_tree().paused
	lucid_playing = playing and not xr_scene.ugvr_menu_showing
	if not lucid_playing or not _lucid_right_hand_tracked():
		_lucid_set_routed_action(&"trigger", false, &"")
		_lucid_set_routed_action(&"grip", false, &"")
	_lucid_update_background_sky.call_deferred()
	_lucid_check_y_hold()
	_lucid_check_b_hold()
	_lucid_update_ui_visibility()
	_sync_lucid_ui_coordinates(xr_scene.xr_main_viewport2d_in_3d)
	_place_lucid_menu_panel(xr_scene.xr_main_viewport2d_in_3d, playing)
	if playing and not xr_scene.ugvr_menu_showing:
		if xr_scene.xr_pointer.enabled:
			xr_scene.xr_pointer.set_enabled(false)
			lucid_pointer_suspended = true
	elif not xr_scene.ugvr_menu_showing and (game_menu_open or lucid_pointer_suspended):
		if not xr_scene.xr_pointer.enabled:
			xr_scene.xr_pointer.set_enabled(true)
		lucid_pointer_suspended = false

	if is_instance_valid(active_flat_screen_camera3D) and (not is_instance_valid(lucid_camera) or lucid_camera != active_flat_screen_camera3D):
		_find_lucid_rays(active_flat_screen_camera3D)
	_lucid_sync_eye_height()
	_lucid_update_gameplay_aim()
	_lucid_update_combat_haptics()
	_lucid_update_aiming_line()
	_lucid_update_vr_item_display.call_deferred()
	_lucid_update_compact_hotbar(xr_scene.xr_main_viewport2d_in_3d)


func _find_lucid_rays(camera: Camera3D) -> void:
	lucid_camera = camera
	lucid_player = null
	lucid_native_hand = null
	lucid_break_blocks = null
	lucid_movement_pivot = null
	lucid_rays.clear()
	lucid_ray_lengths.clear()
	var parent := camera.get_parent()
	while parent != null and not parent is CharacterBody3D:
		parent = parent.get_parent()
	if parent == null:
		return
	lucid_player = parent as CharacterBody3D
	lucid_break_blocks = lucid_player.get_node_or_null("%BreakBlocks")
	lucid_movement_pivot = parent.find_child("RotationPivot", true, false) as Node3D
	for ray_name in ["AimRayCast3D", "InteractRayCast3D", "LookRayCast3D"]:
		var ray := parent.find_child(ray_name, true, false) as RayCast3D
		if ray != null:
			ray.add_exception(lucid_player)
			var own_interact_area := lucid_player.get_node_or_null("%InteractArea3D") as CollisionObject3D
			if is_instance_valid(own_interact_area):
				ray.add_exception(own_interact_area)
			lucid_rays.append(ray)
			lucid_ray_lengths.append(ray.target_position.length())
	print("Lucid Blocks VR gameplay rays found: ", lucid_rays.size())

func _queue_lucid_sky_check(node: Node) -> void:
	if node is MeshInstance3D:
		_hide_lucid_sky_quad.call_deferred(node)

func _hide_lucid_sky_quad(node: MeshInstance3D) -> void:
	if not is_instance_valid(node) or node.mesh == null:
		return
	for i in node.mesh.get_surface_count():
		var material := node.get_active_material(i) as ShaderMaterial
		if material != null and material.shader != null and material.shader.resource_path in LUCID_SKY_SHADERS:
			node.layers = 0
			if material.shader.resource_path == LUCID_SKY_SHADERS[0]:
				lucid_sky_plane = node
			print("Lucid Blocks VR disabled fullscreen sky pass: ", node.name)
			return


# Move the menu panel and its pointer collision surface together.
func _place_lucid_menu_panel(panel: Node3D, playing: bool) -> void:
	if not is_instance_valid(panel):
		return
	const PLAY_POSITION := &"lucid_play_position"
	if panel.get_parent() != hmd:
		panel.remove_meta(PLAY_POSITION)
		return
	if not panel.has_meta(PLAY_POSITION):
		panel.set_meta(PLAY_POSITION, panel.position)
	var play_position: Vector3 = panel.get_meta(PLAY_POSITION)
	var distance_added := 0.3048 * XRServer.world_scale
	if playing:
		panel.position = play_position + Vector3(0, 0, -distance_added)
	else:
		panel.position = Vector3(play_position.x, play_position.y * 0.4, play_position.z * 0.56 - distance_added)

# The game lays out its pixel-art UI in the root window's logical coordinates.
func _sync_lucid_ui_coordinates(panel: Node3D) -> void:
	if not is_instance_valid(panel):
		return
	var root := get_tree().root
	var logical_size := root.get_visible_rect().size
	if logical_size.x < 2.0 or logical_size.y < 2.0:
		return
	var body := panel.get_node("StaticBody3D")
	if body._viewport != root:
		return
	body.input_in_viewport_coordinates = true
	body.report_touch_events = false
	_lucid_set_inventory_pointer(body)
	if panel.viewport_size != logical_size:
		panel.set_viewport_size(logical_size)
		print("Lucid Blocks VR UI logical size: ", logical_size)
	var screen_size: Vector2 = panel.screen_size
	var fitted_height := screen_size.x * logical_size.y / logical_size.x
	if not is_equal_approx(screen_size.y, fitted_height):
		panel.set_screen_size(Vector2(screen_size.x, fitted_height))

const LUCID_UI_HOLD_MS := 650
var lucid_y_started_ms := -1
var lucid_y_used_for_toggle := false
var lucid_ui_hidden := false
var lucid_movement_pivot: Node3D
var lucid_playing := false

func lucid_start_y_hold() -> void:
	if lucid_y_started_ms < 0:
		lucid_y_started_ms = Time.get_ticks_msec()
		lucid_y_used_for_toggle = false

func lucid_finish_y_hold(button_index: int) -> bool:
	if lucid_y_started_ms < 0:
		return false
	_lucid_check_y_hold()
	lucid_y_started_ms = -1
	if not lucid_y_used_for_toggle:
		_lucid_send_short_button(button_index)
	return true

func _lucid_send_short_button(button_index: int) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button_index
	event.pressed = true
	Input.parse_input_event(event)
	await get_tree().create_timer(0.06).timeout
	var release := InputEventJoypadButton.new()
	release.button_index = button_index
	Input.parse_input_event(release)

func _lucid_check_y_hold() -> void:
	if lucid_y_started_ms >= 0 and not lucid_y_used_for_toggle and Time.get_ticks_msec() - lucid_y_started_ms >= LUCID_UI_HOLD_MS:
		lucid_y_used_for_toggle = true
		lucid_ui_hidden = not lucid_ui_hidden

func _lucid_is_game_menu_open() -> bool:
	if not is_instance_valid(lucid_game_menu):
		lucid_game_menu = get_tree().root.find_child("GameMenu", true, false) as Control
	# In the game menu, state 0 is DEFAULT (the gameplay HUD).
	return is_instance_valid(lucid_game_menu) and lucid_game_menu.is_visible_in_tree() and lucid_game_menu.get("state") != 0

func _lucid_update_ui_visibility() -> void:
	var hide_panels := lucid_ui_hidden and lucid_playing
	for panel in [xr_scene.xr_main_viewport2d_in_3d, xr_scene.xr_secondary_viewport2d_in_3d]:
		if is_instance_valid(panel):
			if panel.visible == hide_panels:
				panel.visible = not hide_panels
			if panel.enabled == hide_panels:
				panel.set_enabled(not hide_panels)

func lucid_head_relative_stick(stick: Vector2) -> Vector2:
	if not lucid_playing or not is_instance_valid(lucid_movement_pivot) or not is_instance_valid(hmd):
		return stick
	var body_basis := lucid_movement_pivot.global_basis.orthonormalized()
	var up := body_basis.y
	var forward := (-hmd.global_basis.z).slide(up)
	if forward.length_squared() < 0.001:
		forward = up.cross(hmd.global_basis.x)
	forward = forward.normalized()
	var right := forward.cross(up)
	var local := body_basis.inverse() * (right * stick.x - forward * stick.y)
	return Vector2(local.x, local.z)

const LUCID_PROJECTILE_SCRIPTS = [
	"held_ball_thrower", "held_blaster", "held_explosive", "held_gun",
	"held_heart_thrower", "held_rod_thrower", "held_rope", "held_spawner",
	"held_star_thrower",
]
var lucid_player: CharacterBody3D
var lucid_hotbar_control: Control
var lucid_heart_control: Control
var lucid_hotbar_quad: MeshInstance3D
var lucid_hotbar_material: ShaderMaterial
var lucid_aiming_line: MeshInstance3D
var lucid_mudra_ray: RayCast3D
var lucid_mudra_player: CharacterBody3D

const LUCID_MUDRA_SCENE := "res://main/items/held_item/held_rope/held_forever_rope.tscn"
# The native hook SnapChecker queries terrain and hookable entities.
const LUCID_HOOK_MASK := 4097

func _lucid_has_projectile_item() -> bool:
	return _lucid_held_item_uses_script(LUCID_PROJECTILE_SCRIPTS)

func _lucid_held_item_uses_script(script_names: Array) -> bool:
	if not is_instance_valid(lucid_player):
		return false
	var item: Object = lucid_player.get("held_item")
	if not is_instance_valid(item):
		return false
	var script := item.get_script() as Script
	while script != null:
		if script.resource_path.get_file().get_basename() in script_names:
			return true
		script = script.get_base_script()
	return false

var lucid_eye_height_calibrated := false
var lucid_targeting_transforms: Dictionary = {}
var lucid_suppressed_ray_masks: Dictionary = {}

func _lucid_sync_eye_height() -> void:
	if not lucid_playing or not is_instance_valid(lucid_player) or xr_scene.use_roomscale or xr_scene.xr_use_vehicle_mode:
		return
	var remote := xr_scene.current_camera_remote_transform as RemoteTransform3D
	if not is_instance_valid(remote):
		return
	var world_scale: float = xr_scene.xr_world_scale
	if not lucid_eye_height_calibrated:
		# Godot's tracked camera position is already in scaled world units.
		if xr_scene.user_height <= 0.0:
			if hmd.position.y < 0.10 * world_scale:
				return
			xr_scene.user_height = hmd.position.y / world_scale
		lucid_eye_height_calibrated = true
	var height_offset: float = xr_scene.user_height * world_scale
	var parent_basis := remote.get_parent_node_3d().global_basis
	var offset := parent_basis.inverse() * (Vector3.DOWN * height_offset)
	if not remote.position.is_equal_approx(offset):
		remote.position = offset
		remote.force_update_transform()

func _lucid_hand_guide_origin(pose: Transform3D) -> Vector3:
	return pose.origin - pose.basis.z.normalized() * (0.04 * XRServer.world_scale)

func _lucid_right_hand_tracked() -> bool:
	return is_instance_valid(right_controller) and right_controller.get_has_tracking_data()

func _lucid_update_gameplay_aim() -> void:
	var tracked := _lucid_right_hand_tracked()
	for ray in lucid_suppressed_ray_masks.keys():
		if is_instance_valid(ray) and not tracked and ray in lucid_rays:
			continue
		if is_instance_valid(ray):
			ray.collision_mask = lucid_suppressed_ray_masks[ray]
		lucid_suppressed_ray_masks.erase(ray)
	if not is_instance_valid(lucid_player) or not tracked:
		_lucid_restore_targeting_transforms([])
		for ray in lucid_rays:
			if is_instance_valid(ray) and not lucid_suppressed_ray_masks.has(ray):
				# An explicit game raycast update can still query a disabled RayCast3D.
				lucid_suppressed_ray_masks[ray] = ray.collision_mask
				ray.collision_mask = 0
				ray.force_raycast_update()
		return

	var shooting := lucid_playing and _lucid_has_projectile_item()
	var attacking := lucid_playing and &"attack" in lucid_routed_actions.values()
	var hand_pose := right_controller.global_transform
	var hand_direction := -hand_pose.basis.z.normalized()
	var hand_origin := _lucid_hand_guide_origin(hand_pose)
	var hand_marker := lucid_player.get("hand") as Node3D if shooting or attacking else null
	var held := lucid_player.get("held_item") as Node3D if shooting else null
	var gun_ray := _lucid_firing_gun_ray(held)
	var active_nodes: Array = [hand_marker, gun_ray]
	active_nodes.append_array(lucid_rays)
	_lucid_restore_targeting_transforms(active_nodes)
	_lucid_align_targeting_node(hand_marker, hand_origin)
	if is_instance_valid(gun_ray):
		_lucid_align_targeting_node(gun_ray, hand_origin)
		# HeldGun writes a world-space shot vector into this ray's local target.
		gun_ray.global_basis = Basis.IDENTITY

	for i in lucid_rays.size():
		var ray := lucid_rays[i]
		if not is_instance_valid(ray):
			continue
		_lucid_align_targeting_node(ray, hand_origin)
		ray.target_position = ray.to_local(hand_origin + hand_direction * lucid_ray_lengths[i])
		ray.force_raycast_update()

func _lucid_firing_gun_ray(held: Node3D) -> RayCast3D:
	if not is_instance_valid(held) or not Input.is_action_pressed(&"interact") or not held.has_method("fire") or not held.has_method("shoot"):
		return null
	return held.get_node_or_null("%RayCast3D") as RayCast3D

func _lucid_align_targeting_node(node: Node3D, origin: Vector3) -> void:
	if not is_instance_valid(node):
		return
	if not lucid_targeting_transforms.has(node):
		lucid_targeting_transforms[node] = node.transform
	node.global_position = origin

func _lucid_restore_targeting_transforms(active: Array) -> void:
	for node in lucid_targeting_transforms.keys():
		if is_instance_valid(node) and node in active:
			continue
		if is_instance_valid(node):
			node.transform = lucid_targeting_transforms[node]
		lucid_targeting_transforms.erase(node)

func _lucid_update_aiming_line() -> void:
	if not lucid_playing or not _lucid_right_hand_tracked():
		if is_instance_valid(lucid_aiming_line):
			lucid_aiming_line.hide()
		return
	_lucid_place_hand_line(right_controller.global_transform)

func _lucid_place_hand_line(hand_pose: Transform3D) -> void:
	if not is_instance_valid(lucid_aiming_line):
		lucid_aiming_line = MeshInstance3D.new()
		lucid_aiming_line.name = "LucidAimingLine"
		var cylinder := CylinderMesh.new()
		cylinder.radial_segments = 8
		cylinder.rings = 1
		cylinder.top_radius = 0.0025
		cylinder.bottom_radius = cylinder.top_radius
		lucid_aiming_line.mesh = cylinder
		var line_material := StandardMaterial3D.new()
		line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		line_material.albedo_color = Color(0.35, 0.9, 1.0)
		lucid_aiming_line.material_override = line_material
		lucid_aiming_line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(lucid_aiming_line)
	var world_scale := XRServer.world_scale
	var direction := -hand_pose.basis.z.normalized()
	var start := _lucid_hand_guide_origin(hand_pose)
	var length := _lucid_guide_length(start, direction, 3.048 * world_scale)
	if length <= 0.0001:
		lucid_aiming_line.hide()
		return
	var mesh := lucid_aiming_line.mesh as CylinderMesh
	lucid_aiming_line.global_transform = Transform3D(
		Basis(Quaternion(Vector3.UP, direction)).scaled_local(Vector3(world_scale, length / mesh.height, world_scale)),
		start + direction * length * 0.5
	)
	lucid_aiming_line.show()

func _lucid_guide_length(start: Vector3, direction: Vector3, default_length: float) -> float:
	if not is_instance_valid(lucid_player):
		return default_length
	var held := lucid_player.get("held_item") as Node3D
	if not is_instance_valid(held) or held.scene_file_path != LUCID_MUDRA_SCENE:
		return default_length
	var reach := float(held.get("max_distance"))
	if reach <= 0.0:
		return default_length
	if not is_instance_valid(lucid_mudra_ray):
		lucid_mudra_ray = RayCast3D.new()
		lucid_mudra_ray.name = "LucidMudraPreviewRay"
		lucid_mudra_ray.enabled = false
		lucid_mudra_ray.collision_mask = LUCID_HOOK_MASK
		add_child(lucid_mudra_ray)
	if lucid_mudra_player != lucid_player:
		lucid_mudra_player = lucid_player
		lucid_mudra_ray.clear_exceptions()
		lucid_mudra_ray.add_exception(lucid_player)
		var own_area := lucid_player.get_node_or_null("%InteractArea3D") as CollisionObject3D
		if is_instance_valid(own_area):
			lucid_mudra_ray.add_exception(own_area)
	lucid_mudra_ray.global_position = start
	lucid_mudra_ray.target_position = lucid_mudra_ray.to_local(start + direction * reach)
	lucid_mudra_ray.force_raycast_update()
	if lucid_mudra_ray.is_colliding():
		return start.distance_to(lucid_mudra_ray.get_collision_point())
	return reach

func _lucid_update_compact_hotbar(panel: Node3D) -> void:
	if not lucid_playing or not lucid_ui_hidden or not is_instance_valid(panel):
		if is_instance_valid(lucid_hotbar_quad):
			lucid_hotbar_quad.hide()
		_lucid_restore_hotbar_position()
		return
	if not is_instance_valid(lucid_hotbar_control):
		lucid_hotbar_control = get_tree().root.find_child("HotbarControl", true, false) as Control
	if not is_instance_valid(lucid_heart_control):
		lucid_heart_control = get_tree().root.find_child("HealthBulb", true, false) as Control
	if not is_instance_valid(lucid_hotbar_control):
		return
	var viewport := panel.get_node("Viewport") as SubViewport
	var texture_size := Vector2(viewport.size)
	var canvas := Rect2(Vector2.ZERO, texture_size)
	var hotbar := _lucid_control_rect(lucid_hotbar_control)
	var heart := _lucid_heart_rect()
	var bounds := hotbar.merge(heart) if heart.has_area() else hotbar
	if bounds.has_area() and not canvas.encloses(bounds):
		# Keep both HUD parts available in the source texture during UI layout changes.
		var shift := (texture_size - bounds.size) * 0.5 - bounds.position
		_lucid_move_hud_control(lucid_hotbar_control, shift)
		_lucid_move_hud_control(lucid_heart_control, shift)
		hotbar = _lucid_control_rect(lucid_hotbar_control)
		heart = _lucid_heart_rect()
		bounds = hotbar.merge(heart) if heart.has_area() else hotbar
	var rect := bounds.grow(2).intersection(canvas)
	if not rect.has_area() or not hotbar.has_area():
		if is_instance_valid(lucid_hotbar_quad):
			lucid_hotbar_quad.hide()
		return
	if not is_instance_valid(lucid_hotbar_quad):
		_lucid_create_hotbar_quad()
	if lucid_hotbar_quad.get_parent() != hmd:
		lucid_hotbar_quad.reparent(hmd, false)
	lucid_hotbar_material.set_shader_parameter("ui_texture", panel.viewport_texture)
	lucid_hotbar_material.set_shader_parameter("crop", _lucid_rect_uv(rect, texture_size))
	lucid_hotbar_material.set_shader_parameter("hotbar_rect", _lucid_rect_uv(hotbar.grow(1), texture_size))
	lucid_hotbar_material.set_shader_parameter("heart_rect", _lucid_rect_uv(heart.grow(1) if heart.has_area() else heart, texture_size))
	var world_scale := XRServer.world_scale
	var meters_per_pixel := 0.95 * world_scale / hotbar.size.x
	var mesh := lucid_hotbar_quad.mesh as QuadMesh
	var quad_size := rect.size * meters_per_pixel
	if not mesh.size.is_equal_approx(quad_size):
		mesh.size = quad_size
	var center_offset := (rect.get_center() - hotbar.get_center()) * meters_per_pixel
	lucid_hotbar_quad.position = Vector3(center_offset.x, -0.66 * world_scale - center_offset.y, -1.45 * world_scale)
	lucid_hotbar_quad.show()

func _lucid_create_hotbar_quad() -> void:
	lucid_hotbar_quad = MeshInstance3D.new()
	lucid_hotbar_quad.name = "LucidCompactHotbar"
	lucid_hotbar_quad.mesh = QuadMesh.new()
	lucid_hotbar_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lucid_hotbar_material = ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D ui_texture : source_color, filter_nearest, repeat_disable;
uniform vec4 crop;
uniform vec4 hotbar_rect;
uniform vec4 heart_rect;

bool inside_rect(vec2 uv, vec4 rect) {
	return all(greaterThanEqual(uv, rect.xy)) && all(lessThan(uv, rect.xy + rect.zw));
}

void fragment() {
	vec2 uv = crop.xy + UV * crop.zw;
	if (!inside_rect(uv, hotbar_rect) && !inside_rect(uv, heart_rect)) {
		discard;
	}
	vec4 pixel = texture(ui_texture, uv);
	ALBEDO = pixel.rgb;
	float brightness = max(max(pixel.r, pixel.g), pixel.b);
	ALPHA = pixel.a * mix(0.5, 1.0, smoothstep(0.025, 0.07, brightness));
}
"""
	lucid_hotbar_material.shader = shader
	lucid_hotbar_quad.material_override = lucid_hotbar_material
	hmd.add_child(lucid_hotbar_quad)


const LUCID_HUD_ORIGINAL_POSITION := &"lucid_original_hotbar_position"

func _lucid_control_rect(control: Control) -> Rect2:
	if not is_instance_valid(control):
		return Rect2()
	return control.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, control.size)

func _lucid_heart_rect() -> Rect2:
	if not is_instance_valid(lucid_heart_control):
		return Rect2()
	# The health display's root is a zero-sized anchor, so crop its children.
	var bounds := _lucid_control_rect(lucid_heart_control)
	for child in lucid_heart_control.find_children("*", "Control", true, false):
		var rect := _lucid_control_rect(child)
		if rect.has_area():
			bounds = bounds.merge(rect) if bounds.has_area() else rect
	return bounds

func _lucid_rect_uv(rect: Rect2, size: Vector2) -> Vector4:
	var origin := rect.position / size
	var extent := rect.size / size
	return Vector4(origin.x, origin.y, extent.x, extent.y)

func _lucid_move_hud_control(control: Control, shift: Vector2) -> void:
	if not is_instance_valid(control):
		return
	if not control.has_meta(LUCID_HUD_ORIGINAL_POSITION):
		control.set_meta(LUCID_HUD_ORIGINAL_POSITION, control.position)
	var parent_transform := control.get_global_transform_with_canvas() * control.get_transform().affine_inverse()
	control.position += parent_transform.affine_inverse().basis_xform(shift)

func _lucid_restore_hotbar_position() -> void:
	for control in [lucid_hotbar_control, lucid_heart_control]:
		if is_instance_valid(control) and control.has_meta(LUCID_HUD_ORIGINAL_POSITION):
			control.position = control.get_meta(LUCID_HUD_ORIGINAL_POSITION)
			control.remove_meta(LUCID_HUD_ORIGINAL_POSITION)


var lucid_routed_actions: Dictionary = {}

func lucid_route_right_trigger(value: float) -> bool:
	if not lucid_playing:
		return false
	var threshold := 0.38 if lucid_routed_actions.has(&"trigger") else 0.5
	var action := &"attack"
	if is_instance_valid(lucid_player) and not _lucid_has_projectile_item():
		if lucid_player.get("can_interact_with_block") == true or lucid_player.get("can_interact_using_item") == true:
			action = &"interact"
	_lucid_set_routed_action(&"trigger", value >= threshold and _lucid_right_hand_tracked(), action)
	return true

func lucid_route_right_grip(pressed: bool) -> bool:
	if not lucid_playing:
		_lucid_set_routed_action(&"grip", false, &"")
		return false
	var action := &"interact" if _lucid_has_projectile_item() else &"attack"
	_lucid_set_routed_action(&"grip", pressed and _lucid_right_hand_tracked(), action)
	return true

func _lucid_set_routed_action(source: StringName, pressed: bool, action: StringName) -> void:
	if pressed == lucid_routed_actions.has(source):
		return
	if pressed:
		if action not in lucid_routed_actions.values():
			Input.action_press(action)
		lucid_routed_actions[source] = action
	else:
		var released: StringName = lucid_routed_actions[source]
		lucid_routed_actions.erase(source)
		if released not in lucid_routed_actions.values():
			Input.action_release(released)
	if lucid_playing:
		_lucid_update_gameplay_aim()

var lucid_sky_plane: MeshInstance3D
var lucid_background_sky: Sky
var lucid_sky_material: ShaderMaterial
var lucid_sky_update_ms := 0

func _lucid_update_background_sky() -> void:
	if not is_instance_valid(hmd):
		return
	var world := hmd.get_world_3d()
	if world == null or world.environment == null:
		return
	var environment := world.environment
	_lucid_apply_volumetric_fog(environment)
	# Preserve native skies supplied by the game.
	if environment.background_mode == Environment.BG_SKY and environment.sky != null and environment.sky != lucid_background_sky:
		return
	if environment.background_mode not in [Environment.BG_CLEAR_COLOR, Environment.BG_COLOR, Environment.BG_SKY]:
		return
	if not lucid_playing and (not is_instance_valid(lucid_sky_plane) or not lucid_sky_plane.is_visible_in_tree()):
		return
	if lucid_background_sky == null:
		lucid_sky_material = ShaderMaterial.new()
		var shader := Shader.new()
		shader.code = """
shader_type sky;
uniform vec4 top_color : source_color = vec4(0.08, 0.36, 0.60, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.45, 0.63, 0.77, 1.0);
uniform sampler2D clouds : hint_default_black, repeat_enable, filter_linear;
uniform sampler2D coverage : hint_default_black, repeat_enable, filter_linear;
uniform sampler2D stars : hint_default_black, repeat_enable, filter_linear;

void sky() {
	float elevation = max(EYEDIR.y, 0.0);
	vec3 tint = mix(horizon_color.rgb, top_color.rgb, smoothstep(0.0, 0.85, elevation));
	tint = mix(tint, horizon_color.rgb * 0.42, smoothstep(0.0, 0.75, -EYEDIR.y));
	vec2 uv = EYEDIR.xz / max(0.12, 1.0 + EYEDIR.y) * 0.70 + vec2(0.45, 0.55);
	float cloud = texture(clouds, uv).r * (1.0 - texture(coverage, uv).r);
	float light = clamp(max(tint.r, max(tint.g, tint.b)), 0.0, 1.0);
	float band = smoothstep(0.02, 0.24, elevation);
	tint = mix(tint, mix(vec3(0.11), vec3(0.92), light), smoothstep(0.19, 0.69, cloud) * band * 0.56);
	tint += texture(stars, uv).rgb * (1.0 - smoothstep(0.07, 0.34, light)) * band * 0.60;
	COLOR = tint;
}
"""
		lucid_sky_material.shader = shader
		lucid_background_sky = Sky.new()
		lucid_background_sky.sky_material = lucid_sky_material
		lucid_background_sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
		lucid_background_sky.radiance_size = Sky.RADIANCE_SIZE_64
	var now := Time.get_ticks_msec()
	if is_instance_valid(lucid_sky_plane) and now >= lucid_sky_update_ms:
		lucid_sky_update_ms = now + 250
		var source := lucid_sky_plane.get_active_material(0) as ShaderMaterial
		if source != null:
			_lucid_copy_sky_parameter(source, &"sky_base_color", &"top_color")
			_lucid_copy_sky_parameter(source, &"sky_horizon_color", &"horizon_color")
			_lucid_copy_sky_parameter(source, &"cloud_texture", &"clouds")
			_lucid_copy_sky_parameter(source, &"cloud_coverage_texture", &"coverage")
			_lucid_copy_sky_parameter(source, &"star_texture", &"stars")
	if environment.sky != lucid_background_sky:
		environment.sky = lucid_background_sky
	if environment.background_mode != Environment.BG_SKY:
		environment.background_mode = Environment.BG_SKY

func _lucid_copy_sky_parameter(source: ShaderMaterial, source_name: StringName, target_name: StringName) -> void:
	var value: Variant = source.get_shader_parameter(source_name)
	if value != null and value != lucid_sky_material.get_shader_parameter(target_name):
		lucid_sky_material.set_shader_parameter(target_name, value)

var lucid_b_started_ms := -1
var lucid_b_sent_escape := false

func lucid_start_b_hold() -> void:
	if lucid_b_started_ms < 0:
		lucid_b_started_ms = Time.get_ticks_msec()
		lucid_b_sent_escape = false

func lucid_finish_b_hold(button_index: int) -> bool:
	if lucid_b_started_ms < 0:
		return false
	_lucid_check_b_hold()
	lucid_b_started_ms = -1
	if not lucid_b_sent_escape:
		_lucid_send_short_button(button_index)
	return true

func _lucid_check_b_hold() -> void:
	if lucid_b_started_ms < 0 or lucid_b_sent_escape or Time.get_ticks_msec() - lucid_b_started_ms < LUCID_UI_HOLD_MS:
		return
	lucid_b_sent_escape = true
	var key := InputEventKey.new()
	key.keycode = KEY_ESCAPE
	key.physical_keycode = KEY_ESCAPE
	key.pressed = true
	Input.parse_input_event(key)
	await get_tree().create_timer(0.06).timeout
	var release := InputEventKey.new()
	release.keycode = KEY_ESCAPE
	release.physical_keycode = KEY_ESCAPE
	Input.parse_input_event(release)

var lucid_held_prop_anchor: Node3D
var lucid_held_prop: MeshInstance3D
var lucid_held_prop_material: StandardMaterial3D
var lucid_held_prop_source: Node3D
var lucid_held_prop_item: Resource
var lucid_hidden_item_meshes: Dictionary = {}

func _lucid_update_held_prop() -> void:
	if not lucid_playing or not is_instance_valid(lucid_player) or not is_instance_valid(right_controller) or not right_controller.get_is_active():
		_lucid_clear_held_prop()
		return
	var held := lucid_player.get("held_item") as Node3D
	var item := held.get("item") as Resource if is_instance_valid(held) else null
	if item == null:
		_lucid_clear_held_prop()
		return
	if not is_instance_valid(lucid_held_prop) or lucid_held_prop_source != held or lucid_held_prop_item != item:
		_lucid_clear_held_prop()
		if not _lucid_set_held_prop(held, item):
			return
		lucid_held_prop_source = held
		lucid_held_prop_item = item
	var scale_factor := XRServer.world_scale
	lucid_held_prop_anchor.position = Vector3(0.01, -0.05, 0.01) * scale_factor
	lucid_held_prop_anchor.scale = Vector3.ONE * scale_factor
	lucid_held_prop_anchor.show()

func _lucid_set_held_prop(held: Node3D, item: Resource) -> bool:
	var native_cube := held.find_child("Cube", true, false) as MeshInstance3D
	var native_texture_mesh := held.find_child("TextureMesh", true, false) as MeshInstance3D
	var use_cube := is_instance_valid(native_cube) and native_cube.visible and native_cube.mesh != null
	var mesh := native_cube.mesh if use_cube else item.get("mesh") as Mesh
	var icon := item.get("icon") as Texture2D
	if not use_cube and icon == null:
		return false
	if mesh == null:
		var quad := QuadMesh.new()
		var size := Vector2(icon.get_size())
		if size.x < 1.0 or size.y < 1.0:
			return false
		quad.size = size / maxf(size.x, size.y)
		mesh = quad
	var bounds := mesh.get_aabb()
	var largest_axis := maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z))
	if largest_axis <= 0.0001:
		return false

	if not is_instance_valid(lucid_held_prop_anchor):
		lucid_held_prop_anchor = Node3D.new()
		lucid_held_prop_anchor.name = "LucidRightHeldItem"
		right_controller.add_child(lucid_held_prop_anchor)
		lucid_held_prop = MeshInstance3D.new()
		lucid_held_prop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lucid_held_prop_anchor.add_child(lucid_held_prop)
		lucid_held_prop_material = StandardMaterial3D.new()
		lucid_held_prop_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		lucid_held_prop_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		lucid_held_prop_material.alpha_scissor_threshold = 0.5
		lucid_held_prop_material.cull_mode = BaseMaterial3D.CULL_DISABLED

	lucid_held_prop.mesh = mesh
	var block_material := native_cube.get_active_material(0) if use_cube else null
	if block_material != null:
		lucid_held_prop.material_override = block_material
		var block_index: Variant = native_cube.get_instance_shader_parameter(&"index")
		if block_index != null:
			lucid_held_prop.set_instance_shader_parameter(&"index", block_index)
	else:
		lucid_held_prop_material.albedo_texture = icon
		lucid_held_prop.material_override = lucid_held_prop_material

	var item_size := 0.16 if use_cube else 0.24
	var yaw := deg_to_rad(25.0 if use_cube else 65.0)
	var basis := Basis(Vector3.UP, yaw).scaled(Vector3.ONE * (item_size / largest_axis))
	lucid_held_prop.transform = Transform3D(basis, -(basis * bounds.get_center()))
	for source in [native_cube, native_texture_mesh]:
		if is_instance_valid(source):
			lucid_hidden_item_meshes[source] = source.layers
			source.layers = 0
	return true

func _lucid_clear_held_prop() -> void:
	if is_instance_valid(lucid_held_prop_anchor) and lucid_held_prop_anchor.visible:
		lucid_held_prop_anchor.hide()
	for source in lucid_hidden_item_meshes:
		if is_instance_valid(source):
			source.layers = lucid_hidden_item_meshes[source]
	lucid_hidden_item_meshes.clear()
	lucid_held_prop_source = null
	lucid_held_prop_item = null

const LUCID_VOLUMETRIC_FOG_MULTIPLIER := 0.5
var lucid_fog_environment: Environment
var lucid_unscaled_fog_density := 0.0
var lucid_native_volumetric_fog_enabled := false

func _lucid_apply_volumetric_fog(environment: Environment) -> void:
	if environment == lucid_fog_environment:
		return
	lucid_fog_environment = environment
	lucid_unscaled_fog_density = environment.volumetric_fog_density
	lucid_native_volumetric_fog_enabled = environment.volumetric_fog_enabled
	environment.volumetric_fog_enabled = true
	environment.volumetric_fog_density = lucid_unscaled_fog_density * LUCID_VOLUMETRIC_FOG_MULTIPLIER

func _lucid_restore_volumetric_fog() -> void:
	if lucid_fog_environment == null:
		return
	# The game animates its previous density. Feed that animation the full value.
	if is_equal_approx(lucid_fog_environment.volumetric_fog_density, lucid_unscaled_fog_density * LUCID_VOLUMETRIC_FOG_MULTIPLIER):
		lucid_fog_environment.volumetric_fog_density = lucid_unscaled_fog_density
	lucid_fog_environment.volumetric_fog_enabled = lucid_native_volumetric_fog_enabled
	lucid_fog_environment = null

func _exit_tree() -> void:
	_lucid_restore_volumetric_fog()

const LUCID_MINING_PULSE_INTERVAL_MS := 120
var lucid_break_blocks: Node
var lucid_next_mining_pulse_ms := 0
var lucid_attack_was_pressed := false
var lucid_fire_was_pressed := false

func _lucid_update_combat_haptics() -> void:
	if not lucid_playing or not is_instance_valid(right_controller) or not right_controller.get_is_active():
		lucid_next_mining_pulse_ms = 0
		lucid_attack_was_pressed = false
		lucid_fire_was_pressed = false
		return
	var mining: bool = is_instance_valid(lucid_break_blocks) and lucid_break_blocks.get("breaking") == true
	var attacking := Input.is_action_pressed(&"attack")
	var firing := Input.is_action_pressed(&"interact") and _lucid_has_projectile_item()
	var pulse := _lucid_sample_combat_pulse(Time.get_ticks_msec(), mining, attacking, firing)
	if pulse.x > 0.0:
		right_controller.trigger_haptic_pulse(&"haptic", 0.0, pulse.x, pulse.y, 0.0)

func _lucid_sample_combat_pulse(now: int, mining: bool, attacking: bool, firing: bool) -> Vector2:
	var attack_started := attacking and not lucid_attack_was_pressed
	var fire_started := firing and not lucid_fire_was_pressed
	lucid_attack_was_pressed = attacking
	lucid_fire_was_pressed = firing
	if mining and now >= lucid_next_mining_pulse_ms:
		lucid_next_mining_pulse_ms = now + LUCID_MINING_PULSE_INTERVAL_MS
		return Vector2(0.28, 0.035)
	if attack_started or fire_started:
		lucid_next_mining_pulse_ms = now + LUCID_MINING_PULSE_INTERVAL_MS
		return Vector2(0.48, 0.06)
	return Vector2.ZERO

const LUCID_INVENTORY_DRAG_DISTANCE := 5.0
var lucid_inventory_slots: Script
var lucid_inventory_cursor_item: Control
var lucid_inventory_picked_item: Control
var lucid_inventory_press_at := Vector2.ZERO

func _lucid_set_inventory_pointer(body: Node) -> void:
	var inventory_open: bool = _lucid_is_game_menu_open() and lucid_game_menu.has_method("is_inventory_open") and lucid_game_menu.call("is_inventory_open")
	if inventory_open and lucid_inventory_slots == null:
		lucid_inventory_slots = load("res://main/ui/menu/game_menu/inventory_widget/inventory_slot/inventory_slot.gd") as Script
	body.inventory_drag_adapter = self if inventory_open and lucid_inventory_slots != null else null
	if body.inventory_drag_adapter == null:
		lucid_inventory_picked_item = null
		_lucid_set_inventory_cursor_item(null)

func lucid_inventory_held_item() -> Control:
	if lucid_inventory_slots == null:
		return null
	var item := lucid_inventory_slots.get("held_item") as Control
	return item if is_instance_valid(item) and not item.is_queued_for_deletion() else null

func lucid_inventory_pointer_down(at: Vector2, already_holding: bool) -> void:
	lucid_inventory_picked_item = lucid_inventory_held_item() if not already_holding else null
	lucid_inventory_press_at = at
	lucid_inventory_pointer_move(at)

func lucid_inventory_pointer_move(at: Vector2) -> void:
	_lucid_set_inventory_cursor_item(lucid_inventory_held_item())
	if is_instance_valid(lucid_inventory_cursor_item):
		var offset: Vector2 = lucid_inventory_cursor_item.get("follow_mouse_offset")
		var canvas_point := lucid_inventory_cursor_item.get_canvas_transform().affine_inverse() * at
		lucid_inventory_cursor_item.global_position = canvas_point + offset

func lucid_inventory_pointer_up(at: Vector2) -> void:
	lucid_inventory_pointer_move(at)
	var item := lucid_inventory_picked_item
	lucid_inventory_picked_item = null
	if not is_instance_valid(item) or item != lucid_inventory_held_item() or at.distance_to(lucid_inventory_press_at) < LUCID_INVENTORY_DRAG_DISTANCE:
		return
	var slot := lucid_inventory_slots.get("hovered_slot") as Control
	if is_instance_valid(slot) and slot.is_visible_in_tree() and slot.get("can_accept") and not slot.get("locked") and not slot.get("unavailable"):
		lucid_inventory_slots.call("drop", slot)
		_lucid_set_inventory_cursor_item(lucid_inventory_held_item())

func _lucid_set_inventory_cursor_item(item: Control) -> void:
	if lucid_inventory_cursor_item == item:
		return
	if is_instance_valid(lucid_inventory_cursor_item) and not lucid_inventory_cursor_item.is_queued_for_deletion():
		lucid_inventory_cursor_item.set_process(true)
	lucid_inventory_cursor_item = item
	if is_instance_valid(item):
		# Keep the game's follow_mouse flag and offset. Only replace its update source.
		item.set_process(false)


func _lucid_update_hand_visibility() -> void:
	var item_visible := is_instance_valid(lucid_held_prop_anchor) and lucid_held_prop_anchor.visible
	var holding_item := is_instance_valid(lucid_player) and is_instance_valid(lucid_player.get("held_item"))
	var show_hands: bool = xr_scene.show_xr_hands and not item_visible and not (lucid_hand_sprite_visible and holding_item)
	if is_instance_valid(xr_scene.xr_left_hand):
		xr_scene.xr_left_hand.visible = show_hands and not lucid_left_hand_sprite_visible
	if is_instance_valid(xr_scene.xr_right_hand):
		xr_scene.xr_right_hand.visible = show_hands and not lucid_hand_sprite_visible

var lucid_native_hand: Node2D
var lucid_hand_sprite: Node3D
var lucid_hand_sprite_visible := false
var lucid_left_hand_sprite_visible := false

func _lucid_update_vr_item_display() -> void:
	lucid_hand_sprite_visible = _lucid_update_native_hand_sprite()
	lucid_left_hand_sprite_visible = lucid_hand_sprite_visible and lucid_hand_sprite.left_hand.visible
	if lucid_hand_sprite_visible:
		_lucid_clear_held_prop()
	else:
		_lucid_update_held_prop()
	_lucid_update_hand_visibility()

func _lucid_update_native_hand_sprite() -> bool:
	if not lucid_playing or not is_instance_valid(lucid_player) or not lucid_player.is_node_ready() or lucid_player.get("disabled") == true or not is_instance_valid(right_controller) or not right_controller.get_has_tracking_data():
		if is_instance_valid(lucid_hand_sprite):
			lucid_hand_sprite.hide_hand()
		return false
	if not is_instance_valid(lucid_native_hand):
		lucid_native_hand = lucid_player.get_node_or_null("%PlayerHand") as Node2D
		if not is_instance_valid(lucid_native_hand):
			lucid_native_hand = lucid_player.find_child("PlayerHand", true, false) as Node2D
	if not is_instance_valid(lucid_native_hand):
		if is_instance_valid(lucid_hand_sprite):
			lucid_hand_sprite.hide_hand()
		return false
	var variant := lucid_native_hand.get("current_hand") as Node2D
	if not is_instance_valid(lucid_hand_sprite):
		var script := load("res://xr_injector/custom_scripts/lucid_hand_sprite.gd") as Script
		if script == null:
			return false
		lucid_hand_sprite = script.new()
		lucid_hand_sprite.name = "LucidAnimatedHand"
		right_controller.add_child(lucid_hand_sprite)
	return lucid_hand_sprite.update_hand(lucid_native_hand, variant, hmd, left_controller)

const LUCID_FRACTAL_SHADER_PATHS := [
	"res://main/fractal/shader/block_fractal.gdshader",
	"res://main/fractal/shader/simple_fractal.gdshader",
	"res://main/fractal/shader/shape_modulus_fractal.gdshader",
]
const LUCID_FRACTAL_MONO_TRANSFORM := "ray_dir = normalize(inverse(MODEL_MATRIX) * vec4(ray_dir, 0.0)).xyz;"
const LUCID_FRACTAL_STEREO_TRANSFORM := """
	// Forward+ supplies the ray from this eye in VIEW and its displacement in EYE_OFFSET.
	if (dot(EYE_OFFSET, EYE_OFFSET) > 0.0) {
		ray_pos += (INV_VIEW_MATRIX * vec4(EYE_OFFSET, 0.0)).xyz;
		ray_dir = (INV_VIEW_MATRIX * vec4(-VIEW, 0.0)).xyz;
	}
	"""

var lucid_fractal_shaders: Array[Shader] = []

func _lucid_patch_fractal_stereo() -> void:
	for path in LUCID_FRACTAL_SHADER_PATHS:
		if not ResourceLoader.exists(path, "Shader"):
			continue
		var shader := load(path) as Shader
		if shader != null:
			var code := shader.code
			var origin := code.find("vec3 ray_pos = -CAMERA_POSITION_WORLD;")
			if origin == -1 or code.contains(LUCID_FRACTAL_STEREO_TRANSFORM.strip_edges()):
				continue
			var transform_at := code.find(LUCID_FRACTAL_MONO_TRANSFORM, origin)
			if transform_at >= origin and transform_at - origin < 600:
				# Patch the shared shader in memory so scene materials keep their settings.
				shader.code = code.insert(transform_at, LUCID_FRACTAL_STEREO_TRANSFORM)
				lucid_fractal_shaders.append(shader)
