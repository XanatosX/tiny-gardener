@abstract class_name TickDependentSystem extends System

var auto_disconnect_after_tick_system_found: bool = true

var _inject_tick_system: TickSystem

func injection_completed() -> void:
	_connect_tick_system(_inject_tick_system)
	signal_initialize_finish()

func _system_registered(_system_name: String, system: System) -> void:
	if system is TickSystem:
		if auto_disconnect_after_tick_system_found:
			get_systems().system_registered.disconnect(_system_registered)
		_connect_tick_system(system)

func _connect_tick_system(tick_system: TickSystem) -> void:
	tick_system.tick.connect(_on_tick)

@abstract func _on_tick() -> void