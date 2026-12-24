extends Node

signal broadcast(message: BroadcastMessage)

func send_message(message: BroadcastMessage) -> void:
	if message == null:
		LogService.warning(self, "Null message was received, this should not happen!")
		return
	broadcast.emit(message)
	LogService.debug(self, "Broadcasted message of type %s" % message.get_script())