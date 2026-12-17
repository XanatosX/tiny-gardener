class_name ContinuousAnimateData extends Resource

@export var properties: Array[String] = [
	"scale",
	"position",
	"size",
	"rotation",
	"modulate"
]
@export_group("Transformation")
@export var animation_time: float = 0.2
@export var parallel: bool = true
@export var scale: Vector2 = Vector2.ZERO
@export var position: Vector2 = Vector2.ZERO
@export var size: Vector2 = Vector2.ZERO
@export var rotation: float = 0.0
@export var modulate: Color = Color(0,0,0,0)

@export_group("Animation")
@export var easing: Tween.EaseType
@export var transition: Tween.TransitionType