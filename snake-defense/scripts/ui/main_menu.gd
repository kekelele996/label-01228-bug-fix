extends CanvasLayer
class_name MainMenu
## 主菜单

signal start_game_requested

@onready var title_label: Label = $Panel/VBoxContainer/TitleLabel
@onready var start_button: Button = $Panel/VBoxContainer/StartButton
@onready var quit_button: Button = $Panel/VBoxContainer/QuitButton
@onready var instructions_label: Label = $Panel/VBoxContainer/InstructionsLabel

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	
	# 标题动画
	_animate_title()

func _animate_title() -> void:
	var tween = create_tween().set_loops()
	tween.tween_property(title_label, "modulate", Constants.UI_ACCENT_COLOR, 1.0)
	tween.tween_property(title_label, "modulate", Color.WHITE, 1.0)

func _on_start_pressed() -> void:
	emit_signal("start_game_requested")

func _on_quit_pressed() -> void:
	get_tree().quit()

func show_menu() -> void:
	visible = true

func hide_menu() -> void:
	visible = false
