class_name ShopSystem extends System

var _inject_game_data_system: GameDataSystem

func injection_completed() -> void:
	assert(_inject_game_data_system != null, "Missing game data system")
	signal_initialize_finish()

func sell_item(item: Item, amount: int = 0) -> void:
	if item == null or not item.can_sell or amount == 0:
		return
	var income: float = _inject_game_data_system.sell_item(item, amount)
	EventBus.send_message(ItemSoldMessage.new(item.get_identifier(), amount, item.get_sell_price()))
	LogService.info(self, "Sold %d items with id %s for %.2f" % [amount, item.get_identifier(), income])

func buy_item(identifier: StringName, amount: int = 0) -> void:
	var item: Item = ItemService.get_item(identifier)
	if item == null or amount == 0:
		return
	if not item is UpgradeItem and not item.can_buy:
		return
	
	var price: float = item.get_price() * amount
	if price > _inject_game_data_system.get_money():
		return
	if _inject_game_data_system.change_money(-price):
		_inject_game_data_system.add_item(item, amount)
		EventBus.send_message(ItemBoughtMessage.new(item.get_identifier(), amount, item.get_price()))
		LogService.info(self, "Bought %d items with id %s for %.2f" % [amount, item.get_identifier(), item.get_price() * amount])
