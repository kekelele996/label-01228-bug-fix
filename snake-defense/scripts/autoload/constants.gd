extends Node
## 全局常量定义

# 游戏区域
const GAME_WIDTH: int = 1280
const GAME_HEIGHT: int = 720
const GRID_SIZE: int = 40

# 品质颜色
enum Quality { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

const QUALITY_COLORS: Dictionary = {
	Quality.COMMON: Color("#CCCCCC"),
	Quality.UNCOMMON: Color("#4CAF50"),
	Quality.RARE: Color("#2196F3"),
	Quality.EPIC: Color("#9C27B0"),
	Quality.LEGENDARY: Color("#FF9800")
}

const QUALITY_NAMES: Dictionary = {
	Quality.COMMON: "普通",
	Quality.UNCOMMON: "优秀",
	Quality.RARE: "稀有",
	Quality.EPIC: "史诗",
	Quality.LEGENDARY: "传说"
}

const QUALITY_DAMAGE_MULTIPLIER: Dictionary = {
	Quality.COMMON: 1.0,
	Quality.UNCOMMON: 1.5,
	Quality.RARE: 2.0,
	Quality.EPIC: 3.0,
	Quality.LEGENDARY: 5.0
}

# 武器类型
enum WeaponType { MACHINE_GUN, ROCKET, ICE, LIGHTNING }

const WEAPON_ICONS: Dictionary = {
	WeaponType.MACHINE_GUN: "🔫",
	WeaponType.ROCKET: "🚀",
	WeaponType.ICE: "❄️",
	WeaponType.LIGHTNING: "⚡"
}

const WEAPON_NAMES: Dictionary = {
	WeaponType.MACHINE_GUN: "机枪塔",
	WeaponType.ROCKET: "火箭塔",
	WeaponType.ICE: "冰冻塔",
	WeaponType.LIGHTNING: "电击塔"
}

# 武器基础属性
const WEAPON_BASE_STATS: Dictionary = {
	WeaponType.MACHINE_GUN: {
		"damage": 10.0,
		"attack_speed": 0.2,
		"range": 150.0,
		"bullet_speed": 600.0
	},
	WeaponType.ROCKET: {
		"damage": 50.0,
		"attack_speed": 1.5,
		"range": 200.0,
		"bullet_speed": 300.0,
		"explosion_radius": 60.0
	},
	WeaponType.ICE: {
		"damage": 5.0,
		"attack_speed": 1.0,
		"range": 120.0,
		"bullet_speed": 400.0,
		"slow_percent": 0.5,
		"slow_duration": 2.0
	},
	WeaponType.LIGHTNING: {
		"damage": 25.0,
		"attack_speed": 0.8,
		"range": 180.0,
		"chain_count": 3,
		"chain_range": 100.0
	}
}

# 蛇的属性
const SNAKE_SPEED: float = 200.0
const SNAKE_HEAD_SIZE: float = 32.0
const SNAKE_BODY_SIZE: float = 28.0
const SNAKE_BODY_SPACING: float = 36.0

# 敌人属性
enum EnemyType { NORMAL, FAST, TANK, BOSS }

const ENEMY_STATS: Dictionary = {
	EnemyType.NORMAL: {
		"hp": 50.0,
		"speed": 80.0,
		"damage": 10.0,
		"reward": 10
	},
	EnemyType.FAST: {
		"hp": 30.0,
		"speed": 150.0,
		"damage": 5.0,
		"reward": 15
	},
	EnemyType.TANK: {
		"hp": 200.0,
		"speed": 40.0,
		"damage": 25.0,
		"reward": 30
	},
	EnemyType.BOSS: {
		"hp": 1000.0,
		"speed": 60.0,
		"damage": 50.0,
		"reward": 100
	}
}

const ENEMY_COLORS: Dictionary = {
	EnemyType.NORMAL: Color("#E74C3C"),
	EnemyType.FAST: Color("#F39C12"),
	EnemyType.TANK: Color("#8E44AD"),
	EnemyType.BOSS: Color("#C0392B")
}

# 基地属性
const BASE_HP: float = 100.0
const BASE_SIZE: float = 80.0

# UI 颜色
const UI_BG_COLOR: Color = Color("#2D3436")
const UI_ACCENT_COLOR: Color = Color("#00CEC9")
const UI_DANGER_COLOR: Color = Color("#FF7675")
const UI_SUCCESS_COLOR: Color = Color("#55EFC4")
const UI_TEXT_COLOR: Color = Color("#DFE6E9")

# 波次配置
const WAVE_INTERVAL: float = 30.0
const SPAWN_INTERVAL: float = 1.0
const PICKUP_SPAWN_INTERVAL: float = 5.0
const MAX_PICKUPS: int = 10
