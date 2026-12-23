@abstract
class_name SaveableItem extends Item

func get_save_state() -> Dictionary[StringName, Variant]:
	var state: Dictionary[StringName, Variant] = {}
	for prop: StringName in _get_saved_properties():
		if not prop in self:
			push_error("Property %s does not exist on item %s" % [prop, get_identifier()])
			continue
		state[prop] = get(prop)
	return state

func apply_save_state(world: WorldData) -> void:
	if world == null or world.item_states == null or not world.item_states.has(get_identifier()):
		return
	
	var state: Dictionary[StringName, Variant] = world.item_states[get_identifier()]
	for prop: StringName in state.keys():
		if not prop in self:
			push_warning("Tried to restore property %s which does not exist" % prop)
			continue
		set(prop, state[prop])

@abstract func _get_saved_properties() -> Array[StringName]
