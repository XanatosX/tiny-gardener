class_name DayConfiguration extends Resource

@export var day_night_color: Gradient = null
@export var sun_energy: Curve = null
@export var day_start_time: DayNightCycleSystem.DayTime
@export var day_length: int = 100
@export var rotation_offset: float = 0.0