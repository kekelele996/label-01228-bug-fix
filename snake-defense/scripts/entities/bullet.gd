extends Area2D
class_name Bullet
## 子弹实体

enum BulletType { NORMAL, ROCKET, ICE }

var target: Node2D = null
var damage: float = 10.0
var speed: float = 400.0
var bullet_type: BulletType = BulletType.NORMAL

# 火箭特有
var explosion_radius: float = 60.0

# 冰冻特有
var slow_percent: float = 0.5
var slow_duration: float = 2.0

var direction: Vector2 = Vector2.ZERO
var bullet_color: Color = Color.YELLOW

func _ready() -> void:
	add_to_group("bullet")
	body_entered.connect(_on_body_entered)
	_setup_visuals()

func _setup_visuals() -> void:
	var shape = CircleShape2D.new()
	shape.radius = 5.0
	$CollisionShape2D.shape = shape
	queue_redraw()

func _draw() -> void:
	match bullet_type:
		BulletType.NORMAL:
			draw_circle(Vector2.ZERO, 5.0, Color.YELLOW)
		BulletType.ROCKET:
			# 火箭形状
			var points = PackedVector2Array([
				Vector2(0, -8),
				Vector2(4, 4),
				Vector2(-4, 4)
			])
			draw_polygon(points, [Color.ORANGE_RED])
		BulletType.ICE:
			draw_circle(Vector2.ZERO, 6.0, Color.CYAN)
			draw_circle(Vector2.ZERO, 3.0, Color.WHITE)

func _physics_process(delta: float) -> void:
	if target and is_instance_valid(target):
		direction = (target.global_position - global_position).normalized()
		rotation = direction.angle() + PI / 2.0
	
	global_position += direction * speed * delta
	
	# 超出屏幕销毁
	if global_position.x < -50 or global_position.x > Constants.GAME_WIDTH + 50:
		queue_free()
	if global_position.y < -50 or global_position.y > Constants.GAME_HEIGHT + 50:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemy"):
		_hit_enemy(body)

func _hit_enemy(enemy: Node2D) -> void:
	match bullet_type:
		BulletType.NORMAL:
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)
		BulletType.ROCKET:
			_explode()
		BulletType.ICE:
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)
			if enemy.has_method("apply_slow"):
				enemy.apply_slow(slow_percent, slow_duration)
	
	queue_free()

func _explode() -> void:
	# 范围伤害
	var enemies = GameManager.get_enemies_in_range(global_position, explosion_radius)
	for enemy in enemies:
		if enemy.has_method("take_damage"):
			# 距离衰减
			var dist = global_position.distance_to(enemy.global_position)
			var damage_mult = 1.0 - (dist / explosion_radius) * 0.5
			enemy.take_damage(damage * damage_mult)
	
	# 爆炸特效
	_spawn_explosion_effect()

func _spawn_explosion_effect() -> void:
	var explosion = Node2D.new()
	explosion.global_position = global_position
	get_tree().current_scene.add_child(explosion)
	
	# 简单的爆炸圆圈效果
	var circle = Node2D.new()
	circle.set_script(preload("res://scripts/effects/explosion_effect.gd"))
	circle.set("radius", explosion_radius)
	explosion.add_child(circle)

func setup(target_node: Node2D, dmg: float, spd: float) -> void:
	target = target_node
	damage = dmg
	speed = spd
	bullet_type = BulletType.NORMAL
	
	if target:
		direction = (target.global_position - global_position).normalized()

func setup_rocket(target_node: Node2D, dmg: float, spd: float, exp_radius: float) -> void:
	target = target_node
	damage = dmg
	speed = spd
	explosion_radius = exp_radius
	bullet_type = BulletType.ROCKET
	bullet_color = Color.ORANGE_RED
	
	if target:
		direction = (target.global_position - global_position).normalized()
	
	queue_redraw()

func setup_ice(target_node: Node2D, dmg: float, spd: float, slow_pct: float, slow_dur: float) -> void:
	target = target_node
	damage = dmg
	speed = spd
	slow_percent = slow_pct
	slow_duration = slow_dur
	bullet_type = BulletType.ICE
	bullet_color = Color.CYAN
	
	if target:
		direction = (target.global_position - global_position).normalized()
	
	queue_redraw()
