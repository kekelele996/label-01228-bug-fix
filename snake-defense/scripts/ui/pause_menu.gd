extends CanvasLayer
class_name PauseMenu
## 暂停菜单

signal resume_requested
signal restart_requested
signal quit_requested

@onready var resume_button: Button = $Panel/VBoxContainer/ResumeButton
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	GameManager.game_paused.connect(_on_game_paused)
	
	resume_button.pressed.connect(_on_resume_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and GameManager.is_game_running:
		GameManager.toggle_pause()

func _on_game_paused(is_paused: bool) -> void:
	visible = is_paused

func _on_resume_pressed() -> void:
	GameManager.toggle_pause()

func _on_restart_pressed() -> void:
	GameManager.is_paused = false
	get_tree().paused = false
	visible = false
	emit_signal("restart_requested")

func _on_quit_pressed() -> void:
	GameManager.is_paused = false
	get_tree().paused = false
	emit_signal("quit_requested")
