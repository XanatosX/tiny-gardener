extends Node

const LOG_PATH: String = "user://logs/application.log"
const MAX_LOG_SIZE: int = 5 * 1024 * 1024

enum Severity { 
	DEBUG,
	INFO,
	WARNING,
	ERROR
}

var _log_file: FileAccess
var _initial_log: bool = true

func debug(caller: Variant, message: String) -> void:
	if not OS.is_debug_build():
		return
	message = "%s (at: %s)" % [message, _get_caller_location()]
	_log(Severity.DEBUG, caller, message)
	print(_get_log_line(Severity.DEBUG, caller, message))

func _get_caller_location() -> String:
	if not OS.is_debug_build():
		return ""
	var stack: Array[Dictionary] = get_stack()
	if stack.size() < 3:
		return ""
	var frame: Dictionary = stack[2]
	return "%s:%d:%s" % [frame.source, frame.line, frame.function]

func info(caller: Variant, message: String) -> void:
	_log(Severity.INFO, caller, message)

func warning(caller: Variant, message: String) -> void:
	push_warning(_get_log_line(Severity.WARNING, caller, message))
	_log(Severity.WARNING, caller, message)

func error(caller: Variant, message: String) -> void:
	push_error(_get_log_line(Severity.ERROR, caller, message))
	_log(Severity.ERROR, caller, message)

func _describe(caller: Variant) -> String:
	if caller is Node:
		return "%s (%s)" % [caller.get_class(), caller.get_script().resource_path]
	if caller is Resource:
		return "%s (%s)" % [caller.get_class(), caller.resource_path]
	return caller.get_class()

func _log(severity: Severity, caller: Variant, message: String) -> void:
	if _system_prevents_logging():
		return
	message = message.trim_prefix(" ")
	message = message.trim_suffix(" ")
	_ensure_log_file()
	_handle_new_log_start()
	_log_file.store_line(_get_log_line(severity, caller, message))
	if severity >= Severity.WARNING:
		_log_file.flush()

func _handle_new_log_start() -> void:
	if not _initial_log:
		return
	_initial_log = false
	_log_file.store_line("### Log Started %s - %s ###" % [Time.get_datetime_string_from_system(), ProjectSettings.get_setting("application/config/version")])

func _get_log_line(severity: Severity, caller: Variant, message: String) -> String:
	return "[%s]: %s by %s" % [str(Severity.keys()[severity]), message, _describe(caller)]

func _rotate_active() -> void:
	var now: Dictionary = Time.get_datetime_dict_from_system()
	var time_stamp: String = "%04d%02d%02d_%02d%02d%02d" % [now.year, now.month, now.day, now.hour, now.minute, now.second]
	var log_name: String = "%s.%s" % [ LOG_PATH, time_stamp]

	DirAccess.rename_absolute(LOG_PATH, log_name)
	_initial_log = true

func _system_prevents_logging() -> bool:
	return OS.has_feature("web") or Engine.is_editor_hint()

func enforce_flush() -> void:
	if _system_prevents_logging():
		return
	_ensure_log_file()
	if _log_file == null or not _log_file.is_open():
		return
	_log_file.flush()

func _ensure_log_file() -> void:
	DirAccess.make_dir_recursive_absolute(LOG_PATH.get_base_dir())
	if _log_file != null and _log_file.is_open():
		if FileAccess.get_size(LOG_PATH) < MAX_LOG_SIZE:
			return
		_close_file()
		_rotate_active()

	if FileAccess.file_exists(LOG_PATH):
		_log_file = FileAccess.open(LOG_PATH, FileAccess.READ_WRITE)
		_log_file.seek_end()
		return
	
	_log_file = FileAccess.open(LOG_PATH, FileAccess.WRITE_READ)

func _close_file() -> void:
	if _log_file == null or not _log_file.is_open():
		return
	_log_file.flush()
	_log_file.close()


func _exit_tree():
	_close_file()