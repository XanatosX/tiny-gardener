class_name WorldData extends Resource

@export_group("Global world data")
@export var day_time_tick: int = 0
@export var current_day: int = 0

@export_group("Inventory")
@export var money: float
@export var items: Dictionary[StringName, Dictionary]
@export var known_items: Array[StringName]
@export var component_states: Dictionary[StringName, Dictionary]
@export var item_states: Dictionary[StringName, Dictionary]

@export_group("Player")
@export var seen_situations: Array[StringName] = []
@export var player_position: Vector3