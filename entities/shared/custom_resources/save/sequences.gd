class_name Sequences extends Resource

@export var seen_situations: Array[Situation] = []

func get_all_seen_situations() -> Array[Situation]:
	return seen_situations

func situation_seen(situation: Situation) -> bool:
	for seen_situation: Situation in get_all_seen_situations():
		if seen_situation == null:
			continue
		if seen_situation.is_identically(situation):
			return true
	return false

func add_known_situations(situation: Situation) -> void:
	if situation_seen(situation):
		return
	seen_situations.append(situation)
