extends Node3D

const TARGET_SIZE := Vector2i(384, 384)
const INSTANCE_PARAMETERS = [&"use_hsv", &"hsv_center", &"hsv_range", &"rgb_center", &"rgb_range", &"modulate"]

var canvas: SubViewport
var sprites_root: Node2D
var quad: MeshInstance3D
var source_hand: Node2D
var source_variant: Node2D
var source_alpha := 1.0
var source_sprites: Array[Sprite2D] = []
var mirrored_sprites: Array[Sprite2D] = []

func update_hand(native_hand: Node2D, variant: Node2D) -> bool:
	if not is_instance_valid(native_hand) or not is_instance_valid(variant) or not variant.is_visible_in_tree():
		hide_hand()
		return false
	if source_hand != native_hand or source_variant != variant:
		hide_hand()
		if not is_instance_valid(canvas):
			_setup_canvas()
		if not _bind_variant(native_hand, variant):
			return false
		source_hand = native_hand
		source_variant = variant
		source_alpha = native_hand.modulate.a
	var hand_inverse := native_hand.global_transform.affine_inverse()
	var any_visible := false
	for i in source_sprites.size():
		var source := source_sprites[i]
		var sprite := mirrored_sprites[i]
		if not is_instance_valid(source):
			sprite.hide()
			continue
		_copy_sprite(source, sprite, hand_inverse)
		any_visible = any_visible or sprite.visible
	if not any_visible:
		hide_hand()
		return false
	if native_hand.modulate.a != 0.0:
		source_alpha = native_hand.modulate.a
		native_hand.modulate.a = 0.0
	canvas.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var scale_factor := XRServer.world_scale
	position = Vector3(0.015, -0.04, -0.075) * scale_factor
	scale = Vector3.ONE * scale_factor
	show()
	return true

func hide_hand() -> void:
	hide()
	if is_instance_valid(canvas):
		canvas.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(source_hand) and source_hand.modulate.a == 0.0:
		source_hand.modulate.a = source_alpha

func _exit_tree() -> void:
	hide_hand()

func _setup_canvas() -> void:
	canvas = SubViewport.new()
	canvas.size = TARGET_SIZE
	canvas.disable_3d = true
	canvas.transparent_bg = true
	canvas.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	add_child(canvas)
	sprites_root = Node2D.new()
	canvas.add_child(sprites_root)
	quad = MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.39, 0.39)
	quad.mesh = mesh
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.albedo_texture = canvas.get_texture()
	quad.material_override = material
	add_child(quad)

func _bind_variant(native_hand: Node2D, variant: Node2D) -> bool:
	for sprite in mirrored_sprites:
		sprite.hide()
		sprite.queue_free()
	source_sprites.clear()
	mirrored_sprites.clear()
	var native_inverse := native_hand.global_transform.affine_inverse()
	var bounds := Rect2()
	for node in variant.find_children("*", "Sprite2D", true, false):
		var sprite := node as Sprite2D
		if sprite == null or sprite.texture == null:
			continue
		var rect := (native_inverse * sprite.global_transform) * sprite.get_rect()
		if rect.has_area():
			bounds = bounds.merge(rect) if bounds.has_area() else rect
		source_sprites.append(sprite)
		var mirror := Sprite2D.new()
		sprites_root.add_child(mirror)
		mirrored_sprites.append(mirror)
	if not bounds.has_area():
		return false
	# Normalize once per item variant. Moving frames keep their authored offsets and scale.
	var fit := 0.78 * float(TARGET_SIZE.x) / maxf(bounds.size.x, bounds.size.y)
	sprites_root.scale = Vector2.ONE * fit
	sprites_root.position = Vector2(TARGET_SIZE) * 0.5 - bounds.get_center() * fit
	return true

func _copy_sprite(source: Sprite2D, mirror: Sprite2D, native_inverse: Transform2D) -> void:
	mirror.transform = native_inverse * source.global_transform
	mirror.visible = source.is_visible_in_tree()
	mirror.texture = source.texture
	mirror.hframes = source.hframes
	mirror.vframes = source.vframes
	mirror.frame = source.frame
	mirror.centered = source.centered
	mirror.offset = source.offset
	mirror.flip_h = source.flip_h
	mirror.flip_v = source.flip_v
	mirror.region_enabled = source.region_enabled
	mirror.region_rect = source.region_rect
	mirror.region_filter_clip_enabled = source.region_filter_clip_enabled
	mirror.z_index = source.z_index
	mirror.modulate = source.modulate
	mirror.self_modulate = source.self_modulate
	mirror.material = source.material
	if source.material is ShaderMaterial:
		for parameter in INSTANCE_PARAMETERS:
			var value: Variant = source.get_instance_shader_parameter(parameter)
			if value != null:
				mirror.set_instance_shader_parameter(parameter, value)
