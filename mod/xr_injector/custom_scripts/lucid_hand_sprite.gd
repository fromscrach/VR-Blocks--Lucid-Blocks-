extends Node3D

const HAND_OFFSET := Vector3(0.015, -0.04, -0.075)
const HAND_WIDTH := 0.30
const MIRROR_X := Transform3D(Basis(Vector3.LEFT, Vector3.UP, Vector3.BACK), Vector3.ZERO)

var source_hand: Node2D
var source_variant: Node2D
var source_layer := 0
var sprite_center := Vector2.ZERO
var pixel_size := 0.0
var source_sprites: Array[Sprite2D] = []
var right_sprites: Array[Sprite3D] = []
var left_sprites: Array[Sprite3D] = []
var left_hand: Node3D

func update_hand(native_hand: Node2D, variant: Node2D, viewer: Camera3D, left_controller: XRController3D) -> bool:
	if not is_instance_valid(native_hand) or not is_instance_valid(variant) or not variant.is_visible_in_tree() or not is_instance_valid(viewer):
		hide_hand()
		return false
	if native_hand.global_transform.determinant() == 0.0:
		hide_hand()
		return false
	var hand_inverse := native_hand.global_transform.affine_inverse()
	if source_hand != native_hand or source_variant != variant:
		hide_hand()
		source_hand = native_hand
		source_variant = variant
		_bind_variant(variant, hand_inverse)
	if pixel_size <= 0.0:
		return false

	var show_left := is_instance_valid(left_controller) and left_controller.get_has_tracking_data()
	var any_visible := false
	for i in source_sprites.size():
		var source := source_sprites[i]
		var right := right_sprites[i]
		var left := left_sprites[i]
		var sprite_visible := is_instance_valid(source) and source.is_visible_in_tree() and source.texture != null
		right.visible = sprite_visible
		left.visible = sprite_visible and show_left
		if not sprite_visible:
			continue
		any_visible = true
		_copy_sprite(source, right, hand_inverse, i)
		if show_left:
			_copy_sprite(source, left, hand_inverse, i)
			left.transform = MIRROR_X * right.transform
	if not any_visible:
		hide_hand()
		return false

	if native_hand.visibility_layer != 0:
		source_layer = native_hand.visibility_layer
		native_hand.visibility_layer = 0
	var world_scale := XRServer.world_scale
	var hand_basis := viewer.global_basis.orthonormalized().scaled(Vector3.ONE * world_scale)
	position = HAND_OFFSET * world_scale
	global_basis = hand_basis
	left_hand.visible = show_left
	if show_left:
		var left_offset := Vector3(-HAND_OFFSET.x, HAND_OFFSET.y, HAND_OFFSET.z) * world_scale
		left_hand.global_transform = Transform3D(hand_basis, left_controller.to_global(left_offset))
	show()
	return true

func hide_hand() -> void:
	hide()
	if is_instance_valid(left_hand):
		left_hand.hide()
	if is_instance_valid(source_hand) and source_layer != 0 and source_hand.visibility_layer == 0:
		source_hand.visibility_layer = source_layer
	source_layer = 0

func _exit_tree() -> void:
	hide_hand()

func _bind_variant(variant: Node2D, hand_inverse: Transform2D) -> void:
	for sprite in right_sprites + left_sprites:
		sprite.hide()
		sprite.queue_free()
	source_sprites.clear()
	right_sprites.clear()
	left_sprites.clear()
	if not is_instance_valid(left_hand):
		left_hand = Node3D.new()
		left_hand.name = "LucidLeftAnimatedHand"
		left_hand.top_level = true
		add_child(left_hand)

	var bounds := Rect2()
	for node in variant.find_children("*", "Sprite2D", true, false):
		var source := node as Sprite2D
		if source.texture == null:
			continue
		var rect := (hand_inverse * source.global_transform) * source.get_rect()
		if not rect.has_area():
			continue
		bounds = bounds.merge(rect) if bounds.has_area() else rect
		source_sprites.append(source)
		right_sprites.append(_add_sprite(self))
		left_sprites.append(_add_sprite(left_hand))
	sprite_center = bounds.get_center()
	pixel_size = HAND_WIDTH / maxf(bounds.size.x, bounds.size.y) if bounds.has_area() else 0.0

func _add_sprite(parent: Node3D) -> Sprite3D:
	var sprite := Sprite3D.new()
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(sprite)
	return sprite

func _copy_sprite(source: Sprite2D, sprite: Sprite3D, hand_inverse: Transform2D, layer_index: int) -> void:
	var pose := hand_inverse * source.global_transform
	var center_offset := (pose.origin - sprite_center) * pixel_size
	# Sprite2D coordinates grow downward. Sprite3D coordinates grow upward.
	var basis := Basis(Vector3(pose.x.x, -pose.x.y, 0.0), Vector3(-pose.y.x, pose.y.y, 0.0), Vector3.BACK)
	sprite.transform = Transform3D(basis, Vector3(center_offset.x, -center_offset.y, float(layer_index) * 0.00001))
	sprite.pixel_size = pixel_size
	sprite.texture = source.texture
	sprite.hframes = source.hframes
	sprite.vframes = source.vframes
	sprite.frame = source.frame
	sprite.centered = source.centered
	sprite.offset = Vector2(source.offset.x, -source.offset.y)
	sprite.flip_h = source.flip_h
	sprite.flip_v = source.flip_v
	sprite.region_enabled = source.region_enabled
	sprite.region_rect = source.region_rect
	sprite.render_priority = clampi(source.z_index, -128, 127)
	sprite.modulate = source_hand.modulate * source.modulate * source.self_modulate
