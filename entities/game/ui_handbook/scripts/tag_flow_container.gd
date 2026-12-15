class_name TagFlowContainer extends HFlowContainer

@export var tag_template: PackedScene

func _ready() -> void:
	assert(tag_template != null, "Missing tag template")

func set_tags(tags: Array[Tag]) -> void:
	tags.sort_custom(_sort_tags)
	_clear()
	for tag: Tag in tags:
		if not tag.show_in_handbook:
			continue
		var instance: UiTag = tag_template.instantiate() as UiTag
		if instance == null:
			push_error("Template is not a UiTag!")
			return
		instance.tag = tag
		add_child(instance)

func _clear() -> void:
	for child: Node in get_children():
		child.queue_free()

func _sort_tags(a: Tag, b: Tag) -> bool:
	if a.order_priority == b.order_priority:
		return a.id < b.id
	return a.order_priority < b.order_priority