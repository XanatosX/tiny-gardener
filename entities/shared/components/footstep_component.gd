class_name FootstepComponent extends Component

signal update_sound(audio: AudioStream)
signal update_volume(volume: float)
signal play_sound()

var current_profile: SurfaceProfile
var last_sound: AudioStream

func _on_floor_changed(profile: SurfaceProfile) -> void:
	current_profile = profile

func play_footstep() -> void:
	if current_profile == null:
		return
	var sound: AudioStream = current_profile.sounds.pick_random()
	if last_sound != sound:
		update_sound.emit(sound)
		update_volume.emit(current_profile.volume)
	last_sound = sound

	play_sound.emit()
	