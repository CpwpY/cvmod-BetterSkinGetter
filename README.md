# BetterSkinGetter（闯关球员：Getter）

新增一个闯关模式专用球员 **Getter**（mod 名 **BetterSkinGetter**）。当前版本 **1.1.0（2026-12-23）**，**仅适配游戏 0.73.0**（不承诺 0.72.x 旧版兼容；本地旧包保留在 `_archive`）。

## 内容

- 新球员：`Getter`（`Player/Configs/Getter.tres` + `Player/Actions/Getter.gd`），默认外观/基础数值，动作沿用原生 `ActionNode` AI；`Getter.tres` 未改（`display_name="Getter"`、`cost=-1`、金/橙配色、无自定义 `description`）。
- **金币花费 -1（用户已确认保持）**：球员卡 `cost = -1`。**用户 2026-12-22 已确认保持 -1/+1 星；负价/负余额/连买/升级清零/降级亏星等属已知行为，不做语义修改。** `cost=0`（免费拿卡/少花 1）与 `cost=1`（普通价）均不采用。
  - 0.73.0 仍沿用 0.72.10 的 `price = cost + level`：新买 1 级 Getter `price=-1`，买它 `used_star += -1`（已用 -1、剩余星数 +1）；每升 1 级 `price` +1：`L=0→-1`、`L=1→0`（`$ 0`）、`L=2→1`、…；出售按当前 `price` 退款。
  - 已知行为：星数标签可显示负数（如 `-5/10`）；同一预览卡可连续购买，每次剩余星数再 +1，无数量上限；Stage 升级/降级用 `used_star = max(0, used_star + delta)`，负余额较多时首次升级会把多余负额度清零，买→升级→卖可能净亏；买 1 个→升到 L1→降回 L0→卖会比初始少 1 星；一直持有不卖则负 `used_star`/超上限剩余星数持续存在。以上均为保持字面 `-1` 的已知结果，本轮不改。
- **主动技能**（按 Skill 键 / 手机 Skill 按钮；默认键位 R）：
  - 只在 **闯关模式**（`LevelManager.state == "Stage"`）生效；其它模式（Train/Online/PvP 等）`skill()` 直接返回 false，不加分、不触发冷却。
  - Stage：`target = max(25, Game.current_set_target_score(), own.map.singal_target_score, 对手分数 + 2)`，赋值 `own.score = target` 并由游戏 `Team.score` setter 判定拿下当前局/关卡。
  - **0.73.0 适配**：新增读取 `Game.current_set_target_score()`（MatchSettings 的当前局目标分：常规分或决胜分）；默认设置下仍是 25 分，目标分 ≤25 时仍保持原“至少 25 分”的技能强度，默认行为不变；目标分 >25 时 Getter 会把分数加到该目标分（即使地图目标尚未刷新或被关卡默认值覆盖）。
- **0.72.10 兼容加固（保留）**：`BetterSkinGetterCompat.gd` 作 `aux_script`，监听 `LevelManager.on_used_star_change` 后延迟补一次 `player_saving.save()`，修复 0.72.10 起“1 级 Getter `price=0` 卖卡时 `used_star -= 0` 不变，游戏 setter 跳过保存，已卖 Getter 重启后复活”的存档问题。不修改 cost/price/等级/技能/存档结构；非零价买卖/升级只是多一次幂等保存。0.73.0 已实测仍生效。

## 0.73.0 兼容核对

