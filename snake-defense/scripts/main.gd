extends Node2D
## 主场景控制器

@onready var main_menu: MainMenu = $MainMenu
@onready var game_container: Node2D = $GameContainer

var game_scene: PackedScene = preload("res://scenes/game.tscn")
var current_game: Node2D = null

func _ready() -> void:
	main_menu.start_game_requested.connect(_on_start_game)
	_show_main_menu()

func _show_main_menu() -> void:
	main_menu.show_menu()
	game_container.visible = false
	
	if current_game:
		current_game.queue_free()
		current_game = null

func _on_start_game() -> void:
	main_menu.hide_menu()
	game_container.visible = true
	
	_load_game()

func _load_game() -> void:
	if current_game:
		current_game.queue_free()
		await get_tree().process_frame
	
	current_game = game_scene.instantiate()
	game_container.add_child(current_game)
	
	# 先连接游戏内信号（设置 spawn_manager 引用）
	_connect_game_signals()
	
	# 等待一帧确保所有节点都准备好
	await get_tree().process_frame
	
	# 再启动游戏
	GameManager.start_game()

func _connect_game_signals() -> void:
	if current_game == null:
		return
	
	# 获取游戏内组件
	var snake = current_game.get_node_or_null("Snake")
	var spawn_manager = current_game.get_node_or_null("SpawnManager")
	var wave_manager = current_game.get_node_or_null("WaveManager")
	var hud = current_game.get_node_or_null("HUD")
	var game_over_ui = current_game.get_node_or_null("GameOverUI")
	var pause_menu = current_game.get_node_or_null("PauseMenu")
	
	# 连接蛇的信号
	if snake:
		snake.tower_placed.connect(_on_tower_placed)
	
	# 设置波次管理器引用
	if wave_manager and spawn_manager:
		wave_manager.spawn_manager = spawn_manager
	
	# 设置 HUD 的波次管理器引用
	if hud and wave_manager:
		hud.set_wave_manager(wave_manager)
	
	# 连接 UI 信号
	if game_over_ui:
		game_over_ui.restart_requested.connect(_on_restart_game)
		game_over_ui.quit_requested.connect(_on_quit_to_menu)
	
	if pause_menu:
		pause_menu.restart_requested.connect(_on_restart_game)
		pause_menu.quit_requested.connect(_on_quit_to_menu)

func _on_tower_placed(pos: Vector2, weapon_data: WeaponData) -> void:
	var tower_scene = preload("res://scenes/entities/tower.tscn")
	var tower = tower_scene.instantiate() as Tower
	tower.global_position = pos
	tower.setup(weapon_data)
	
	var towers_container = current_game.get_node_or_null("Towers")
	if towers_container:
		towers_container.add_child(tower)
	else:
		current_game.add_child(tower)

func _on_restart_game() -> void:
	_load_game()

func _on_quit_to_menu() -> void:
	_show_main_menu()
