extends CanvasLayer
class_name GameOverUI
## 游戏结束界面

signal restart_requested
signal quit_requested

@onready var score_label: Label = $Panel/VBoxContainer/ScoreLabel
@onready var wave_label: Label = $Panel/VBoxContainer/WaveLabel
@onready var restart_button: Button = $Panel/VBoxContainer/RestartButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton

func _ready() -> void:
	visible = false
	GameManager.game_over.connect(_on_game_over)
	
	restart_button.pressed.connect(_on_restart_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

func _on_game_over(final_score: int) -> void:
	score_label.text = "最终得分: %d" % final_score
	wave_label.text = "到达波次: %d" % GameManager.current_wave
	
	visible = true
	
	# 淡入动画 - 对 Panel 进行动画
	var panel = $Panel
	panel.modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.3)

func _on_restart_pressed() -> void:
	visible = false
	emit_signal("restart_requested")

func _on_quit_pressed() -> void:
	emit_signal("quit_requested")

func hide_ui() -> void:
	visible = false
