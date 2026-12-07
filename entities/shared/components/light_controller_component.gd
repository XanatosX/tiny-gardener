class_name LightControllerComponent extends Component

@export_group("Components")
@export var state_component: StateToggleComponent
@export var light_component: LightComponent

@export_group("Behavior")
@export var light_condition: LightCondition
@export var light_transition: LightTransition
@export var light_effect: LightEffect

var transition_state: TransitionState = null
var base_multiplier: float = 1.0

func _ready() -> void:
	assert(state_component != null, "Missing state component")
	assert(light_component != null, "Missing light component")
	if light_condition != null:
		light_transition = light_transition.duplicate_deep()
		assert(light_transition != null, "Missing light transition")
	if light_effect != null:
		light_effect = light_effect.duplicate_deep()
