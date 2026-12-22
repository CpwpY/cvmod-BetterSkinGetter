# BetterSkinGetter（闯关球员：Getter）

新增一个闯关模式专用球员 **Getter**（mod 名 **BetterSkinGetter**）。当前版本 **1.0.1（2026-12-22）**：保持 `cost=-1` 与技能语义不变，新增 0.72.10 兼容加固脚本，修复“1 级 Getter（零价）卖掉后重启复活”的存档问题。

## 内容

- 新球员：`Getter`（`Player/Configs/Getter.tres` + `Player/Actions/Getter.gd`），默认外观/基础数值，动作沿用原生 `ActionNode` AI；
- **金币花费 -1（原字面语义保留）**：球员卡 `cost = -1`，未改成 0/1。
  - 0.72.10 起卡面、买入、卖出统一按 **`price = cost + level`**（`level` = 九项等级各减 1 后之和，1 级角色 `level=0`）。
  - 新买的 Getter 是 1 级：`price = -1`；买它 `used_star += -1`，即**已用星数 -1、剩余星数 +1**（初始“+1 星/剩余可超上限”效果仍在）。
  - 升到 `L` 级后 `price = L − 1`：`L=0 → -1`（卡面 `$ -1`）、`L=1 → 0`（`$ 0`，免费价）、`L=2 → 1`、……每升 1 级价格 +1；出售按当前 `price` 退款。
  - **字面 -1 的已知边界（游戏规则 + 保持原语义的结果，未被本 mod 静默改动）**：
    - 买后 `used_star` 为负，星数标签显示如 `-1/10`；
    - 同一张商店预览卡可连续点买，每买一次剩余星数再 +1，数量无上限（`max_player_count` 只限制上场人数）；
    - Stage 升级/降级用 `used_star = max(0, used_star + delta)`，而买卖是直接加减：负余额较多时第一次升级会把负余额直接清零（多出来的额度被吞），买→升级→卖可能净亏星；
    - 买 1 个 → 升到 1 级 → 降回 0 级 → 卖：会比最初少 1 星（`used_star` 从 0 变成 1）；
    - 把 Getter 一直留在仓库不卖时，负 `used_star`/超额剩余星数会持续存在，可先用来买别的正价角色卡。
  - 若你本意是“免费拿卡（比默认少花 1）”，把 `Player/Configs/Getter.tres` 的 `cost` 改成 `0` 即可消除负价/负余额问题（`price=level`，买价 0 不送星）；但这会改变“买它 +1 星”的现状，**需用户确认后再改**。
- **主动技能**（按 Skill 键 / 手机 Skill 按钮）：只在 **闯关模式**（`LevelManager.state == "Stage"`）生效；把己方分数加到 `max(25, 对手分数 + 2, 关卡目标分)`：
  - 对手 ≤ 22 时：己方直接 25 分，立刻拿下关卡；
  - 对手 ≥ 23 时：加到对手 + 2，保证净胜 2，仍然直接拿下关卡；
  - 其它模式（Train/Online/PvP 等）：`skill()` 直接返回 false，不加分、不触发冷却；
- 新球员由游戏原生“mod 球员”机制加载：放在闯关队伍的场上/替补即可；不会改游戏本体。

## 0.72.10 兼容加固（v1.0.1）

- **问题**：0.72.10 下 1 级 Getter 的 `price = cost + level = -1 + 0 = -1`，升级 1 级后 `price = -1 + 1 = 0`。此时在商店卖它，`PlayerCard.sell()` 先 `player_datas.erase(...)`，再 `used_star -= 0`；`used_star` 没变化，游戏自带 setter 因 `value != player_saving.used_star` 为假而**不保存**，于是内存里卖掉了、磁盘仍是旧档，重启后这只已卖出的 1 级 Getter 会回到替补席。0.72.5 按固定 `cost=-1` 退款不会出现零价，因此这是 0.72.10 新价格规则带来的存档问题。
- **加固**：新增 `BetterSkinGetterCompat.gd`，在 `config.json` 设为 `aux_script`。它监听 `LevelManager.on_used_star_change`，每次 `used_star` 变化后延迟补一次 `player_saving.save()`，保证“零价卖卡”的内存删除也落盘。不修改 `cost`、`price`、等级、技能、退款公式或存档结构；非零价买卖/升级只是多一次幂等保存。
- **实测（真实 Steam 0.72.10，D 盘隔离 appdata，headless 60fps）**：修复前卖 1 级 Getter 后内存 2 条数据、磁盘仍 3 条，重启后 Getter 复活；v1.0.1 同步骤后磁盘同步为 2 条，重启后无该 Getter、`used_star=0`。`My` 界面正常显示已购 Getter、升级/退款/删除、存档重进、旧档迁移与技能回归全部通过。
- **仍需用户拍板的遗留项**：负价/负 `used_star` 显示、无上限连买、负余额清零/降级亏 1 星，均属“保持字面 `cost=-1`”与游戏核心记账规则的交互，mod 侧无法在不改变数值语义的前提下安全修复；若要按“少花 1/免费拿卡”口径处理，建议确认后把 `cost` 改为 `0`（并同步升版重发）。

