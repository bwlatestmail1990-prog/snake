extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _input(event: InputEvent) -> void:
	# 判断事件是否为键盘按键，并且是“按下”动作（而非释放）
	if event is InputEventKey and event.pressed:
		# 切换到目标场景，例如 "res://目标场景.tscn"
		get_tree().change_scene_to_file("res://gaming.tscn")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
