class_name DialogSystem extends System

@export var dialog_ui: UiSpeakBubble

signal dialog_done(dialog: Dialog)

func _ready() -> void:
	super()
	assert(dialog_ui != null, "Missing dialog ui")

func show_dialog(dialog: Dialog) -> void:
	dialog_ui.set_dialog(dialog)
	EventBus.send_message(DialogStartedMessage.new(dialog))
	await dialog_ui.dialog_done
	EventBus.send_message(DialogEndedMessage.new(dialog))
	dialog_done.emit(dialog)
	