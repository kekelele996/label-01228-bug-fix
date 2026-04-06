extends CharacterBody2D
class_name Enemy
## 敌人实体

signal died(enemy: Enemy, reward: int)

@export var enemy_type: Constants.EnemyType = Constants.EnemyType.NORMAL

var max_hp: float = 50.0
var current_hp: float = 50.0
var base_speed: float = 80.0
var current_speed: float = 80.0
var damage: float = 10.0
var reward: int = 10

var path: PackedVector2Array = PackedVector2Array()
var path_index: int = 0
var path_update_timer: float = 0.0
var slow_timer: float = 0.0
var slow_amount: float = 0.0

var size: float = 24.0
var has_attacked: bool = false

const PATH_UPDATE_INTERVAL: float = 1.0  # 每秒更新一次路径

func _ready() -> void:
	add_to_group("enemy")
	_setup_stats()
	_setup_collision()
	GameManager.register_enemy(self)
	_update_path()

func _exit_tree() -> void:
	GameManager.unregister_enemy(self)

func _setup_stats() -> void:
	var stats = Constants.ENEMY_STATS[enemy_type]
	max_hp = stats["hp"]
	current_hp = max_hp
	base_speed = stats["speed"]
	current_speed = base_speed
	damage = stats["damage"]
	reward = stats["reward"]
	
	# 根据类型调整大小
	match enemy_type:
		Constants.EnemyType.FAST:
			size = 20.0
		Constants.EnemyType.TANK:
			size = 32.0
		Constants.EnemyType.BOSS:
			size = 48.0
	
	queue_redraw()

func _setup_collision() -> void:
	var shape = CircleShape2D.new()
	shape.radius = size / 2.0
	$CollisionShape2D.shape = shape

func _draw() -> void:
	var color = Constants.ENEMY_COLORS[enemy_type]
	
	# 绘制身体
	draw_circle(Vector2.ZERO, size / 2.0, color)
	
	# 绘制边框
	draw_arc(Vector2.ZERO, size / 2.0, 0, TAU, 32, color.lightened(0.3), 2.0)
	
	# 绘制血条背景
	var hp_bar_width = size * 1.2
	var hp_bar_height = 4.0
	var hp_bar_y = -size / 2.0 - 8.0
	draw_rect(Rect2(-hp_bar_width / 2.0, hp_bar_y, hp_bar_width, hp_bar_height), Color(0.2, 0.2, 0.2))
	
	# 绘制血条
	var hp_percent = current_hp / max_hp
	var hp_color = Color.GREEN.lerp(Color.RED, 1.0 - hp_percent)
	draw_rect(Rect2(-hp_bar_width / 2.0, hp_bar_y, hp_bar_width * hp_percent, hp_bar_height), hp_color)
	
	# 减速效果指示
	if slow_timer > 0:
		draw_arc(Vector2.ZERO, size / 2.0 + 4, 0, TAU, 16, Color.CYAN, 2.0)

func _physics_process(delta: float) -> void:
	if not GameManager.is_game_running or GameManager.is_paused:
		return
	
	_update_slow(delta)
	_update_path_timer(delta)
	_move_along_path(delta)
	_check_base_collision()

func _update_path_timer(delta: float) -> void:
	path_update_timer -= delta
	if path_update_timer <= 0:
		path_update_timer = PATH_UPDATE_INTERVAL
		_update_path()

func _update_slow(delta: float) -> void:
	if slow_timer > 0:
		slow_timer -= delta
		if slow_timer <= 0:
			current_speed = base_speed
			queue_redraw()

func _move_along_path(_delta: float) -> void:
	# 获取基地位置
	var target: Vector2
	if GameManager.base != null:
		target = GameManager.base.global_position
	else:
		# 如果没有基地引用，朝屏幕中心移动
		target = Vector2(Constants.GAME_WIDTH / 2.0, Constants.GAME_HEIGHT / 2.0)
	
	# 如果有有效路径，沿路径移动
	if not path.is_empty() and path_index < path.size():
		target = path[path_index]
		# 到达路径点后前进到下一个
		if global_position.distance_to(target) < 15.0:
			path_index += 1
			if path_index < path.size():
				target = path[path_index]
	
	# 计算方向并移动
	var direction = (target - global_position).normalized()
	velocity = direction * current_speed
	move_and_slide()
	
	# 更新朝向
	if direction.length() > 0.1:
		rotation = direction.angle() + PI / 2.0

func _update_path() -> void:
	path = GameManager.get_path_to_base(global_position)
	path_index = 0
	# 跳过第一个点（当前位置）
	if path.size() > 1:
		path_index = 1

func _check_base_collision() -> void:
	if has_attacked:
		return
	
	var base_pos: Vector2
	if GameManager.base != null:
		base_pos = GameManager.base.global_position
	else:
		base_pos = Vector2(Constants.GAME_WIDTH / 2.0, Constants.GAME_HEIGHT / 2.0)
	
	var dist_to_base = global_position.distance_to(base_pos)
	if dist_to_base < Constants.BASE_SIZE / 2.0 + size / 2.0:
		_attack_base()

func _attack_base() -> void:
	has_attacked = true
	GameManager.damage_base(damage)
	die(false)

func take_damage(amount: float) -> void:
	current_hp -= amount
	queue_redraw()
	
	# 受击闪烁
	_flash_damage()
	
	if current_hp <= 0:
		die(true)

func _flash_damage() -> void:
	var tween = create_tween()
	tween.tween_property(self, "modulate", Color.RED, 0.05)
	tween.tween_property(self, "modulate", Color.WHITE, 0.05)

func apply_slow(percent: float, duration: float) -> void:
	slow_amount = percent
	slow_timer = duration
	current_speed = base_speed * (1.0 - slow_amount)
	queue_redraw()

func die(give_reward: bool) -> void:
	if give_reward:
		GameManager.add_score(reward)
		emit_signal("died", self, reward)
	
	# 死亡特效
	_spawn_death_effect()
	queue_free()

func _spawn_death_effect() -> void:
	# 简单的粒子效果
	var particles = CPUParticles2D.new()
	particles.global_position = global_position
	particles.emitting = true
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 8
	particles.lifetime = 0.3
	particles.direction = Vector2.UP
	particles.spread = 180.0
	particles.initial_velocity_min = 50.0
	particles.initial_velocity_max = 100.0
	particles.gravity = Vector2.ZERO
	particles.color = Constants.ENEMY_COLORS[enemy_type]
	
	get_tree().current_scene.add_child(particles)
	
	# 自动清理
	var timer = get_tree().create_timer(1.0)
	timer.timeout.connect(particles.queue_free)
