class_name AddStatsEffect extends StatsEffect

@export var amount: float

func apply(value: float) -> float:
	return value + amount