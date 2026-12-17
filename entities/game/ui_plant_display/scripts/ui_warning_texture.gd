class_name UiWarningRect extends TextureRect

signal stop_animation()
signal start_animation()

var _last_severity: WarningThreshold.Severity

func update_severity(severity: WarningThreshold.Severity) -> void:
	if severity == _last_severity:
		return
	if severity == WarningThreshold.Severity.NONE:
		visible = false
		stop_animation.emit()

	if severity == WarningThreshold.Severity.WARNING:
		visible = true
		stop_animation.emit()

	if severity == WarningThreshold.Severity.CRITICAL:
		visible = true
		start_animation.emit()
	_last_severity = severity