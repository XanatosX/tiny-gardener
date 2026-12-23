@tool
extends EditorPlugin

const autoload_path: String = "res://addons/log_service/service/singleton_log_service.gd"

func _enable_plugin():
	add_autoload_singleton("LogService", autoload_path)


func _disable_plugin():
	remove_autoload_singleton("LogService")


func _enter_tree():
	pass


func _exit_tree():
	pass
	
