class_name MoneyChangedMessage extends BroadcastMessage

## Contains the current money on the bank
var money: float

## The change done between this and the last bank state
var delta_change: float

func _init(available_money: float, change: float) -> void:
	money = available_money
	delta_change = change
