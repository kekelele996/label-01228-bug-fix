extends Node
class_name WaveManager
## 波次管理器

signal wave_completed(wave_number: int)

@export var spawn_manager: SpawnManager

var current_wave: int = 0
var wave_timer: float = 0.0
var spawn_timer: float = 0.0
var enemies_to_spawn: int = 0
var enemies_spawned: int = 0
var is_wave_active: bool = false

# 波次配置
var wave_configs: Array[Dictionary] = []

func _ready() -> void:
	GameManager.game_started.connect(_on_game_started)
	_generate_wave_configs()

func _generate_wave_configs() -> void:
	# 生成前20波的配置
	for i in range(1, 21):
		var config = {
			"normal": 5 + i * 2,  # 第一波 7 个普通敌人
			"fast": max(0, i - 3),
			"tank": max(0, (i - 5) / 2),
			"boss": 1 if i % 5 == 0 else 0,
			"spawn_interval": max(0.3, 1.0 - i * 0.03)  # 更快的生成间隔
		}
		wave_configs.append(config)

func _on_game_started() -> void:
	current_wave = 0
	wave_timer = 30.0  # 30秒准备时间
	spawn_timer = 0.0
	enemies_to_spawn = 0
	enemies_spawned = 0
	is_wave_active = false
	
	print("[WaveManager] 游戏开始，第一波将在 30 秒后到来")

func _process(delta: float) -> void:
	if not GameManager.is_game_running or GameManager.is_paused:
		return
	
	if not is_wave_active:
		wave_timer -= delta
		if wave_timer <= 0:
			if spawn_manager != null:
				_start_next_wave()
			else:
				push_warning("[WaveManager] spawn_manager 未设置!")
				wave_timer = 1.0  # 1秒后重试
	else:
		_update_wave_spawning(delta)

func _start_next_wave() -> void:
	current_wave += 1
	GameManager.start_wave(current_wave)
	
	var config = _get_wave_config(current_wave)
	enemies_to_spawn = config["normal"] + config["fast"] + config["tank"] + config["boss"]
	enemies_spawned = 0
	spawn_timer = 0.0
	is_wave_active = true
	
	print("[WaveManager] 第 %d 波开始，敌人数量: %d" % [current_wave, enemies_to_spawn])

func _get_wave_config(wave: int) -> Dictionary:
	if wave <= wave_configs.size():
		return wave_configs[wave - 1]
	
	# 超过预设波次，动态生成
	return {
		"normal": 3 + wave * 2,
		"fast": wave - 2,
		"tank": (wave - 4) / 2,
		"boss": 1 if wave % 5 == 0 else 0,
		"spawn_interval": 0.5
	}

func _update_wave_spawning(delta: float) -> void:
	if enemies_spawned >= enemies_to_spawn:
		# 检查是否所有敌人都被消灭
		if GameManager.enemies.is_empty():
			_complete_wave()
		return
	
	spawn_timer -= delta
	if spawn_timer <= 0:
		var config = _get_wave_config(current_wave)
		spawn_timer = config["spawn_interval"]
		_spawn_next_enemy()

func _spawn_next_enemy() -> void:
	if spawn_manager == null:
		push_warning("[WaveManager] spawn_manager 未设置!")
		return
	
	var config = _get_wave_config(current_wave)
	var enemy_type = _determine_enemy_type(config)
	
	spawn_manager.spawn_enemy(enemy_type)
	enemies_spawned += 1
	print("[WaveManager] 生成敌人 #%d, 类型: %s" % [enemies_spawned, Constants.EnemyType.keys()[enemy_type]])

func _determine_enemy_type(config: Dictionary) -> Constants.EnemyType:
	# 按优先级生成：Boss > Tank > Fast > Normal
	var remaining_boss = config["boss"] - _count_spawned_type(Constants.EnemyType.BOSS)
	var remaining_tank = config["tank"] - _count_spawned_type(Constants.EnemyType.TANK)
	var remaining_fast = config["fast"] - _count_spawned_type(Constants.EnemyType.FAST)
	
	# Boss 在波次末尾生成
	if remaining_boss > 0 and enemies_spawned >= enemies_to_spawn - config["boss"]:
		return Constants.EnemyType.BOSS
	
	# 随机选择其他类型
	var roll = randf()
	if remaining_tank > 0 and roll < 0.2:
		return Constants.EnemyType.TANK
	elif remaining_fast > 0 and roll < 0.5:
		return Constants.EnemyType.FAST
	
	return Constants.EnemyType.NORMAL

func _count_spawned_type(type: Constants.EnemyType) -> int:
	var count = 0
	for enemy in GameManager.enemies:
		if is_instance_valid(enemy) and enemy.enemy_type == type:
			count += 1
	return count

func _complete_wave() -> void:
	is_wave_active = false
	wave_timer = Constants.WAVE_INTERVAL
	emit_signal("wave_completed", current_wave)
	
	print("[WaveManager] 第 %d 波完成！下一波倒计时: %.1f秒" % [current_wave, wave_timer])

func get_wave_countdown() -> float:
	if is_wave_active:
		return 0.0
	return wave_timer

func get_enemies_remaining() -> int:
	return enemies_to_spawn - enemies_spawned + GameManager.enemies.size()
