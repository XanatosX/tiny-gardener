class_name UiHandbook extends MarginContainer

signal open_entry(key: String)
signal data_has_changed()
signal search_requested(request: HandbookSearchRequest)

@export var handbook_system: HandbookSystem
@export var unlock_bridge: UnlockBridge

func _ready() -> void:
	assert(handbook_system != null, "Missing handbook service")
	visible = false
	
func _process(_delta: float) -> void:
	if not visible and Input.is_action_just_pressed("help"):
		show()

func open_specific_handbook_entry(key: String) -> void:
	if not visible:
		show()
	open_entry.emit(key)

func data_changed() -> void:
	data_has_changed.emit()

func get_unlock_bridge() -> UnlockBridge:
	return unlock_bridge

func get_handbook_system() -> HandbookSystem:
	return handbook_system

func search_entry(request: HandbookSearchRequest) -> void:
	if request == null:
		return
	search_requested.emit(request)