class_name TransitionState extends RefCounted

@warning_ignore("unused_signal")
signal finished()

var target_enabled: bool
var elapsed: float = 0.0
var start_intensity: float = 0.0
var current_intensity: float = 0.0