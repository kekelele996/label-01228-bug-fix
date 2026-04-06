extends StaticBody2D
class_name Pickup
## 可拾取的武器道具

var weapon_data: WeaponData = null
var size: float = Constants.SNAKE_BODY_SIZE
var bob_offset: float = 0.0
var bob_speed: float = 2.0

func _ready() -> void:
	add_to_group("pickup")
	_setup_collision()
	GameManager.register_pickup(self)
	
	# 随机初始相位
	bob_offset = randf() * TAU

func _exit_tree() -> void:
	GameManager.unregister_pickup(self)

func _setup_collision() -> void:
	var shape = CircleShape2D.new()
	shape.radius = size / 2.0
	$CollisionShape2D.shape = shape

func _process(delta: float) -> void:
	# 上下浮动效果
	bob_offset += delta * bob_speed
	position.y += sin(bob_offset) * 0.5

func _draw() -> void:
	if weapon_data == null:
		draw_circle(Vector2.ZERO, size / 2.0, Color.GRAY)
		return
	
	# 绘制发光效果
	var glow_color = weapon_data.quality_color
	glow_color.a = 0.3
	draw_circle(Vector2.ZERO, size / 2.0 + 8, glow_color)
	
	# 绘制武器背景（圆角矩形）
	var rect = Rect2(-size / 2.0, -size / 2.0, size, size)
	var bg_color = weapon_data.quality_color
	_draw_rounded_rect(rect, 6.0, bg_color)
	
	# 绘制边框
	_draw_rounded_rect_outline(rect, 6.0, bg_color.lightened(0.4), 2.0)
	
	# 绘制图标
	_draw_weapon_icon(weapon_data.weapon_type)
	
	# 未激活标记（小圆点）
	draw_circle(Vector2(size/2 - 4, -size/2 + 4), 3, Color(0.5, 0.5, 0.5))

func _draw_rounded_rect(rect: Rect2, radius: float, color: Color) -> void:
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
			draw_rect(Rect2(-icon_size/2, -icon_size/4, icon_size, icon_size/2), icon_color)
			draw_rect(Rect2(icon_size/4, -icon_size/2, icon_size/4, icon_size), icon_color)
		Constants.WeaponType.ROCKET:
			var rocket_points = PackedVector2Array([
				Vector2(0, -icon_size/2),
				Vector2(icon_size/3, icon_size/3),
				Vector2(-icon_size/3, icon_size/3)
			])
			draw_polygon(rocket_points, [icon_color])
		Constants.WeaponType.ICE:
			for i in range(6):
				var angle = i * PI / 3.0
				var end_pos = Vector2(cos(angle), sin(angle)) * icon_size/2
				draw_line(Vector2.ZERO, end_pos, icon_color, 2.0)
		Constants.WeaponType.LIGHTNING:
			var lightning_points = PackedVector2Array([
				Vector2(icon_size/4, -icon_size/2),
				Vector2(-icon_size/4, 0),
				Vector2(icon_size/4, 0),
				Vector2(-icon_size/4, icon_size/2)
			])
			draw_polyline(lightning_points, icon_color, 3.0)

func setup(data: WeaponData) -> void:
	weapon_data = data
	queue_redraw()

func collect() -> void:
	# 收集特效
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.1)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.1)
	tween.tween_callback(queue_free)
