# HighScoreManager.gd
extends Node

# 文件保存路径，user:// 指向游戏的用户数据目录
const SAVE_PATH = "user://highscores.cfg"
# 高分榜最大容量
const MAX_SCORES = 10

# 高分榜数据，是一个字典数组，每个字典包含 "name" 和 "score"
var high_scores: Array = []

# HighScoreManager.gd
signal scores_updated(scores)
	
func _ready():
	# 游戏启动时自动加载数据
	load_scores()

	var scores = HighScoreManager.get_scores()
	for i in range(scores.size()):
		var entry = scores[i]
		print(str(i+1) + ". " + entry["name"] + ": " + str(entry["score"]))
# ----- 公开方法 -----

# 尝试添加新分数，如果分数够高则加入排行榜
func add_score(player_name: String, new_score: int) -> bool:
	# 创建一个新条目
	var new_entry = {"name": player_name, "score": new_score}
	# 将新条目加入数组
	high_scores.append(new_entry)
	
	# 按分数从高到低排序 (b["score"] > a["score"] 表示降序)
	high_scores.sort_custom(func(a, b): return b["score"] < a["score"])
	
	# 如果超过最大容量，移除最后的（最低分）条目
	if high_scores.size() > MAX_SCORES:
		high_scores.resize(MAX_SCORES)
	
	# 保存到文件
	save_scores()
	
	scores_updated.emit(high_scores)  # 发出信号
	
	# 检查新分数是否在榜上（即是否被移除）
	return new_entry in high_scores

# 获取当前高分榜（返回数组的拷贝，防止外部修改）
func get_scores() -> Array:
	return high_scores.duplicate()

# ----- 文件读写（私有方法）-----

# 从文件加载高分榜
func load_scores():
	var config = ConfigFile.new()
	# 尝试加载文件
	var err = config.load(SAVE_PATH)
	
	# 如果文件不存在或加载出错，初始化默认数据
	if err != OK:
		high_scores = [
		]
		# 确保数据不超过最大容量
		if high_scores.size() > MAX_SCORES:
			high_scores.resize(MAX_SCORES)
		return
	
	# 从ConfigFile中读取数据
	high_scores = []
	# 获取所有小节（每个小节代表一个玩家条目）
	for section in config.get_sections():
		var name = config.get_value(section, "name", "Unknown")
		var score = config.get_value(section, "score", 0)
		high_scores.append({"name": name, "score": score})
	
	# 按分数从高到低排序，确保数据正确
	high_scores.sort_custom(func(a, b): return b["score"] < a["score"])

# 将高分榜保存到文件
func save_scores():
	var config = ConfigFile.new()
	# 遍历高分榜数组，将每个条目保存为一个独立的小节
	for i in range(high_scores.size()):
		var entry = high_scores[i]
		# 使用索引作为小节名，例如 "0", "1", ...
		var section = str(i)
		config.set_value(section, "name", entry["name"])
		config.set_value(section, "score", entry["score"])
	
	# 保存文件
	config.save(SAVE_PATH)
