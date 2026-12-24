@abstract
class_name DialogStateMessage extends BroadcastMessage

var dialog: Dialog

func _init(relevant_dialog: Dialog) -> void:
	dialog = relevant_dialog
