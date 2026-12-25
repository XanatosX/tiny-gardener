class_name Situation extends Resource

@export var situation_id: StringName = &""
## Situations which are not able to be completed will repeat until the requirements fail
@export var can_be_completed: bool = true
@export var requirements: Array[Situation]
@export var situation_steps: Array[SituationStep]

func get_identifier() -> StringName:
	return situation_id

func is_identically(other_situation: Situation) -> bool:
	return get_identifier() == other_situation.get_identifier()


func can_show() -> void:
	pass
