extends CanvasLayer
class_name HUD
## 游戏界面 HUD

@onready var score_label: Label = $TopBar/ScoreLabel
@onready var wave_label: Label = $TopBar/WaveLabel
@onready var hp_bar: ProgressBar = $TopBar/HPBar
@onready var countdown_label: Label = $CenterContainer/CountdownLabel
@onready var body_count_label: Label = $BottomBar/BodyCountLabel

var wave_manager: WaveManager = null

func _ready() -> void:
	GameManager.score_changed.connect(_on_score_changed)
	GameManager.base_hp_changed.connect(_on_base_hp_changed)
	GameManager.wave_started.connect(_on_wave_started)
	
	_update_score(0)
	_update_hp(Constants.BASE_HP, Constants.BASE_HP)
	countdown_label.visible = false

func _process(_delta: float) -> void:
	_update_countdown()
	_update_body_count()

func _on_score_changed(new_score: int) -> void:
	_update_score(new_score)

func _on_base_hp_changed(current_hp: float, max_hp: float) -> void:
	_update_hp(current_hp, max_hp)

func _on_wave_started(wave_number: int) -> void:
	wave_label.text = "波次: %d" % wave_number
	
	# 显示波次开始提示
	countdown_label.text = "第 %d 波!" % wave_number
	countdown_label.visible = true
	
	var tween = create_tween()
	tween.tween_property(countdown_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(1.0)
	tween.tween_property(countdown_label, "modulate:a", 0.0, 0.3)
	tween.tween_callback(func(): countdown_label.visible = false)

func _update_score(score: int) -> void:
	score_label.text = "得分: %d" % score

func _update_hp(current_hp: float, max_hp: float) -> void:
	hp_bar.max_value = max_hp
	hp_bar.value = current_hp
	
	# 根据血量改变颜色
	var hp_percent = current_hp / max_hp
	if hp_percent > 0.5:
		hp_bar.modulate = Constants.UI_SUCCESS_COLOR
	elif hp_percent > 0.25:
		hp_bar.modulate = Color.YELLOW
	else:
		hp_bar.modulate = Constants.UI_DANGER_COLOR

func _update_countdown() -> void:
	if wave_manager == null:
		return
	
	var countdown = wave_manager.get_wave_countdown()
	if countdown > 0:
		if wave_manager.current_wave == 0:
			countdown_label.text = "第一波到来: %.0f秒" % countdown
		else:
			countdown_label.text = "下一波: %.0f秒" % countdown
		countdown_label.visible = true
		countdown_label.modulate.a = 1.0
	else:
		# 波次进行中时隐藏倒计时
		if wave_manager.is_wave_active:
			countdown_label.visible = false

func _update_body_count() -> void:
	if GameManager.snake:
		var count = GameManager.snake.get_body_count()
		body_count_label.text = "身体节数: %d" % count

func set_wave_manager(wm: WaveManager) -> void:
	wave_manager = wm
