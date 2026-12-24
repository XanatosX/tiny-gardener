class_name GameUI extends Control

signal trigger_action(action: Action, item: Item)
signal money_changed(amount: float)
signal delta_money_changed(amount: float)
signal available_actions(actions: Array[Action])

signal dialog_start()
signal dialog_end()

signal game_saving()
signal saving_done()

func forward_trigger_action(action: Action, item: Item) -> void:
	trigger_action.emit(action, item)

func update_money(amount: float) -> void:
	money_changed.emit(amount)

func money_delta_change(amount: float) -> void:
	delta_money_changed.emit(amount)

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