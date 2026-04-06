extends CharacterBody2D
class_name SnakeHead
## 贪食蛇头部

signal pickup_collected(weapon_data: WeaponData)
signal place_tower_requested

@export var speed: float = Constants.SNAKE_SPEED
@export var size: float = Constants.SNAKE_HEAD_SIZE

var move_direction: Vector2 = Vector2.ZERO
var body_segments: Array[Node2D] = []

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var pickup_area: Area2D = $PickupArea

func _ready() -> void:
	_setup_visuals()
	_setup_collision()
	pickup_area.body_entered.connect(_on_pickup_area_body_entered)

func _setup_visuals() -> void:
	queue_redraw()

func _setup_collision() -> void:
	var shape = CircleShape2D.new()
	shape.radius = size / 2.0
	collision_shape.shape = shape
	
	# 设置拾取区域
	var pickup_shape = CircleShape2D.new()
	pickup_shape.radius = size / 2.0 + 5.0
	$PickupArea/CollisionShape2D.shape = pickup_shape

func _draw() -> void:
	# 绘制蛇头 - 圆形带眼睛
	var head_color = Constants.UI_ACCENT_COLOR
	draw_circle(Vector2.ZERO, size / 2.0, head_color)
	
	# 眼睛
	var eye_offset = size / 4.0
	var eye_size = size / 8.0
	draw_circle(Vector2(-eye_offset, -eye_offset), eye_size, Color.WHITE)
	draw_circle(Vector2(eye_offset, -eye_offset), eye_size, Color.WHITE)
	draw_circle(Vector2(-eye_offset, -eye_offset), eye_size / 2.0, Color.BLACK)
	draw_circle(Vector2(eye_offset, -eye_offset), eye_size / 2.0, Color.BLACK)

func _physics_process(delta: float) -> void:
	if not GameManager.is_game_running or GameManager.is_paused:
		return
	
	_handle_input()
	_move(delta)
	_update_body_positions()

func _handle_input() -> void:
	var input_dir = Vector2.ZERO
	
	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	
	if input_dir != Vector2.ZERO:
		move_direction = input_dir.normalized()
	
	if Input.is_action_just_pressed("place_tower"):
		emit_signal("place_tower_requested")

func _move(delta: float) -> void:
	if move_direction == Vector2.ZERO:
		return
	
	# 直接移动位置，不使用 move_and_slide 避免边界碰撞
	global_position += move_direction * speed * delta
	
	# 屏幕环绕
	global_position = GameManager.wrap_position(global_position)
	
	# 更新朝向
	if move_direction != Vector2.ZERO:
		rotation = move_direction.angle() + PI / 2.0

func _update_body_positions() -> void:
	if body_segments.is_empty():
		return
	
	var prev_pos = global_position
	var prev_rot = rotation
	
	for segment in body_segments:
		if is_instance_valid(segment):
			var target_pos = prev_pos - (prev_pos - segment.global_position).normalized() * Constants.SNAKE_BODY_SPACING
			
			# 处理屏幕环绕时的位置跳跃
			var diff = prev_pos - segment.global_position
			if abs(diff.x) > Constants.GAME_WIDTH / 2:
				if diff.x > 0:
					target_pos.x = prev_pos.x - Constants.SNAKE_BODY_SPACING
				else:
					target_pos.x = prev_pos.x + Constants.SNAKE_BODY_SPACING
			if abs(diff.y) > Constants.GAME_HEIGHT / 2:
				if diff.y > 0:
					target_pos.y = prev_pos.y - Constants.SNAKE_BODY_SPACING
				else:
					target_pos.y = prev_pos.y + Constants.SNAKE_BODY_SPACING
			
			segment.global_position = segment.global_position.lerp(target_pos, 0.3)
			segment.global_position = GameManager.wrap_position(segment.global_position)
			
			# 朝向前一节
			var dir_to_prev = (prev_pos - segment.global_position)
			if dir_to_prev.length() > 1:
				segment.rotation = dir_to_prev.angle() + PI / 2.0
			
			prev_pos = segment.global_position
			prev_rot = segment.rotation

func add_body_segment(segment: Node2D) -> void:
	body_segments.append(segment)

func remove_last_segment() -> Node2D:
	if body_segments.is_empty():
		return null
	return body_segments.pop_back()

func get_last_segment() -> Node2D:
	if body_segments.is_empty():
		return null
	return body_segments.back()

func get_tail_position() -> Vector2:
	if body_segments.is_empty():
		return global_position - move_direction.normalized() * Constants.SNAKE_BODY_SPACING
	return body_segments.back().global_position

func _on_pickup_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("pickup"):
		var pickup = body as Pickup
		if pickup and pickup.weapon_data:
			emit_signal("pickup_collected", pickup.weapon_data)
			pickup.collect()
