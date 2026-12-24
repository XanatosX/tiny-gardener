class_name GameUI extends Control

signal trigger_action(action: Action, item: Item)
signal money_changed(amount: float)
signal delta_money_changed(amount: float)
signal available_actions(actions: Array[Action])

signal dialog_start()
signal dialog_end()

signal game_saving()
signal saving_done()

func _init() -> void:
	EventBus.broadcast.connect(_handle_broadcast_events)

func _handle_broadcast_events(message: BroadcastMessage) -> void:
	if message is MoneyChangedMessage:
		money_changed.emit(message.money)
		if message.delta_change != 0:
			delta_money_changed.emit(message.delta_change)

func forward_trigger_action(action: Action, item: Item) -> void:
	trigger_action.emit(action, item)

func actions_update(actions: Array[Action]) -> void:
	available_actions.emit(actions)

func dialog_started() -> void:
	dialog_start.emit()

func dialog_ended() -> void:
	dialog_end.emit()

func game_is_saving() -> void:
	game_saving.emit()

func game_has_saved() -> void:
	saving_done.emit()