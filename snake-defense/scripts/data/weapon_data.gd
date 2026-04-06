extends Resource
class_name WeaponData
## 武器数据类

@export var weapon_type: Constants.WeaponType = Constants.WeaponType.MACHINE_GUN
@export var quality: Constants.Quality = Constants.Quality.COMMON

var damage: float:
	get:
		var base_stats = Constants.WEAPON_BASE_STATS[weapon_type]
		var multiplier = Constants.QUALITY_DAMAGE_MULTIPLIER[quality]
		return base_stats["damage"] * multiplier

var attack_speed: float:
	get:
		return Constants.WEAPON_BASE_STATS[weapon_type]["attack_speed"]

var attack_range: float:
	get:
		return Constants.WEAPON_BASE_STATS[weapon_type]["range"]

var bullet_speed: float:
	get:
		var stats = Constants.WEAPON_BASE_STATS[weapon_type]
		return stats.get("bullet_speed", 400.0)

var quality_color: Color:
	get:
		return Constants.QUALITY_COLORS[quality]

var icon: String:
	get:
		return Constants.WEAPON_ICONS[weapon_type]

var weapon_name: String:
	get:
		var quality_name = Constants.QUALITY_NAMES[quality]
		var type_name = Constants.WEAPON_NAMES[weapon_type]
		return "%s %s" % [quality_name, type_name]

func _init(type: Constants.WeaponType = Constants.WeaponType.MACHINE_GUN, 
		   qual: Constants.Quality = Constants.Quality.COMMON) -> void:
	weapon_type = type
	quality = qual

func can_merge_with(other: WeaponData) -> bool:
	if other == null:
		return false
	# 相同类型、相同品质，且品质未达到最高
	return weapon_type == other.weapon_type and \
		   quality == other.quality and \
		   quality < Constants.Quality.LEGENDARY

func merge() -> WeaponData:
	# 返回升级后的武器数据
	if quality >= Constants.Quality.LEGENDARY:
		return self.clone()
	var new_data = WeaponData.new(weapon_type, quality + 1)
	return new_data

func clone() -> WeaponData:
	return WeaponData.new(weapon_type, quality)

static func create_random(max_quality: Constants.Quality = Constants.Quality.RARE) -> WeaponData:
	var types = Constants.WeaponType.values()
	var random_type = types[randi() % types.size()]
	
	# 品质权重：越低品质越容易出现
	var quality_weights = [50, 30, 15, 4, 1]
	var total_weight = 0
	for i in range(max_quality + 1):
		total_weight += quality_weights[i]
	
	var roll = randi() % total_weight
	var cumulative = 0
	var random_quality = Constants.Quality.COMMON
	
	for i in range(max_quality + 1):
		cumulative += quality_weights[i]
		if roll < cumulative:
			random_quality = i
			break
	
	return WeaponData.new(random_type, random_quality)
