@abstract
class_name TransitionComponent extends Component

@export var transition: Transition

func _ready() -> void:
	assert(transition != null, "Missing transition")
	transition.progress_changed.connect(_on_progress_changed)

func _on_progress_changed(progress: float) -> void:
	_apply(progress)

@abstract
func _apply(progress: float) -> void