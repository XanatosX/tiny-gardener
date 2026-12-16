class_name TimeLabel extends Label

@export var day_night_component: DayNightComponent

func _ready() -> void:
	assert(day_night_component != null, "Missing day night component")

func _process(_delta: float) -> void:
	var total_minutes: int = int(day_night_component.day_percentage * 24 * 60)
	print(day_night_component.day_percentage)
	print(total_minutes)

	var hours: int = total_minutes / 60
	var minutes: int = total_minutes % 60


	var time_template: String = "%02d:%02d"
	if not SettingsService.get_settings().use_24_hour_clock:
		var am_pm: String = "AM"
		if hours >= 12:
			am_pm = "PM"

		hours = hours % 12
		if hours == 0:
			hours = 12

		time_template = "%02d:%02d " + am_pm
	
	text = time_template % [hours, minutes]


