extends Node2D
class_name Base
## 基地（老家）

var size: float = Constants.BASE_SIZE

func _ready() -> void:
	add_to_group("base")
	GameManager.base = self
	
	# 设置基地位置为不可通行
	var grid_pos = GameManager.world_to_grid(global_position)
	# 基地占据多个格子
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			GameManager.set_grid_solid(grid_pos + Vector2i(dx, dy), true)

func _draw() -> void:
	# 绘制基地底座
	draw_circle(Vector2.ZERO, size / 2.0 + 10, Color(0.15, 0.15, 0.15))
	
	# 绘制基地主体
	var base_color = Constants.UI_ACCENT_COLOR
	draw_circle(Vector2.ZERO, size / 2.0, base_color)
	
	# 绘制内圈
	draw_circle(Vector2.ZERO, size / 3.0, base_color.lightened(0.2))
	
	# 绘制核心
	draw_circle(Vector2.ZERO, size / 6.0, Color.WHITE)
	
	# 绘制装饰环
	draw_arc(Vector2.ZERO, size / 2.0 - 5, 0, TAU, 32, base_color.lightened(0.3), 3.0)
	
	# 绘制血量指示（外圈）
	var hp_percent = GameManager.base_hp / GameManager.max_base_hp
	var hp_color = Constants.UI_SUCCESS_COLOR.lerp(Constants.UI_DANGER_COLOR, 1.0 - hp_percent)
	draw_arc(Vector2.ZERO, size / 2.0 + 5, -PI/2, -PI/2 + TAU * hp_percent, 32, hp_color, 4.0)

func _process(_delta: float) -> void:
	# 持续更新血量显示
	queue_redraw()
