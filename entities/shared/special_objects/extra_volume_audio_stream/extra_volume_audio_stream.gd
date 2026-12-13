class_name ExtraVolumeAudioStream extends AudioStreamPlayer3D

@export var volume_modifier: float = 0

var _base_volume: float = 0

func set_base_volume(new_volume_db: float) -> void:
	_base_volume = new_volume_db
	volume_db = clampf(_base_volume + volume_modifier, -80, 20)

func play_sound() -> void:
	if stream == null:
		return
	play(0)