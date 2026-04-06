extends Node2D
## 爆炸特效

var radius: float = 60.0
var current_radius: float = 0.0
var alpha: float = 1.0

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(self, "current_radius", radius, 0.2)
	tween.parallel().tween_property(self, "alpha", 0.0, 0.3)
	tween.tween_callback(queue_free)

func _process(_delta: float) -> void:
	queue_redraw()

func _draw() -> void:
	var color = Color(1.0, 0.5, 0.0, alpha)
	draw_arc(Vector2.ZERO, current_radius, 0, TAU, 32, color, 4.0)
	
	var inner_color = Color(1.0, 0.8, 0.0, alpha * 0.5)
	draw_circle(Vector2.ZERO, current_radius * 0.5, inner_color)
