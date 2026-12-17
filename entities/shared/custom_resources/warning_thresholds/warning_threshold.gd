class_name WarningThreshold extends Resource

enum Severity
{
	NONE,
	WARNING,
	CRITICAL
}

## Below or equal to this percentage the state is a warning
@export_range(0,1,0.0001) var warning_percentage: float = 0.25
## Below or equal to this percentage the state is critical
@export_range(0,1,0.0001) var critical_percentage: float = 0.15

func get_severity(value: float) -> Severity:
	value = clampf(value, 0, 1)

	if value <= critical_percentage:
		return Severity.CRITICAL
	if value <= warning_percentage:
		return Severity.WARNING
	return Severity.NONE