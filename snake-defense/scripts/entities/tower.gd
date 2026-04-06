extends Node2D
class_name Tower
## 炮塔实体

signal enemy_killed(enemy: Node2D)

@export var bullet_scene: PackedScene

var weapon_data: WeaponData = null
var is_active: bool = true
var attack_timer: float = 0.0
var current_target: Node2D = null

@onready var range_indicator: Node2D = $RangeIndicator
@onready var attack_range_area: Area2D = $AttackRangeArea

func _ready() -> void:
	add_to_group("tower")
	_setup_visuals()
	GameManager.register_tower(self)

func _exit_tree() -> void:
	GameManager.unregister_tower(self)

func _setup_visuals() -> void:
	queue_redraw()
	_update_range_indicator()

func _update_range_indicator() -> void:
	if weapon_data:
		var shape = CircleShape2D.new()
		shape.radius = weapon_data.attack_range
		$AttackRangeArea/CollisionShape2D.shape = shape

func _draw() -> void:
	var size = Constants.SNAKE_BODY_SIZE * 1.2
	
	if weapon_data == null:
		draw_circle(Vector2.ZERO, size / 2.0, Color.GRAY)
		return
	
	# 绘制底座
	draw_circle(Vector2.ZERO, size / 2.0 + 4, Color(0.2, 0.2, 0.2))
	
	# 绘制武器背景（圆角矩形）
	var rect = Rect2(-size / 2.0, -size / 2.0, size, size)
	var bg_color = weapon_data.quality_color
	_draw_rounded_rect(rect, 8.0, bg_color)
	
	# 绘制边框（激活状态发光）
	var border_color = bg_color.lightened(0.4) if is_active else bg_color.darkened(0.3)
	_draw_rounded_rect_outline(rect, 8.0, border_color, 3.0)
	
	# 绘制图标
	_draw_weapon_icon(weapon_data.weapon_type)
	
	# 激活状态指示器
	if is_active:
		draw_circle(Vector2(size/2 - 4, -size/2 + 4), 4, Constants.UI_SUCCESS_COLOR)

func _draw_rounded_rect(rect: Rect2, radius: float, color: Color) -> void:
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
	var icon_size = Constants.SNAKE_BODY_SIZE * 0.5
	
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

func _process(delta: float) -> void:
	if not is_active or not GameManager.is_game_running or GameManager.is_paused:
		return
	
	attack_timer -= delta
	
	if attack_timer <= 0:
		_try_attack()

func _try_attack() -> void:
	if weapon_data == null:
		return
	
	# 获取范围内最近的敌人
	current_target = GameManager.get_nearest_enemy(global_position, weapon_data.attack_range)
	
	if current_target == null:
		return
	
	# 执行攻击
	_perform_attack()
	attack_timer = weapon_data.attack_speed

func _perform_attack() -> void:
	if current_target == null or not is_instance_valid(current_target):
		return
	
	match weapon_data.weapon_type:
		Constants.WeaponType.MACHINE_GUN:
			_fire_bullet()
		Constants.WeaponType.ROCKET:
			_fire_rocket()
		Constants.WeaponType.ICE:
			_fire_ice()
		Constants.WeaponType.LIGHTNING:
			_fire_lightning()

func _fire_bullet() -> void:
	if bullet_scene == null:
		return
	
	var bullet = bullet_scene.instantiate() as Bullet
	bullet.global_position = global_position
	bullet.setup(current_target, weapon_data.damage, weapon_data.bullet_speed)
	get_tree().current_scene.add_child(bullet)

func _fire_rocket() -> void:
	if bullet_scene == null:
		return
	
	var bullet = bullet_scene.instantiate() as Bullet
	bullet.global_position = global_position
	var explosion_radius = Constants.WEAPON_BASE_STATS[Constants.WeaponType.ROCKET].get("explosion_radius", 60.0)
	bullet.setup_rocket(current_target, weapon_data.damage, weapon_data.bullet_speed, explosion_radius)
	get_tree().current_scene.add_child(bullet)

func _fire_ice() -> void:
	if bullet_scene == null:
		return
	
	var bullet = bullet_scene.instantiate() as Bullet
	bullet.global_position = global_position
	var slow_percent = Constants.WEAPON_BASE_STATS[Constants.WeaponType.ICE].get("slow_percent", 0.5)
	var slow_duration = Constants.WEAPON_BASE_STATS[Constants.WeaponType.ICE].get("slow_duration", 2.0)
	bullet.setup_ice(current_target, weapon_data.damage, weapon_data.bullet_speed, slow_percent, slow_duration)
	get_tree().current_scene.add_child(bullet)

func _fire_lightning() -> void:
	# 闪电直接命中，无需子弹
	var chain_count = Constants.WEAPON_BASE_STATS[Constants.WeaponType.LIGHTNING].get("chain_count", 3)
	var chain_range = Constants.WEAPON_BASE_STATS[Constants.WeaponType.LIGHTNING].get("chain_range", 100.0)
	
	var targets: Array[Node2D] = [current_target]
	var last_pos = global_position
	
	# 链式攻击
	for i in range(chain_count - 1):
		var nearby = GameManager.get_enemies_in_range(targets.back().global_position, chain_range)
		var next_target: Node2D = null
		for enemy in nearby:
			if enemy not in targets:
				next_target = enemy
				break
		if next_target:
			targets.append(next_target)
		else:
			break
	
	# 绘制闪电效果并造成伤害
	_draw_lightning_effect(targets)
	
	for target in targets:
		if is_instance_valid(target) and target.has_method("take_damage"):
			target.take_damage(weapon_data.damage)

func _draw_lightning_effect(targets: Array[Node2D]) -> void:
	# 创建闪电视觉效果
	var lightning_line = Line2D.new()
	lightning_line.width = 3.0
	lightning_line.default_color = Color(0.5, 0.8, 1.0)
	lightning_line.add_point(Vector2.ZERO)
	
	for target in targets:
		if is_instance_valid(target):
			lightning_line.add_point(target.global_position - global_position)
	
	add_child(lightning_line)
	
	# 淡出效果
	var tween = create_tween()
	tween.tween_property(lightning_line, "modulate:a", 0.0, 0.2)
	tween.tween_callback(lightning_line.queue_free)

func setup(data: WeaponData) -> void:
	weapon_data = data
	is_active = true
	attack_timer = 0.0
	_setup_visuals()
