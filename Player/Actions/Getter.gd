extends ActionNode
## Getter — 闯关模式专用球员（BetterSkinGetter）
## 主动技能（Skill 键）：只在闯关模式（LevelManager.state == "Stage"）生效；
## 把己方分数增加到 25 分（若对手已到 23 分以上，则加到对手 + 2，保证净胜 2 直接拿下关卡）。
## 0.73.0：同时取 MatchSettings 当前局目标分（常规分/决胜分）与地图目标分的较大值；默认仍是 25 分，且不低于 25。
## 其余动作/AI 沿用 ActionNode 原生行为。

func skill() -> bool:
	if LevelManager.state != "Stage":
		return false
	if not super():
		return false
	if player == null or player.team == null:
		return false
	var own: Team = player.team
	var other: Team = own.other_team
	if other == null and own.map != null:
		other = own.map.team_2 if own.id == 1 else own.map.team_1
	if other == null:
		return false
	var match_target: int = 25
	if Game.has_method("current_set_target_score"):
		match_target = max(match_target, int(Game.current_set_target_score()))
	var map_target: int = 25
	if own.map != null:
		map_target = max(25, int(own.map.singal_target_score))
	var target_score: int = max(max(map_target, match_target), int(other.score) + 2)
	own.score = target_score
	return true
