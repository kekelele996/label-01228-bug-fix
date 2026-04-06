extends Node2D
class_name Snake
## 贪食蛇主控制器

signal tower_placed(position: Vector2, weapon_data: WeaponData)
signal weapon_merged(new_weapon: WeaponData)

@export var snake_head_scene: PackedScene
@export var snake_body_scene: PackedScene

var head: SnakeHead = null

func _ready() -> void:
	_spawn_head()
	GameManager.snake = self

func _spawn_head() -> void:
	head = snake_head_scene.instantiate() as SnakeHead
	head.global_position = Vector2(Constants.GAME_WIDTH / 2.0, Constants.GAME_HEIGHT / 2.0)
	add_child(head)
	
	head.pickup_collected.connect(_on_pickup_collected)
	head.place_tower_requested.connect(_on_place_tower_requested)

func _on_pickup_collected(weapon_data: WeaponData) -> void:
	# 检查是否可以与最后一节身体合成
	var last_segment = head.get_last_segment()
	
	if last_segment and last_segment is SnakeBody:
		var last_body = last_segment as SnakeBody
		if last_body.weapon_data and last_body.weapon_data.can_merge_with(weapon_data):
			# 合成升级
			last_body.upgrade_weapon()
			emit_signal("weapon_merged", last_body.weapon_data)
			print("[Snake] 武器合成: %s" % last_body.weapon_data.weapon_name)
			return
	
	# 无法合成，添加新身体节段
	_add_body_segment(weapon_data)

func _add_body_segment(weapon_data: WeaponData) -> void:
	var body = snake_body_scene.instantiate() as SnakeBody
	body.set_weapon(weapon_data)
	
	# 设置初始位置
	var spawn_pos = head.get_tail_position()
	body.global_position = spawn_pos
	body.segment_index = head.body_segments.size()
	
	add_child(body)
	head.add_body_segment(body)
	
	print("[Snake] 添加身体节段: %s" % weapon_data.weapon_name)

func _on_place_tower_requested() -> void:
	var last_segment = head.remove_last_segment()
	
	if last_segment == null:
		print("[Snake] 没有可放置的身体节段")
		return
	
	if last_segment is SnakeBody:
		var body = last_segment as SnakeBody
		if body.weapon_data:
			var place_pos = _get_valid_tower_position(body.global_position)
			emit_signal("tower_placed", place_pos, body.weapon_data)
			print("[Snake] 放置炮塔: %s 于 %s" % [body.weapon_data.weapon_name, place_pos])
	
	last_segment.queue_free()

func _get_valid_tower_position(pos: Vector2) -> Vector2:
	# 对齐到网格
	var grid_pos = GameManager.world_to_grid(pos)
	var world_pos = GameManager.grid_to_world(grid_pos)
	
	# 检查位置是否可用
	if not GameManager.is_grid_walkable(grid_pos):
		# 寻找附近可用位置
		for dx in range(-2, 3):
			for dy in range(-2, 3):
				var check_pos = grid_pos + Vector2i(dx, dy)
				if GameManager.is_grid_walkable(check_pos):
					return GameManager.grid_to_world(check_pos)
	
	return world_pos

func get_body_count() -> int:
	return head.body_segments.size() if head else 0
