# BetterSkinGetter（闯关球员：Getter）

新增一个闯关模式专用球员 **Getter**（mod 名 **BetterSkinGetter**）。

## 内容

- 新球员：`Getter`（`Player/Configs/Getter.tres` + `Player/Actions/Getter.gd`），默认外观/基础数值，动作沿用原生 `ActionNode` AI；
- **金币花费 -1**：球员卡 `cost = -1`；闯关商店/卡组里买它时 `used_star += -1`，即**反而 +1 星**（剩余星数 +1）。注意这是按“-1”字面实现；如果你要的是“花费 0（比默认 1 少 1）”，把 config 里 `cost` 改成 `0` 即可；
- **主动技能**（按 Skill 键 / 手机 Skill 按钮）：只在 **闯关模式**（`LevelManager.state == "Stage"`）生效；把己方分数加到 `max(25, 对手分数 + 2, 关卡目标分)`：
  - 对手 ≤ 22 时：己方直接 25 分，立刻拿下关卡；
  - 对手 ≥ 23 时：加到对手 + 2，保证净胜 2，仍然直接拿下关卡；
  - 其它模式（Train/Online/PvP 等）：`skill()` 直接返回 false，不加分、不触发；
- 新球员由游戏原生“mod 球员”机制加载：放进闯关模式的队伍/商店即可；不会改游戏本体。

## 用法

1. 启用 mod；进 **闯关模式**（发球教程/关卡等，`LevelManager.state == Stage`）。
2. 在商店/队伍里找到 `Getter` 球员卡（cost 显示 -1；买它 +1 星）。
3. 上场后按 **Skill** 键：己方分数直接到 25（或对手+2），关卡立刻胜利。
4. 非闯关模式（电脑对战/线上/Train）里按 Skill 不会生效。

## 验证

- Godot 4.6 + 0.70.3 源码：`PlayerConfig.load_config("Getter")` → display=Getter, cost=-1；`get_all_configs` 含 Getter；`发球教程`（Stage）里 Getter 上场，`Skill` 后 `total_score` 0→1（直接拿下关卡），`Train` 状态下 `skill()` 返回 false。
- **未在真实 Steam 客户端里手动跑一遍闯关商店购买**；按 `PlayerCard` 逻辑 `cost=-1` 会让 `used_star` 减 1。

## 注意

- 只改 `Getter` 新球员；原版角色不变。
- “限定在闯关模式生效”指技能/金币效果；Getter 作为球员配置可能出现在其他选人界面（游戏原生列出所有 mod 球员），但技能在非 Stage 无效，cost 只在闯关卡牌系统用。
- `cost=-1` 是按“金币花费 -1”字面实现；要 cost=0 改 `Player/Configs/Getter.tres` 的 `cost`。

## 文件

- `Player/Configs/Getter.tres`
- `Player/Actions/Getter.gd`
- `config.json`、`README.md`、`cover.png`

## 版权

| 项 | 内容 |
|---|---|
| 作品名 | BetterSkinGetter（闯关球员 Getter） |
| 作者 | CPY |
| 适配 | Steam 0.70.3；0.70.4 静态兼容 |
| 版本 | 1.0.0（2026-12-20） |
