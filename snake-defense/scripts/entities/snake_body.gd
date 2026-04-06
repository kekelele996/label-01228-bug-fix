extends Node2D
class_name SnakeBody
## 贪食蛇身体节段

@export var size: float = Constants.SNAKE_BODY_SIZE

var weapon_data: WeaponData = null
var segment_index: int = 0

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	if weapon_data == null:
		# 无武器时绘制普通身体
		draw_circle(Vector2.ZERO, size / 2.0, Constants.UI_ACCENT_COLOR.darkened(0.2))
		return
	
	# 绘制武器背景（圆角矩形）
	var rect = Rect2(-size / 2.0, -size / 2.0, size, size)
	var bg_color = weapon_data.quality_color
	_draw_rounded_rect(rect, 6.0, bg_color)
	
	# 绘制边框
	_draw_rounded_rect_outline(rect, 6.0, bg_color.lightened(0.3), 2.0)
	
	# 绘制图标（使用简化图形代替emoji）
	_draw_weapon_icon(weapon_data.weapon_type)

func _draw_rounded_rect(rect: Rect2, radius: float, color: Color) -> void:
	# 简化的圆角矩形绘制
	var points = PackedVector2Array()
	var corners = [
		rect.position + Vector2(radius, 0),
		rect.position + Vector2(rect.size.x - radius, 0),
		rect.position + Vector2(rect.size.x, radius),
		rect.position + Vector2(rect.size.x, rect.size.y - radius),
		rect.position + Vector2(rect.size.x - radius, rect.size.y),
		rect.position + Vector2(radius, rect.size.y),
		rect.position + Vector2(0, rect.size.y - radius),
		rect.position + Vector2(0, radius),
	]
	draw_polygon(corners, [color])

func _draw_rounded_rect_outline(rect: Rect2, radius: float, color: Color, width: float) -> void:
	var corners = [
		rect.position + Vector2(radius, 0),
		rect.position + Vector2(rect.size.x - radius, 0),
		rect.position + Vector2(rect.size.x, radius),
		rect.position + Vector2(rect.size.x, rect.size.y - radius),
		rect.position + Vector2(rect.size.x - radius, rect.size.y),
		rect.position + Vector2(radius, rect.size.y),
		rect.position + Vector2(0, rect.size.y - radius),
		rect.position + Vector2(0, radius),
		rect.position + Vector2(radius, 0),
	]
	for i in range(corners.size() - 1):
		draw_line(corners[i], corners[i + 1], color, width)

func _draw_weapon_icon(type: Constants.WeaponType) -> void:
	var icon_color = Color.WHITE
	var icon_size = size * 0.4
	
	match type:
		Constants.WeaponType.MACHINE_GUN:
			# 绘制枪形图标
			draw_rect(Rect2(-icon_size/2, -icon_size/4, icon_size, icon_size/2), icon_color)
			draw_rect(Rect2(icon_size/4, -icon_size/2, icon_size/4, icon_size), icon_color)
		Constants.WeaponType.ROCKET:
			# 绘制火箭图标
			var rocket_points = PackedVector2Array([
				Vector2(0, -icon_size/2),
				Vector2(icon_size/3, icon_size/3),
				Vector2(-icon_size/3, icon_size/3)
			])
			draw_polygon(rocket_points, [icon_color])
		Constants.WeaponType.ICE:
			# 绘制雪花图标
			for i in range(6):
				var angle = i * PI / 3.0
				var end_pos = Vector2(cos(angle), sin(angle)) * icon_size/2
				draw_line(Vector2.ZERO, end_pos, icon_color, 2.0)
		Constants.WeaponType.LIGHTNING:
			# 绘制闪电图标
			var lightning_points = PackedVector2Array([
				Vector2(icon_size/4, -icon_size/2),
				Vector2(-icon_size/4, 0),
				Vector2(icon_size/4, 0),
				Vector2(-icon_size/4, icon_size/2)
			])
			draw_polyline(lightning_points, icon_color, 3.0)

func set_weapon(data: WeaponData) -> void:
	weapon_data = data
	queue_redraw()

func get_weapon() -> WeaponData:
	return weapon_data

func upgrade_weapon() -> void:
	if weapon_data and weapon_data.quality < Constants.Quality.LEGENDARY:
		weapon_data = weapon_data.merge()
		queue_redraw()
		
		# 升级特效
		_play_upgrade_effect()

func _play_upgrade_effect() -> void:
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.1)
	tween.tween_property(self, "scale", Vector2(1.0, 1.0), 0.1)
