extends Node
## 游戏管理器 - 全局状态管理

signal game_started
signal game_over(score: int)
signal game_paused(is_paused: bool)
signal wave_started(wave_number: int)
signal score_changed(new_score: int)
signal base_hp_changed(current_hp: float, max_hp: float)

var is_game_running: bool = false
var is_paused: bool = false
var current_wave: int = 0
var score: int = 0
var base_hp: float = Constants.BASE_HP
var max_base_hp: float = Constants.BASE_HP

# 游戏对象引用
var snake: Node2D = null
var base: Node2D = null
var towers: Array[Node2D] = []
var enemies: Array[Node2D] = []
var pickups: Array[Node2D] = []

# A* 寻路网格
var astar_grid: AStarGrid2D = null
var grid_size: Vector2i = Vector2i(
	Constants.GAME_WIDTH / Constants.GRID_SIZE,
	Constants.GAME_HEIGHT / Constants.GRID_SIZE
)

func _ready() -> void:
	_init_astar()

func _init_astar() -> void:
	astar_grid = AStarGrid2D.new()
	astar_grid.region = Rect2i(0, 0, grid_size.x, grid_size.y)
	astar_grid.cell_size = Vector2(Constants.GRID_SIZE, Constants.GRID_SIZE)
	astar_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	astar_grid.update()

func start_game() -> void:
	is_game_running = true
	is_paused = false
	current_wave = 0
	score = 0
	base_hp = Constants.BASE_HP
	max_base_hp = Constants.BASE_HP
	
	# 注意：不要清除 base 和 snake，它们在场景加载时设置
	towers.clear()
	enemies.clear()
	pickups.clear()
	
	_init_astar()
	
	# 如果基地已存在，重新设置其网格占用
	if base:
		var grid_pos = world_to_grid(base.global_position)
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				set_grid_solid(grid_pos + Vector2i(dx, dy), true)
		print("[GameManager] 基地位置: %s, 网格: %s" % [base.global_position, grid_pos])
	else:
		print("[GameManager] 警告: 基地未找到!")
	
	emit_signal("game_started")
	emit_signal("score_changed", score)
	emit_signal("base_hp_changed", base_hp, max_base_hp)
	
	print("[GameManager] 游戏开始, base=%s" % (base != null))

func end_game() -> void:
	is_game_running = false
	emit_signal("game_over", score)
	print("[GameManager] 游戏结束，得分: %d" % score)

func toggle_pause() -> void:
	if not is_game_running:
		return
	is_paused = not is_paused
	get_tree().paused = is_paused
	emit_signal("game_paused", is_paused)
	print("[GameManager] 游戏%s" % ("暂停" if is_paused else "继续"))

func add_score(amount: int) -> void:
	score += amount
	emit_signal("score_changed", score)

func damage_base(amount: float) -> void:
	base_hp = max(0, base_hp - amount)
	emit_signal("base_hp_changed", base_hp, max_base_hp)
	
	if base_hp <= 0:
		end_game()

func start_wave(wave_number: int) -> void:
	current_wave = wave_number
	emit_signal("wave_started", wave_number)
	print("[GameManager] 第 %d 波开始" % wave_number)

# 网格坐标转换
func world_to_grid(world_pos: Vector2) -> Vector2i:
	return Vector2i(
		int(world_pos.x / Constants.GRID_SIZE),
		int(world_pos.y / Constants.GRID_SIZE)
	)

func grid_to_world(grid_pos: Vector2i) -> Vector2:
	return Vector2(
		grid_pos.x * Constants.GRID_SIZE + Constants.GRID_SIZE / 2.0,
		grid_pos.y * Constants.GRID_SIZE + Constants.GRID_SIZE / 2.0
	)

func is_grid_walkable(grid_pos: Vector2i) -> bool:
	if grid_pos.x < 0 or grid_pos.x >= grid_size.x:
		return false
	if grid_pos.y < 0 or grid_pos.y >= grid_size.y:
		return false
	return not astar_grid.is_point_solid(grid_pos)

func set_grid_solid(grid_pos: Vector2i, solid: bool) -> void:
	if grid_pos.x >= 0 and grid_pos.x < grid_size.x:
		if grid_pos.y >= 0 and grid_pos.y < grid_size.y:
			astar_grid.set_point_solid(grid_pos, solid)

