@abstract
class_name SaveableComponent extends Component

var _save_owner: SaveableComponent = null

@abstract
func get_unique_identifier() -> StringName

@abstract
func _get_saved_properties() -> Array[StringName]

func _ready() -> void:
	if not SaveGameService.has_save():
		push_error("Missing world, something is wrong!")
		return
	var world: WorldData = SaveGameService.get_save()
	_restore_self_state(world)

func _restore_self_state(world_data: WorldData) -> void:
	if world_data == null:
		push_error("Missing game data, something is wrong!")
		return
	if world_data.component_states.has(get_unique_identifier()):
		apply_save_state(world_data.component_states[get_unique_identifier()])

func claim_save_ownership(component: SaveableComponent) -> void:
	if component._save_owner != null:
		push_error("Component '%s' is already claimed by '%s'" % [
			component.name, component._save_owner.name])
		return
	component._save_owner = self

func is_saved_by_entity_walker() -> bool:
	return _save_owner == null

func get_save_state() -> Dictionary[StringName, Variant]:
	var state: Dictionary[StringName, Variant] = {}
	for prop: StringName in _get_saved_properties():
		if not prop in self:
			push_error("Property '%s' does not exist on %s" % [prop, name])
			continue
		state[prop] = get(prop)
	return state

func apply_save_state(state: Dictionary) -> void:
	if state.is_empty():
		return
	for prop: StringName in _get_saved_properties():
		if not state.has(prop):
			push_warning("Tried to restore property %s, but it does not exist" % prop)
			continue
		if state.has(prop):
			set(prop, state[prop])
	state_changed.emit()