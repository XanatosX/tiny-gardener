class_name PixellatedContainer extends SubViewportContainer

func _ready() -> void:
	var settings: GameSettings = SettingsService.get_settings()
	_settings_updated(settings)

func _settings_updated(save: GameSettings) -> void:
	stretch_shrink = save.graphic_settings.pixelation