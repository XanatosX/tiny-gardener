class_name Situation extends Resource

@export var situation_id: StringName = &""
## Situations which are not able to be completed will repeat until the requirements fail
@export var can_be_completed: bool = true
@export var requirements: Array[Situation]
@export var situation_steps: Array[SituationStep]

func get_identifier() -> StringName:
	return situation_id

func can_show() -> void:
	pass
