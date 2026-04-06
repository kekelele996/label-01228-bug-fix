# 🐍 Snake Defense - 贪食蛇塔防

## How to Run

### Windows

1. 下载并安装 [Godot 4.2+](https://godotengine.org/download/windows/)
   - 选择 "Godot Engine - Standard" 版本
   - 下载 `.exe` 文件，无需安装，直接运行

2. 启动 Godot Engine

3. 导入项目
   - 点击 "Import" 按钮
   - 浏览到项目目录，选择 `snake-defense/project.godot`
   - 点击 "Import & Edit"

4. 运行游戏
   - 按 `F5` 或点击右上角的 "▶" 按钮

### macOS

1. 下载并安装 [Godot 4.2+](https://godotengine.org/download/macos/)
   - 下载 `.dmg` 文件
   - 打开 DMG，将 Godot 拖入 Applications 文件夹

2. 首次运行可能需要允许权限
   ```bash
   # 如果提示无法打开，在终端执行：
   xattr -cr /Applications/Godot.app
   ```

3. 启动 Godot Engine

4. 导入项目
   - 点击 "Import" 按钮
   - 浏览到项目目录，选择 `snake-defense/project.godot`
   - 点击 "Import & Edit"

5. 运行游戏
   - 按 `Cmd + B` 或点击右上角的 "▶" 按钮

### Linux

1. 下载 [Godot 4.2+](https://godotengine.org/download/linux/)
   ```bash
   # 或使用包管理器
   # Ubuntu/Debian
   sudo apt install godot4
   
   # Arch Linux
   sudo pacman -S godot
   
   # Flatpak (通用)
   flatpak install flathub org.godotengine.Godot
   ```

2. 解压并添加执行权限
   ```bash
   chmod +x Godot_v4.2-stable_linux.x86_64
   ```

3. 启动 Godot
   ```bash
   ./Godot_v4.2-stable_linux.x86_64
   ```

4. 导入项目
   - 点击 "Import" 按钮
   - 浏览到项目目录，选择 `snake-defense/project.godot`
   - 点击 "Import & Edit"

5. 运行游戏
   - 按 `F5` 或点击右上角的 "▶" 按钮

### 命令行运行（所有平台）

```bash
# Windows (PowerShell)
& "C:\path\to\Godot.exe" --path "snake-defense" --main-scene

# macOS
/Applications/Godot.app/Contents/MacOS/Godot --path "snake-defense"

# Linux
./Godot --path "snake-defense"
```

## Services

| 服务 | 说明 |
|------|------|
| Godot Game | 本地运行，无需服务器 |

## 测试账号

无需账号，单机游戏直接运行

## 题目内容

用 Godot 4 游戏引擎，设计一个贪食蛇与塔防巧妙结合的游戏：

1. 2D 游戏
2. 主角为贪食蛇，WASD/方向键移动，地上有各种武器道具可以拾取，拾取的武器接在尾巴变成身体的一部分。空格键可以把最后一节身体的武器放置到地图上作为炮塔
3. 武器道具和炮塔是同一个东西，道具属于未激活的炮塔不会攻击
4. 场地中间有个基地作为老家，四周会不断出怪，怪物通过 A* 寻路移动，炮塔放在地面后会占地
5. 武器道具/炮塔外观：品质颜色的圆角矩形背景 + 中间图标表示炮塔类型
6. 贪食蛇拾取道具后，如果和上一节身体相同（品质+类型），会合成成为更高品质的道具
7. 武器道具被吃了变成蛇身体后是未激活状态，断尾放置在地图上变成炮塔后才是激活状态
8. 贪食蛇移动穿过屏幕边缘会从对面出来（环绕地图）

---

## 操作说明

| 按键 | 功能 |
|------|------|
| W / ↑ | 向上移动 |
| S / ↓ | 向下移动 |
| A / ← | 向左移动 |
| D / → | 向右移动 |
| Space | 放置最后一节身体作为炮塔 |
| ESC | 暂停/菜单 |

## 游戏机制

### 品质系统
| 等级 | 颜色 | 伤害倍率 |
|------|------|----------|
| 普通 | ⬜ 灰色 | 1.0x |
| 优秀 | 🟢 绿色 | 1.5x |
| 稀有 | 🔵 蓝色 | 2.0x |
| 史诗 | 🟣 紫色 | 3.0x |
| 传说 | 🟠 橙色 | 5.0x |

### 炮塔类型
| 类型 | 图标 | 特点 |
|------|------|------|
| 机枪塔 | 🔫 | 快速射击，低伤害 |
| 火箭塔 | 🚀 | 慢速射击，高伤害，范围攻击 |
| 冰冻塔 | ❄️ | 减速敌人 50% |
| 电击塔 | ⚡ | 链式攻击 3 个敌人 |

### 合成规则
- 相同品质 + 相同类型 = 更高一级品质
- 传说品质无法继续合成

## 导出游戏（可选）

如需导出为独立可执行文件：

1. 在 Godot 中打开项目
2. 菜单 → Project → Export
3. 添加导出预设（Windows/macOS/Linux）
4. 点击 "Export Project"
