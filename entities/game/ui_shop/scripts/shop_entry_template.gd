class_name ShopEntryTemplate extends PanelContainer

signal was_clicked(item: Item)
signal bought_directly(item: Item)
signal buying_disabled(new_state: bool)

signal texture_changed(texture: Texture)
signal quality_changed(texture: Texture)
signal quality_text_changed(quality_name: String)
signal name_changed(name: String)
signal description_changed(name: String)
signal update_quantity(amount: String)
signal price_changed(amount: String)

@export var max_display_amount: int = 99
@export var disable_trigger: bool = false

var _item: Item = null
var _trigger: BaseButton
var _selling: bool = false

func _init() -> void:
	EventBus.broadcast.connect(_handle_broadcast)

func _handle_broadcast(message: BroadcastMessage) -> void:
	if message is MoneyChangedMessage:
		validate_if_available(message.money)

func _ready() -> void:
	if _trigger == null and disable_trigger:
		return
	_trigger = $"%Trigger"
	if _trigger == null:
		push_error("Missing trigger button")
		return
	_trigger.pressed.connect(func() -> void: was_clicked.emit(_item))

func validate_if_available(money: float) -> void:
	if _item == null or _selling:
		return
	var state: bool = _item.get_price() > money
	buying_disabled.emit(state)

func setup(item: Item, sell_mode: bool, available_amount: int) -> void:
	_item = item
	_selling = sell_mode
	texture_changed.emit(_item.icon)
	var display_name: String = _item.get_display_name()
	name_changed.emit(display_name)
	description_changed.emit(item.description.get_text())

	quality_changed.emit(_item.get_quality_icon())
	quality_text_changed.emit(_item.get_quality_name())

	var price: float = item.get_price()
	if sell_mode:
		price = item.get_sell_price()
	price_changed.emit(_convert_price(price))
	
	var display_amount: String = ""
	if sell_mode:
		display_amount = str(available_amount)
		if available_amount > 99:
			display_amount = "99+"
	update_quantity.emit(display_amount)

func _convert_price(price: float) -> String:
	return "%1.2f" % price

func get_item() -> Item:
	return _item

func select() -> void:
	was_clicked.emit(_item)

func instant_buy() -> void:
	bought_directly.emit(_item)
