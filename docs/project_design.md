# Snake Defense - 项目设计文档

## 系统架构

```mermaid
flowchart TD
    subgraph Core["核心系统"]
        GM[GameManager] --> SM[SpawnManager]
        GM --> WM[WaveManager]
        GM --> UI[UIManager]
    end
    
    subgraph Entities["游戏实体"]
        Snake[Snake 贪食蛇] --> Head[SnakeHead]
        Snake --> Body[SnakeBody]
        Body --> Weapon[WeaponData]
        
        Tower[Tower 炮塔] --> Weapon
        Enemy[Enemy 敌人] --> AStar[A* Pathfinding]
        
        Pickup[Pickup 道具] --> Weapon
    end
    
    subgraph Systems["游戏系统"]
        Combat[CombatSystem] --> Bullet[Bullet]
        Combat --> Damage[DamageSystem]
        Merge[MergeSystem] --> Quality[QualityUpgrade]
        Path[PathfindingSystem] --> Grid[GridMap]
    end
    
    GM --> Snake
    GM --> Tower
    GM --> Enemy
    SM --> Pickup
    WM --> Enemy
```

## 数据结构

```mermaid
erDiagram
    WEAPON_DATA {
        int id PK
        string type "机枪/火箭/冰冻/电击"
        int quality "0-4 品质等级"
        float damage "伤害值"
        float attack_speed "攻击速度"
        float range "攻击范围"
    }
    
    SNAKE {
        int id PK
        Vector2 position "位置"
        Vector2 direction "方向"
        float speed "移动速度"
    }
    
    SNAKE_BODY {
        int id PK
        int snake_id FK
        int weapon_id FK
        int index "身体索引"
        bool is_active "是否激活"
    }
    
    TOWER {
        int id PK
        int weapon_id FK
        Vector2 position "位置"
        bool is_active "是否激活"
    }
    
    ENEMY {
        int id PK
        string type "敌人类型"
        float hp "生命值"
        float speed "移动速度"
        Vector2 position "位置"
    }
    
    SNAKE ||--o{ SNAKE_BODY : has
    SNAKE_BODY ||--|| WEAPON_DATA : contains
    TOWER ||--|| WEAPON_DATA : uses
```

## 品质系统

| 等级 | 名称 | 颜色 | 伤害倍率 |
|------|------|------|----------|
| 0 | Common | #CCCCCC | 1.0x |
| 1 | Uncommon | #4CAF50 | 1.5x |
| 2 | Rare | #2196F3 | 2.0x |
| 3 | Epic | #9C27B0 | 3.0x |
| 4 | Legendary | #FF9800 | 5.0x |

## 炮塔类型

| 类型 | 图标 | 基础伤害 | 攻速 | 范围 | 特殊效果 |
|------|------|----------|------|------|----------|
| MachineGun | 🔫 | 10 | 0.2s | 150 | 无 |
| Rocket | 🚀 | 50 | 1.5s | 200 | 范围伤害 |
| Ice | ❄️ | 5 | 1.0s | 120 | 减速50% |
| Lightning | ⚡ | 25 | 0.8s | 180 | 链式3目标 |

## UI/UX 规范

### 配色方案
- 主色调: `#2D3436` (深灰背景)
- 强调色: `#00CEC9` (青色)
- 危险色: `#FF7675` (红色)
- 成功色: `#55EFC4` (绿色)

### 字体
- 主字体: Godot 默认字体
- 大小: 标题 32px, 正文 16px, 小字 12px

### 卡片样式
- 圆角: 8px
- 阴影: 2px offset, 4px blur
- 边距: 8px / 16px / 24px

## 文件结构

```
snake-defense/
├── project.godot
├── assets/
│   ├── fonts/
│   ├── sprites/
│   └── audio/
├── scenes/
│   ├── main.tscn
│   ├── game.tscn
│   ├── ui/
│   │   ├── hud.tscn
│   │   ├── game_over.tscn
│   │   └── pause_menu.tscn
│   ├── entities/
│   │   ├── snake_head.tscn
│   │   ├── snake_body.tscn
│   │   ├── tower.tscn
│   │   ├── enemy.tscn
│   │   ├── pickup.tscn
│   │   └── bullet.tscn
│   └── effects/
│       └── explosion.tscn
├── scripts/
│   ├── autoload/
│   │   ├── game_manager.gd
│   │   ├── audio_manager.gd
│   │   └── constants.gd
│   ├── entities/
│   │   ├── snake.gd
│   │   ├── snake_head.gd
│   │   ├── snake_body.gd
│   │   ├── tower.gd
│   │   ├── enemy.gd
│   │   ├── pickup.gd
│   │   └── bullet.gd
│   ├── systems/
│   │   ├── pathfinding.gd
│   │   ├── spawn_manager.gd
│   │   └── wave_manager.gd
│   ├── data/
│   │   └── weapon_data.gd
│   └── ui/
│       ├── hud.gd
│       └── game_over.gd
└── resources/
    └── weapons/
        ├── machine_gun.tres
        ├── rocket.tres
        ├── ice.tres
        └── lightning.tres
```
