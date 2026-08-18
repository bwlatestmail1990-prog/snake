extends Node2D

# ========== 游戏配置 ==========
const GRID_SIZE = 20          # 网格尺寸（20x20）
const CELL_SIZE = 32          # 每个格子的像素大小
const MOVE_INTERVAL = 0.3     # 移动间隔（秒）

# ========== 游戏状态 ==========
var snake: Array = []         # 蛇身坐标数组 [Vector2, ...]
var food: Vector2             # 食物坐标
var direction: Vector2 = Vector2.RIGHT  # 当前移动方向
var next_direction: Vector2 = Vector2.RIGHT # 下次移动实际方向
var is_game_over: bool = false
var score: int = 0

# ========== 节点引用 ==========
@onready var timer: Timer = $Timer
@onready var score_label: Label = $ScoreLabel

# ========== 游戏初始化 ==========
func _ready():
	# 设置计时器
	timer.wait_time = MOVE_INTERVAL
	timer.timeout.connect(_on_timer_timeout)
	
	# 开始新游戏
	new_game()
	
	HighScoreManager.scores_updated.connect(_on_scores_updated)
	# 初始加载时手动更新一次
	_on_scores_updated(HighScoreManager.get_scores())
	
func _on_scores_updated(scores):
	# 更新 Label 显示
	var text = "排行榜:\n"
	for i in range(scores.size()):
		text += str(i+1) + ". " + scores[i].name + ": " + str(scores[i].score) + "\n"
	$HighScoreLabel.text = text

func new_game():
	# 初始化蛇：长度为3，水平放置
	snake = [
		Vector2(5, 10),  # 蛇头
		Vector2(4, 10),
		Vector2(3, 10)
	]
	direction = Vector2.RIGHT
	next_direction = Vector2.RIGHT
	score = 0
	is_game_over = false
	update_score_display()
	spawn_food()
	timer.start()
	queue_redraw()  # 请求重绘画布

# ========== 食物逻辑 ==========
func spawn_food():
	var food_position: Vector2
	var is_on_snake: bool
	# 循环直到找到一个不在蛇身上的位置
	while true:
		food_position = Vector2(
			randi() % GRID_SIZE,
			randi() % GRID_SIZE
		)
		is_on_snake = false
		for segment in snake:
			if segment == food_position:
				is_on_snake = true
				break
		if not is_on_snake:
			food = food_position
			return

# ========== 核心移动逻辑 ==========
func _on_timer_timeout():
	if is_game_over:
		return
	
	# 1. 应用有效的方向
	if is_direction_valid(next_direction):
		direction = next_direction
	
	# 2. 计算新的蛇头位置
	var new_head = snake[0] + direction
	
	# 3. 检查是否吃到食物
	var ate_food = (new_head == food)
	
	# 4. 构建新蛇身
	var new_snake = [new_head]  # 新蛇头
	new_snake += snake          # 添加旧蛇身
	
	if ate_food:
		# 吃到食物：保留所有身体（即不删除尾部）
		snake = new_snake
		score += 1
		update_score_display()
		spawn_food()
	else:
		# 没吃到：移除尾部
		snake = new_snake
		snake.pop_back()  # 移除最后一个元素
	
	# 5. 碰撞检测
	check_collision()
	
	# 6. 更新画面
	queue_redraw()

# ========== 碰撞检测 ==========
func check_collision():
	var head = snake[0]
	
	# 撞墙检测
	if head.x < 0 or head.x >= GRID_SIZE or head.y < 0 or head.y >= GRID_SIZE:
		game_over()
		return
	
	# 撞自身检测（从索引1开始检查，即除了蛇头自己）
	for i in range(1, snake.size()):
		if snake[i] == head:
			game_over()
			return
	
# 在你的 SnakeGame.gd 脚本中
func game_over():
	is_game_over = true
	timer.stop()    
	# 游戏结束时，尝试将当前得分加入高分榜
	# 这里假设你有一个变量来存储玩家名字，例如 "Player"
	var is_new_high = HighScoreManager.add_score("Player", score)
	if is_new_high:
		print("新纪录！")
	
	queue_redraw()

# ========== 方向控制 ==========
func _input(event):
	# 仅在游戏未结束时处理方向输入
	if is_game_over:
		# 按任意键重新开始[reference:4]
		if event is InputEventKey and event.pressed:
			new_game()
		return
	
	# 方向键和WASD控制[reference:5][reference:6]
	var new_dir: Vector2
	if event.is_action_pressed("ui_up") or event.is_action_pressed("move_up"):
		new_dir = Vector2.UP
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("move_down"):
		new_dir = Vector2.DOWN
	elif event.is_action_pressed("ui_left") or event.is_action_pressed("move_left"):
		new_dir = Vector2.LEFT
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("move_right"):
		new_dir = Vector2.RIGHT
	else:
		return
	
	# 检查新方向是否有效（不能原地掉头）
	if is_direction_valid(new_dir):
		next_direction = new_dir

func is_direction_valid(new_dir: Vector2) -> bool:
	# 如果新方向和当前方向相反，则无效
	return new_dir != -direction

# ========== 界面更新 ==========
func update_score_display():
	score_label.text = "得分: " + str(score)

# ========== 绘制游戏画面 ==========
func _draw():
	# 绘制网格线（可选）
	for x in range(GRID_SIZE + 1):
		draw_line(Vector2(x * CELL_SIZE, 0), Vector2(x * CELL_SIZE, GRID_SIZE * CELL_SIZE), Color.GRAY, 1)
	for y in range(GRID_SIZE + 1):
		draw_line(Vector2(0, y * CELL_SIZE), Vector2(GRID_SIZE * CELL_SIZE, y * CELL_SIZE), Color.GRAY, 1)
	
	# 绘制食物
	draw_rect(Rect2(food * CELL_SIZE, Vector2(CELL_SIZE, CELL_SIZE)), Color.RED)
	
	# 绘制蛇身
	for i in range(snake.size()):
		var segment = snake[i]
		var color = Color.GREEN if i == 0 else Color.LIME_GREEN  # 蛇头为深绿
		draw_rect(Rect2(segment * CELL_SIZE, Vector2(CELL_SIZE, CELL_SIZE)), color)
	
	# 游戏结束信息
	if is_game_over:
		draw_string(ThemeDB.fallback_font, Vector2(100, 200), "游戏结束！按任意键重新开始", 
					HORIZONTAL_ALIGNMENT_CENTER, -1, 32, Color.WHITE)