- **MatchSettings / 比分**：`Game/MatchSettings.gd` 默认 `match_count=0`（无限）、`regular_set_score=25`、`final_set_score=15`、`back_row_count=0`；`Team.score` setter 在记局后调用 `Game.on_set_score_recorded()`，再按 `Game.current_set_target_score()` 更新地图目标分（默认无限局恒取常规分 25）。Getter 的原生兼容路径是 `Skill→Player.input→ActionNode.skill→Getter.gd→own.score`，冲击的是游戏正常记局路径，不绕过任何判定。
- **Stage vs MatchSettings 边界（游戏行为，非 Getter 造成）**：实测 Stage `初见`（`total_target_score=2`）中 `match_count` 不会改写 `map.total_target_score`；整场何时结束仍由关卡 `total_target_score` 决定，而每局目标分由 `on_set_score_recorded()` 重新应用。`match_count=1/final=30` 时第一局后 `is_match_complete()=true` 但 Stage 仍按关卡 2 局继续；`match_count=3` 时第二局后关卡已结束而 `is_match_complete()=false`。Getter 只负责按 `target` 拿下当前局并直接得分，不修改赛制、不自行结束整场。
- **本地化**：Getter 名 `Getter` 为固定英文专名；`Getter.tres` 未设 `description` 且游戏翻译表无 `PlayerDescGetter`，0.73.0 `CardControl._player_description()` 会隐藏空说明（实测 zh_CN/en/ja/zh_TW 下 `desc_label` 均为空，不泄漏原始翻译键）。角色等级名/UI 文案由游戏改为翻译键，Getter 不直接读取 `PlayerCard.level_dic` 原值。
- **设置/排位交互**：游戏 0.73.0 无新增排位(ranked)模式；新增的“比赛设置”面板（`MatchSettingPanel`）在 Train 的 ScoreMenuButton 打开、`start_game_control` 的设置按钮进入。Getter 无自定义设置 UI，不钩住设置页/比赛设置；实测标准设置菜单（含“操作/显示”页）打开关闭正常，Train 下 `MatchSettingPanel` 打开→写入 `match_count=2/regular=30/final=35`→应用→关闭后 `Game.is_stop/is_in_setting` 均正确恢复；自定义后排规则（`back_row_count=2`、场地/网高/球大小 0.8、发球轮转开）下 Getter 技能仍正常拿下两局。
- **完美拦网 / BPB 0.2.0 / BetterControls 1.2.0 共存**：Getter 不读写 Glow、0.15s 垫球锁、后排规则或完美拦网状态；这些由游戏与 BPB/Controls 自行处理。实测（真实 Steam 0.73.0 + BPB 0.2.0 + Controls 1.2.0 同装）：BPB 的 `Player/Actions/Getter.gd` 包装成功加载并 `extends user://mods/BetterSkinGetter/Player/Actions/Getter.gd`；合法完美拦网姿态按实际 R 键：BPB 消费技能键开官方窗口（约 0.25s，金线 `PerfectLine` 亮、`outline=true`），**Getter 技能不触发**（`skill_use_seq` 仍 0、无冷却、无得分），窗口自然过期后仍不误触；地面非法姿态按 R 时 BPB 放行，落到 Getter 原技能并拿下当前局。仅装 Controls 1.2.0 时 Getter 仍加载自身 `Getter.gd`、Controls 控制器正常启动、R 技能正常；只装 BPB 或只装 Getter 同样通过。
- **网络/重连**：Getter 只在 `Stage` 生效，不使用 `Net/Client/ServerProcessor` 自定义消息或房间状态；`Online` 状态模拟下真实 R 键/直接 `skill()` 均不触发。0.73 的 host reconnect/room dissolve 逻辑不影响 Getter 的本地 Stage 路径。
- **皮肤/存档**：未改 Getter.tres 外观与 PlayerData/PlayerSaving 结构；0.73.0 仍实测购买、升级、退款、删除、`index=0` 替补、旧档 `index_version` 迁移、零价卖卡落盘修复与重启存档保留全部通过。

## 用法

1. 启用 mod；进 **闯关模式**（发球教程/关卡等，`LevelManager.state == Stage`）。
2. 在商店找到 `Getter`（1 级显示 `$ -1`；买它剩余星数 +1），购买后进入替补席（`index=0`，不会自动补上场）；在「我的/My」拖上场。拥有卡选中后可在右侧等级面板升级（Stage 消耗星星）。
3. 上场后按 **Skill**（默认 R）：己方分数加到 `max(25, 当前局目标分, 地图目标分, 对手+2)` 并拿下当前局；若装 BPB 且当前满足其合法完美拦网条件，技能键会先被 BPB 用于开完美拦网（BPB 默认行为，非 Getter 失效）。
4. 其它模式（Train/Online/PvP）按 Skill 不生效；原生 Train 队伍为临时默认阵容，不加载已保存 Getter。

## 验证（真实 Steam 0.73.0，D 盘隔离 appdata，`--headless --fixed-fps 60`）