## 用法

1. 启用 mod；进 **闯关模式**（发球教程/关卡等，`LevelManager.state == Stage`）。
2. 在商店找到 `Getter` 球员卡（1 级显示 `$ -1`；买它剩余星数 +1），购买后进入替补席（`index=0`，不会自动补上场），在「我的/My」把它拖到队伍上场。拥有卡选中后可在右侧等级面板升级（Stage 消耗星星）。
3. 上场后按 **Skill** 键（默认键位 R，`Skill1` 动作）：己方分数直接到 25（或对手 +2 / 关卡目标分）并直接拿下关卡。
4. 其它模式（电脑对战/线上/Train/PvP）里按 Skill 不会生效；原生 Train 队伍为临时默认阵容，不加载已保存的 Getter。

## 验证

- **真实 0.72.10（2026-12-22，隔离 appdata，`--headless --fixed-fps 60`，游戏内 `Game.version=0.72.10`，Engine 4.6）**：
  - 商店预览：Getter 卡面 `$ -1`、`cost=-1 / level=0 / price=-1`；预览进 `info_panel`、购买按钮可见、等级面板隐藏（0.72.10“商店买不了角色”修复生效）。
  - 购买（A=10）：点一次后 `used_star -1`、`remaining_star 11`（`all_star=10`），标签 `-1/10`，新数据为 `Getter`、`index=0`、九项等级 1；零星账号（`all_star=0/used=0`）同样能买，买后 `used=-1、remaining=1`、标签 `-1/0`。
  - 连买 5 次：`used_star -1→-5`、`remaining_star 11→15`、`player_datas` 从 2 条增至 7 条（5 个 Getter 全 index=0），标签 `-5/10`；没有任何数量/连点拦截。
  - 升级：从 5 个 Getter、`used=-5/remaining=15` 状态，给一张 Getter 升 speed 1→2：`price -1→0`、`used -5→0`、`remaining 15→10`（首次升级清零全部负余额）；再升一级：`price 1、used 1、remaining 9`；再升 force：`price 2、used 2、remaining 8`、`level=3`。
  - 退款/删除：卖 3 级 Getter（price `$ 2`）后退回 2 星，`used 2→0、remaining 10`，数据从 7→6；随后逐个卖 4 个 1 级 (L0) 副本，`used 0→1→2→3→4`、`remaining 10→6`，最终 `player_datas=2`。场上 Getter 可升级；`DeletButton` 把场上 Getter 退回替补（`index=0`、等级/`used_star` 保留），再从 `My` 卖出按当前 `price` 退款；仅 1 张在场卡时 `canSell=false` 不显示卖出。
  - 降级边界（A=10）：买 1 个 `used=-1/remaining=11` → 升 L1 `price 0、used 0、remaining 10` → 升 L2 `price 1、used 1、remaining 9` → 降回 L1 `used 0、price 0` → 降回 L0 `used 0、price -1` → 卖出：`used=1、remaining=9`，无卡却比初始少 1 星（游戏 `maxi(0,…)` 边界，已保留）。
  - 存档：买 1 个、升 speed/force 至 L2（`price $ 1、used=1、remaining=9`）后退出，重启同一隔离 appdata：`used=1/all=10/remaining=9`，`Getter` 仍 `index=0`、speed=2、force=2、level=2、`price=1/标签 $ 1`。
  - 旧档迁移（手写旧格式无 `index_version`，隔离档）：有在场角色的典型旧档 → `index_version 0→1`，Getter 保持 `index=0` 替补、`used=-1/all=10/remaining=11` 保留、价格 `$ -1`；全队都 `index=0` 的旧档 → 一次性重编号 Getter→1、SecondAtker→2 并自动上场。新买 Getter 留替补、不自动补位。
  - 原生 Train：`Game.start_pve()` 后队伍为默认 `SecondAtker/SubAtker/MainAtker`（`is_saving=false`），已保存的 Getter 不在 Train 队伍且等级未变；练习中改临时角色 speed 1→3 成功、不扣星，已保存 Getter 仍 speed=1、`used=-1`。
  - 技能真实按键（物理键 `R`，经 `InputEventKey → InputMap Skill1 → Game._input → Player.input → Getter.skill()`，不是直接调 `action_node.skill()`；日志 `skill_use_seq 0→1`、`skill_cd_left=1.0`、`can_skill=false`）：
    - `发球教程`（Stage，目标 5）：对手 0 → 记录得分 `25`，`total_score 0→1`，比分重置 `0:0`；
    - 对手 22/23/24/30（Stage，运行期用对应 25 分目标/高目标布景）→ 分别记录 `25/25/26/32`，均直接过关；关卡目标 30、对手 0 → 记录 `30` 并过关；
    - 切 `Train`/`Online` 后按真实 R 键：`skill_use_seq` 保持 0、无冷却、比分/总分不变；直接调 `action_node.skill()` 返回 `false`。
  - 0.72.10 兼容加固前后对比：见上节。
