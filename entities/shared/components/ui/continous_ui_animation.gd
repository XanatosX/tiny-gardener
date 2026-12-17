@tool
class_name ContinuousUiAnimation extends Node

const offset_properties: Array[String] = [
	"scale",
	"position",
	"rotation"
]

@export var start_animated: bool = false
@export var controlled_node: Control
@export_group("Options")
@export var animation_setup: ContinuousAnimateData

var _animation_target: Dictionary[String, Variant]
var _animation_default: Dictionary[String, Variant]
var _animation_tween: Tween
var _kill_tween: Tween

func _ready() -> void:
	assert(controlled_node != null, "Missing controlled node")
	assert(animation_setup != null, "Missing animation setup")
	controlled_node.offset_transform_enabled = true
	_bake_default_data()
	_bake_target_data()
	change_enable_state(start_animated)

func _bake_default_data() -> void:
	for property: String in animation_setup.properties:
		property = _get_offset_transform_property_name(property)
		var value: Variant = controlled_node.get(property)
		if value == null:
			push_warning("Controlled node %s has no property named %s" % [controlled_node.name, property])
			continue
		_animation_default.set(property, value)

func _bake_target_data() -> void:
	for property: String in animation_setup.properties:
		var value: Variant = animation_setup.get(property)
		if value == null:
			push_warning("animation setup %s has no property named %s" % [animation_setup.resource_path, property])
			continue
		property = _get_offset_transform_property_name(property)
		var base_line: Variant = _animation_default.get(property)
		_animation_target.set(property, base_line + value)

func _enter_tree() -> void:
	if not Engine.is_editor_hint():
		return
	controlled_node = get_parent()

func change_enable_state(new_state: bool) -> void:
	if new_state:
		start_animation()
		return
	stop_animation()

func start_animation() -> void:
	_create_animation()
	pass

func stop_animation() -> void:
	if _animation_tween != null:
		_animation_tween.stop()
		_animation_tween.kill()
		_animation_tween = null
		if _kill_tween != null:
			return
		_kill_tween = get_tree().create_tween()
		for property: String in _animation_default.keys():
			if not _animation_target.has(property) or _property_identically(property):
				continue
			_kill_tween.tween_property(controlled_node, property, _animation_default[property], animation_setup.animation_time) \
						    .set_ease(animation_setup.easing) \
						    .set_trans(animation_setup.transition)
		_kill_tween.play()

func _create_animation() -> void:
	if _animation_tween != null:
		return
	if controlled_node == null or controlled_node.is_queued_for_deletion():
		return
	if _kill_tween != null:
		_kill_tween.kill()
		_kill_tween = null
	var properties: Array[String] = _animation_default.keys()
	_animation_tween = get_tree().create_tween()

	_animation_tween.set_loops()
	_animation_tween.set_parallel(animation_setup.parallel)
	for property: String in properties:
		if not _animation_target.has(property) or _property_identically(property):
			continue
		_animation_tween.tween_property(controlled_node, property, _animation_target[property], animation_setup.animation_time) \
						.set_ease(animation_setup.easing) \
						.set_trans(animation_setup.transition)
	
	if animation_setup.parallel:
		_animation_tween.chain()
	else:
		properties.reverse()
	for property: String in properties:
		_animation_tween.tween_property(
			controlled_node,
			property,
			_animation_default[property],
			animation_setup.animation_time
		).set_ease(animation_setup.easing) \
		 .set_trans(animation_setup.transition)
	
	_animation_tween.play()


func _property_identically(property: String) -> bool:
	if not _animation_target.has(property) or not _animation_default.has(property):
		return true
	if _animation_target[property] == _animation_default[property]:
		return true
	return false

func _get_offset_transform_property_name(property: String) -> String:
	if not offset_properties.has(property):
		return property
	return "offset_transform_%s" % property
		
func _exit_tree() -> void:
	if _animation_tween != null:
		_animation_tween.kill()
	if _kill_tween != null:
		_kill_tween.kill()