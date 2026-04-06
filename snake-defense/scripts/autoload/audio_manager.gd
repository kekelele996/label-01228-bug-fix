extends Node
## 音频管理器

var sfx_volume: float = 1.0
var music_volume: float = 0.8

func play_sfx(sfx_name: String) -> void:
	# 预留音效播放接口
	pass

func play_music(music_name: String) -> void:
	# 预留音乐播放接口
	pass

func stop_music() -> void:
	pass

func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)

func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