- 环境：`game.exe FileVersion v0.73.0`（Steam 2026-12-23 18:13 更新），运行期 `Game.version=0.73.0`、Godot `4.6-stable (official)`；隔离目录 `cybervolley-collection/_bsg_0730_*`；探针/夹具/日志 `player_db_work/_bsg_*`。另用恢复源码 `apk-lift/cybervolley0730` 作静态核对（`Getter.gd` 改动只依赖 0.73 实存 API，恢复树非原始工程，未当运行时）。
- 商店/经济（A=10 或零星）：预览 `$ -1`、`buy_button` 可见、等级面板隐藏；买 1 `used=-1/R=11`、标签 `-1/10`；零星 `all=0` 仍可买成 `used=-1/R=1` 标签 `-1/0`；连点 5 次 `used=-5/R=15/datas=7`；升级 `price -1→0→1→2`、`used -5→0→1→2`、`R 15→10→9→8`（首次升级清零负余额）；卖 L3（`$2`）`used 2→0/R10`、再卖 4 个 L0 `used=4/R6/datas=2`；降级 L2→L1→L0 再卖 `used=1/R9`（少 1 星已知行为）。存档重进：L2 `$1/used=1/R9/speed2/force2/idx0` 保留；零价卖 L1 后内存/磁盘均 2 条，重启无 Getter 复活；旧档典型迁移 Getter 留 idx0、全替补旧档重编号上场。
- 技能（真实物理键 R 经 `InputEventKey`/`Skill1`）：`发球教程` Stage 单局多个对手分数分支 → 记录 `[25]/[25]/[26]/[32]`、`total_score+1`、比分重置；`Train`/`Online` 按 R 无效（`seq=0`、无冷却、无得分），直接 `skill()` 返回 false；原生 `start_pve()` 不加载已保存 Getter、练习改临时角色不扣星且不改存档 Getter。
- MatchSettings（Stage `初见`，真实 R 键连打两局，`match_count=2`）：默认设置两局均 `[25,25]`；`regular=30/final=35` → `[30,35]`（适配前旧逻辑为 `[25,35]`，首局未达到常规 30）；`regular=30/final=20` + 后排 2 人/场地 0.8/网高 0.8/球 0.8/发球轮转 → `[30,25]`；`regular=10/final=10` → `[25,25]`（保持 25 下限）；`match_count=1/final=30` 首局记录 `[30]`。每次 `seq` 递增、冷却启动、总分/比分按预期，无 SCRIPT/Parse Error。
- UI/本地化/设置：0.73 商店预览 Getter 名称/cost/购买按钮/等级面板正常；`get_match_settings_data` 默认值正确；标准设置菜单/`MatchSettingPanel` 场景见上；BPB+Controls 共存与合法拦截/放行见上。
- 回归：1.1.0 最终包（zip 解包）复测通过（见发布回执/档案）。

### 未覆盖/声明

- 以上为真实 Steam 0.73.0 Windows 的 headless 运行；未连 Android 0.73.0 真机，未用实体鼠标/触屏点击（商店/设置用真实游戏节点与 `pressed` 信号驱动），未在图形窗口肉眼验收 Glow/PerfectLine 的观感（仅标志位/节点可见性）；BPB 0.2.0/Controls 1.2.0 的完美拦网完整规则由各自 owner 负责，本 mod 只做共存回归（合法拦截 + 非法放行）。
- 对手 22/23/24/30 及目标 30 的公式分支为 Stage 内布景；MatchSettings 自定义分值为真实 `apply_match_settings`/面板应用后打的真实两局；未做 Android 性能/触控布局验证。
- 0.72.10 历史实测记录保留在档案 `mod_projects/betterskingetter.md`；1.1.0 仅面向 0.73.0。

## 文件

- `Player/Configs/Getter.tres`（1.1.0 未改）
- `Player/Actions/Getter.gd`（1.1.0：MatchSettings 当前局目标分适配）
- `BetterSkinGetterCompat.gd`（0.72.10 起保留：零价卖卡落盘加固，`aux_script`）
- `config.json`（1.1.0）、`README.md`、`cover.png`

## 版权

| 项 | 内容 |
|---|---|
| 作品名 | BetterSkinGetter（闯关球员 Getter） |
| 作者 | CPY |
| 适配 | **Steam 0.73.0（仅 0.73；隔离真实运行实测）** |
| 版本 | 1.1.0（2026-12-23；1.0.1 为 2026-12-22） |