- **旧环境（1.0.0 历史记录）**：Godot 4.6 + 0.70.3 源码隔离测试：`load_config("Getter")` display=Getter cost=-1；`get_all_configs` 含 Getter；发球教程 Stage `skill()` 使 `total_score 0→1`；Train 返回 false。该旧证据不包含 0.72.10 的 `price=cost+level`。

### 未覆盖/声明

- 以上为真实 0.72.10 游戏进程的 headless 运行；商店按钮通过实际游戏 `CardControl`/`BuyButton`/`LevelPanel` 控件与 `pressed` 信号驱动，**未用实体鼠标/触屏逐点**；技能用真实 `InputEventKey`（KEY_R，映射到 `Skill1`）注入，未连 Android 真机或 Steam 窗口手按。
- 技能对手分数 22/23/24/30 与目标 30 为隔离测试脚本在 Stage 内布景（写入比分/临时改 `map.singal_target_score`，并设高目标避免布景时误触发胜负），不是实际玩到这些比分；正常公式分支与真实按键/过关已跑通。
- 负数星数显示、无上限连买、负余额清零、降级后卖卡净亏 1 星在 v1.0.1 中仍然存在（v1.0.1 只修复零价卖卡不落盘）；未在 Android 真机/手机触控验证。

## 注意

- 只改 `Getter` 新球员 + 兼容加固 aux 脚本；原版角色/游戏本体不变。
- “限定在闯关模式生效”指技能/金币效果；Getter 作为球员配置可能出现在其他选人界面（游戏原生列出所有 mod 球员），但技能在非 Stage 无效，成本只在闯关卡牌系统用。
- `cost=-1` 保持字面实现；要 `cost=0` 需用户确认后改 `Player/Configs/Getter.tres` 并升版重发。
- 安装/更新请走游戏内 mod 市场或把包解压到 `mods/BetterSkinGetter/`；不要手动改已安装的其它 mod。

## 文件

- `Player/Configs/Getter.tres`
- `Player/Actions/Getter.gd`
- `BetterSkinGetterCompat.gd`（v1.0.1 新增：0.72.10 零价卖卡落盘加固，挂在 `aux_script`）
- `config.json`、`README.md`、`cover.png`

## 版权

| 项 | 内容 |
|---|---|
| 作品名 | BetterSkinGetter（闯关球员 Getter） |
| 作者 | CPY |
| 适配 | Steam 0.72.10（隔离实测）；基础逻辑 0.70.3–0.72.5 |
| 版本 | 1.0.1（2026-12-22；1.0.0 为 2026-12-20） |
