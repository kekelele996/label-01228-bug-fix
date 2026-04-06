extends Node
class_name SpawnManager
## 生成管理器 - 负责道具和敌人的生成

signal pickup_spawned(pickup: Pickup)
signal enemy_spawned(enemy: Enemy)

@export var pickup_scene: PackedScene
@export var enemy_scene: PackedScene

var pickup_timer: float = 0.0
var spawn_timer: float = 0.0

func _ready() -> void:
	GameManager.game_started.connect(_on_game_started)

func _on_game_started() -> void:
	pickup_timer = Constants.PICKUP_SPAWN_INTERVAL
	spawn_timer = 0.0

func _process(delta: float) -> void:
	if not GameManager.is_game_running or GameManager.is_paused:
		return
	
	_update_pickup_spawn(delta)

func _update_pickup_spawn(delta: float) -> void:
	pickup_timer -= delta
	
	if pickup_timer <= 0:
		pickup_timer = Constants.PICKUP_SPAWN_INTERVAL
		
		if GameManager.pickups.size() < Constants.MAX_PICKUPS:
			spawn_pickup()

func spawn_pickup() -> void:
	if pickup_scene == null:
		push_warning("[SpawnManager] pickup_scene 未设置!")
		return
	
	var pickup = pickup_scene.instantiate() as Pickup
	var spawn_pos = _get_random_spawn_position()
	pickup.global_position = spawn_pos
	
	# 根据当前波次调整最高品质
	var max_quality = mini(GameManager.current_wave / 3, Constants.Quality.LEGENDARY)
	var weapon_data = WeaponData.create_random(max_quality)
	pickup.setup(weapon_data)
	
	# 添加到父节点（game 场景）
	get_parent().add_child(pickup)
	emit_signal("pickup_spawned", pickup)
	
	print("[SpawnManager] 生成道具: %s 于 %s" % [weapon_data.weapon_name, spawn_pos])

func spawn_enemy(type: Constants.EnemyType = Constants.EnemyType.NORMAL) -> void:
	if enemy_scene == null:
		push_warning("[SpawnManager] enemy_scene 未设置!")
		return
	
	var enemy = enemy_scene.instantiate() as Enemy
	enemy.enemy_type = type
	
	var spawn_pos = _get_edge_spawn_position()
	enemy.global_position = spawn_pos
	
	# 添加到父节点（game 场景）而不是 current_scene
	get_parent().add_child(enemy)
	emit_signal("enemy_spawned", enemy)
	
	print("[SpawnManager] 生成敌人: %s 于 %s" % [Constants.EnemyType.keys()[type], spawn_pos])

func _get_random_spawn_position() -> Vector2:
	var margin = 60.0
	var attempts = 20
	
	for i in range(attempts):
		var pos = Vector2(
			randf_range(margin, Constants.GAME_WIDTH - margin),
			randf_range(margin, Constants.GAME_HEIGHT - margin)
		)
		
		# 检查是否远离基地
		if GameManager.base:
			if pos.distance_to(GameManager.base.global_position) < Constants.BASE_SIZE * 2:
				continue
		
		# 检查是否远离蛇头
		if GameManager.snake and GameManager.snake.head:
			if pos.distance_to(GameManager.snake.head.global_position) < 100:
				continue
		
		# 检查网格是否可用
		var grid_pos = GameManager.world_to_grid(pos)
		if GameManager.is_grid_walkable(grid_pos):
			return pos
	
	# 默认返回随机位置
	return Vector2(
		randf_range(margin, Constants.GAME_WIDTH - margin),
		randf_range(margin, Constants.GAME_HEIGHT - margin)
	)

func _get_edge_spawn_position() -> Vector2:
	var margin = 20.0
	var edge = randi() % 4
	
	match edge:
		0: # 上边
			return Vector2(randf_range(margin, Constants.GAME_WIDTH - margin), margin)
		1: # 下边
			return Vector2(randf_range(margin, Constants.GAME_WIDTH - margin), Constants.GAME_HEIGHT - margin)
		2: # 左边
			return Vector2(margin, randf_range(margin, Constants.GAME_HEIGHT - margin))
		3: # 右边
			return Vector2(Constants.GAME_WIDTH - margin, randf_range(margin, Constants.GAME_HEIGHT - margin))
	
	return Vector2(margin, margin)
