class_name DayLabel extends Label

@export var day_night_component: DayNightComponent
@export var day_template: TextTranslation

func _ready() -> void:
	assert(day_night_component != null, "Missing day night component")
	assert(day_template != null, "Missing day text template")

func _process(_delta: float) -> void:
	text = day_template.get_text() % day_night_component.day_number