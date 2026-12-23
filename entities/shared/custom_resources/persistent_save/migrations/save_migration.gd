@abstract
class_name SaveMigration extends RefCounted

enum LogSeverity
{
	DEBUG,
	INFO,
	WARNING,
	ERROR	
}

var _log: Callable = Callable()

func _init(log_callable: Callable = Callable()) -> void:
	_log = log_callable

@abstract
func migrate(save: Resource) -> PersistentSaveGame

func _emit_log(severity: LogSeverity, message: String) -> void:
	if _log.is_valid():
		_log.call(int(severity), message)

