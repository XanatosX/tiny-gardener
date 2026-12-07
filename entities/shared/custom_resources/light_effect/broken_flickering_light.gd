@tool
class_name BrokenFlickeringLight extends LightEffect

enum Phase { STABLE, FLICKER, BLACKOUT }

@export_group("Timing")
@export_range(0.0, 1.0, 0.01) var flicker_bursts_per_second: float = 0.2
@export_range(0.0, 1.0, 0.01) var blackouts_per_second: float = 0.05

@export_group("Flicker")
@export_range(0.0, 1.0) var min_brightness: float = 0.35
@export_range(0.0, 1.0) var blackout_glow: float = 0.05
@export_range(8.0, 60.0) var response_speed: float = 25.0

var _phase: Phase = Phase.STABLE
var _phase_time_left: float = randf_range(3.0, 10.0)
var _target_change_left: float = 0.0
var _current: float = 1.0
var _target: float = 1.0
var _noise: FastNoiseLite= FastNoiseLite.new()


func apply(_base: float, delta: float) -> float:
	_advance_phase(delta)
	_advance_target(delta)

	var smoothing: float = 1.0 - exp(-response_speed * delta)
	_current = lerpf(_current, _target, smoothing)
	return _current


func _advance_phase(delta: float) -> void:
	_phase_time_left -= delta
	if _phase_time_left > 0.0:
		return

	match _phase:
		Phase.STABLE:
			if randf() < 0.3:
				_enter(Phase.BLACKOUT, randf_range(0.04, 0.25))
			else:
				_enter(Phase.FLICKER, randf_range(0.4, 2.5))
		Phase.FLICKER:
			_enter(Phase.STABLE, randf_range(3.0, 12.0))
		Phase.BLACKOUT:
			_enter(Phase.FLICKER, randf_range(0.3, 1.5))


func _enter(phase: Phase, duration: float) -> void:
	_phase = phase
	_phase_time_left = duration


func _advance_target(delta: float) -> void:
	match _phase:
		Phase.STABLE:
			_target = 1.0
		Phase.BLACKOUT:
			_target = blackout_glow
		Phase.FLICKER:
			_target_change_left -= delta
			if _target_change_left > 0.0:
				return
			_target_change_left = randf_range(0.04, 0.08)
			var sample: float= _noise.get_noise_1d(Time.get_ticks_msec() * 0.1)
			_target = remap(sample, -1.0, 1.0, min_brightness, 1.0)
			if randf() < 0.1:
				_target = 0.0