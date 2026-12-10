extends Node

const CUBE_SCENE := "res://main/world/living_block/kid_cube/kid_cube.tscn"
const BURST := &"burst"
const START_METRES := 2.5
const END_METRES := 0.28
const WALL_SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D picture : source_color, filter_linear, repeat_disable;
uniform vec2 uv_scale = vec2(1.0);
uniform float opacity = 1.0;
void fragment() {
	vec4 art = texture(picture, (UV - vec2(0.5)) * uv_scale + vec2(0.5));
	ALBEDO = art.rgb * art.a;
	ALPHA = opacity;
}
"""

var viewer: XRCamera3D
var _player: AnimationPlayer
var _picture: TextureRect
var _wall: MeshInstance3D
var _material: ShaderMaterial
var _quad: QuadMesh
var _end_scale := 1.0
var _original_layers: Dictionary = {}

func _ready() -> void:
	process_priority = 100
	get_tree().node_added.connect(_on_node_added)
	for node in get_tree().root.find_children("*", "Node3D", true, false):
		if node.scene_file_path == CUBE_SCENE:
			_attach_cube(node.get_instance_id())
	set_process(false)

func _on_node_added(node: Node) -> void:
	if node.scene_file_path == CUBE_SCENE:
		_attach_cube.call_deferred(node.get_instance_id())

func _attach_cube(instance_id: int) -> void:
	var cube := instance_from_id(instance_id) as Node3D
	if not is_instance_valid(cube) or not cube.is_inside_tree():
		return
	var player := cube.get_node_or_null("CanvasLayer/AnimationPlayer") as AnimationPlayer
	var picture := cube.get_node_or_null("CanvasLayer/Picture") as TextureRect
	if player == null or picture == null or not player.has_animation(BURST):
		return
	var callback := _on_burst.bind(player, picture)
	if player.animation_started.is_connected(callback):
		return
	var picture_id := picture.get_instance_id()
	_original_layers[picture_id] = picture.visibility_layer
	picture.visibility_layer = 0
	picture.tree_exiting.connect(_restore_picture.bind(picture_id), CONNECT_ONE_SHOT)
	player.animation_started.connect(callback)
	if player.current_animation == BURST and player.is_playing():
		_on_burst(BURST, player, picture)

func _restore_picture(picture_id: int) -> void:
	if not _original_layers.has(picture_id):
		return
	var picture := instance_from_id(picture_id) as TextureRect
	if is_instance_valid(picture) and picture.visibility_layer == 0:
		picture.visibility_layer = _original_layers[picture_id]
	_original_layers.erase(picture_id)

func _on_burst(animation: StringName, player: AnimationPlayer, picture: TextureRect) -> void:
	if animation != BURST or not is_instance_valid(viewer):
		return
	_player = player
	_picture = picture
	var clip := player.get_animation(BURST)
	var track := clip.find_track(NodePath("Picture:scale"), Animation.TYPE_VALUE)
	_end_scale = 1.0
	if track >= 0 and clip.track_get_key_count(track) > 0:
		var final_scale: Vector2 = clip.track_get_key_value(track, clip.track_get_key_count(track) - 1)
		_end_scale = maxf(absf(final_scale.x), 0.001)
	if not is_instance_valid(_wall):
		_create_wall()
	set_process(true)

func _process(_delta: float) -> void:
	if not is_instance_valid(viewer) or not is_instance_valid(_player) or not is_instance_valid(_picture) or not _player.is_playing() or _player.current_animation != BURST:
		_hide_wall()
		return
	var texture := _picture.texture
	if texture == null:
		_wall.hide()
		return
	var world_scale := XRServer.world_scale
	var near := maxf(viewer.near, 0.001)
	var end_distance := maxf(END_METRES * world_scale, near * 1.5)
	var start_distance := maxf(START_METRES * world_scale, end_distance * 2.0)
	var zoom_progress := clampf(absf(_picture.scale.x) / _end_scale, 0.0, 1.0)
	var distance := start_distance / lerpf(1.0, start_distance / end_distance, zoom_progress)
	_wall.position.z = -distance

	# Fill both eyes even with asymmetric projections and late head tracking.
	var projection := viewer.get_camera_projection()
	var tangent := projection.get_viewport_half_extents() / maxf(projection.get_z_near(), near)
	var extents := Vector2(maxf(tangent.x * 1.2, 1.7), maxf(tangent.y * 1.2, 1.55))
	_quad.size = 2.0 * extents * start_distance
	var wall_aspect := _quad.size.aspect()
	var image_aspect := float(texture.get_width()) / maxf(float(texture.get_height()), 1.0)
	var uv_scale := Vector2(minf(wall_aspect / image_aspect, 1.0), minf(image_aspect / wall_aspect, 1.0))
	_material.set_shader_parameter(&"picture", texture)
	_material.set_shader_parameter(&"uv_scale", uv_scale)
	_material.set_shader_parameter(&"opacity", _picture.modulate.a * _picture.self_modulate.a)
	_wall.show()

func _create_wall() -> void:
	_wall = MeshInstance3D.new()
	_wall.name = "LucidHopeCubeWall"
	_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_quad = QuadMesh.new()
	_wall.mesh = _quad
	var shader := Shader.new()
	shader.code = WALL_SHADER
	_material = ShaderMaterial.new()
	_material.shader = shader
	_material.render_priority = Material.RENDER_PRIORITY_MAX
	_wall.material_override = _material
	_wall.hide()
	viewer.add_child(_wall)

func _hide_wall() -> void:
	if is_instance_valid(_wall):
		_wall.hide()
	_player = null
	_picture = null
	set_process(false)

func _exit_tree() -> void:
	for picture_id in _original_layers.keys():
		_restore_picture(picture_id)
	if is_instance_valid(_wall):
		_wall.hide()
		_wall.queue_free()
