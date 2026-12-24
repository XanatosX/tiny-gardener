@abstract
class_name ItemTransactionMessage extends BroadcastMessage

var item_identifier: StringName
var amount: int
var unit_price: float

func _init(identifier: StringName, changed_amount: int, price_per_unit: float) -> void:
	item_identifier = identifier
	amount = changed_amount
	unit_price = price_per_unit