func get_path_to_base(from_pos: Vector2) -> PackedVector2Array:
	if base == null:
		return PackedVector2Array()
	
	var from_grid = world_to_grid(from_pos)
	var to_grid = world_to_grid(base.global_position)
	
	# 确保起点和终点在有效范围内
	from_grid.x = clampi(from_grid.x, 0, grid_size.x - 1)
	from_grid.y = clampi(from_grid.y, 0, grid_size.y - 1)
	to_grid.x = clampi(to_grid.x, 0, grid_size.x - 1)
	to_grid.y = clampi(to_grid.y, 0, grid_size.y - 1)
	
	# 如果起点被占用，寻找附近可用的点
	if astar_grid.is_point_solid(from_grid):
		var found = false
		for radius in range(1, 5):
			for dx in range(-radius, radius + 1):
				for dy in range(-radius, radius + 1):
					var check = from_grid + Vector2i(dx, dy)
					if check.x >= 0 and check.x < grid_size.x and check.y >= 0 and check.y < grid_size.y:
						if not astar_grid.is_point_solid(check):
							from_grid = check
							found = true
							break
				if found:
					break
			if found:
				break
	
	# 临时将目标点设为可通行（基地位置）
	var target_was_solid = astar_grid.is_point_solid(to_grid)
	if target_was_solid:
		astar_grid.set_point_solid(to_grid, false)
	
	var path = astar_grid.get_point_path(from_grid, to_grid)
	
	# 恢复目标点状态
	if target_was_solid:
		astar_grid.set_point_solid(to_grid, true)
	
	# 转换为世界坐标
	var world_path = PackedVector2Array()
	for point in path:
		world_path.append(point * Constants.GRID_SIZE + Vector2(Constants.GRID_SIZE / 2.0, Constants.GRID_SIZE / 2.0))
	
	return world_path

# 注册/注销游戏对象
func register_tower(tower: Node2D) -> void:
	if tower not in towers:
		towers.append(tower)
		var grid_pos = world_to_grid(tower.global_position)
		set_grid_solid(grid_pos, true)
		print("[GameManager] 注册炮塔于 %s" % grid_pos)

func unregister_tower(tower: Node2D) -> void:
	if tower in towers:
		towers.erase(tower)
		var grid_pos = world_to_grid(tower.global_position)
		set_grid_solid(grid_pos, false)

func register_enemy(enemy: Node2D) -> void:
	if enemy not in enemies:
		enemies.append(enemy)

func unregister_enemy(enemy: Node2D) -> void:
	enemies.erase(enemy)

func register_pickup(pickup: Node2D) -> void:
	if pickup not in pickups:
		pickups.append(pickup)

func unregister_pickup(pickup: Node2D) -> void:
	pickups.erase(pickup)

# 获取范围内的敌人
func get_enemies_in_range(pos: Vector2, range_radius: float) -> Array[Node2D]:
	var result: Array[Node2D] = []
	for enemy in enemies:
		if is_instance_valid(enemy):
			if pos.distance_to(enemy.global_position) <= range_radius:
				result.append(enemy)
	return result

# 获取最近的敌人
func get_nearest_enemy(pos: Vector2, max_range: float = -1) -> Node2D:
	var nearest: Node2D = null
	var nearest_dist: float = INF
	
	for enemy in enemies:
		if is_instance_valid(enemy):
			var dist = pos.distance_to(enemy.global_position)
			if dist < nearest_dist:
				if max_range < 0 or dist <= max_range:
					nearest = enemy
					nearest_dist = dist
	
	return nearest

# 屏幕环绕
func wrap_position(pos: Vector2) -> Vector2:
	var wrapped = pos
	if wrapped.x < 0:
		wrapped.x += Constants.GAME_WIDTH
	elif wrapped.x > Constants.GAME_WIDTH:
		wrapped.x -= Constants.GAME_WIDTH
	if wrapped.y < 0:
		wrapped.y += Constants.GAME_HEIGHT
	elif wrapped.y > Constants.GAME_HEIGHT:
		wrapped.y -= Constants.GAME_HEIGHT
	return wrapped
