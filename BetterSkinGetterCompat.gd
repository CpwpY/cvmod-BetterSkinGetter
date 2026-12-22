extends Node
## BetterSkinGetter 0.72.10 兼容加固（不改变 Getter 的 cost=-1 / 技能语义）
##
## 0.72.10 起角色卡按 price = cost + level 买卖。Getter 的 cost=-1、1 级时
## price=0；此时 PlayerCard.sell() 里的 `used_star -= price` 不会改变 used_star，
## 游戏自带的 used_star setter 因新旧值相同而跳过 player_saving.save()，导致
## 已经卖掉的 1 级 Getter 只从内存移除、磁盘存档仍保留，重启后“复活”。
## 这里在每次 used_star 变化后补一次落盘；购买/升级/非零价退款只是多一次
## 幂等保存，不修改任何数值、价格、等级、技能或存档结构。

var _hooked := false

func apply(_root: String) -> void:
	_hook()

func _hook() -> void:
	if _hooked:
		return
	if not LevelManager.on_used_star_change.is_connected(_on_used_star_changed):
		LevelManager.on_used_star_change.connect(_on_used_star_changed)
	_hooked = true
	print("[BetterSkinGetter] compat guard active: persist saving after used_star change (0.72.10 price=0 sell fix)")

func _on_used_star_changed(_value: int) -> void:
	# 延迟到本次赋值/买卖函数返回之后，保证 player_datas 的删除/追加已全部完成。
	_persist.call_deferred()

func _persist() -> void:
	if not _hooked:
		return
	var saving = LevelManager.player_saving
	if saving != null:
		saving.save()

func reset() -> void:
	if is_instance_valid(LevelManager) and LevelManager.on_used_star_change.is_connected(_on_used_star_changed):
		LevelManager.on_used_star_change.disconnect(_on_used_star_changed)
	_hooked = false
