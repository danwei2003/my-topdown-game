extends CharacterBody2D

@export var speed: float = 200.0

@onready var player_camera: Camera2D = $Camera2D
@onready var interaction_detector: Area2D = $InteractionDetector

var current_factory: Factory = null
var is_interacting: bool = false

func _ready():
	player_camera.make_current()
	# 連接 Area2D 的進入與離開訊號
	interaction_detector.area_entered.connect(_on_interaction_area_entered)
	interaction_detector.area_exited.connect(_on_interaction_area_exited)

func _physics_process(_delta):
	# 開啟 UI 或互動中時禁止玩家移動
	if is_interacting:
		velocity = Vector2.ZERO
		return

	# WASD / 箭頭移動處理
	var input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_vector * speed
	move_and_slide()

func _unhandled_input(event):
	# 靠近工廠且按下 E 鍵
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_E):
		if current_factory and not is_interacting:
			start_interaction(current_factory)
	
	# 按下 F 鍵關閉 UI 並重置鏡頭
	if event.is_action_pressed("ui_cancel") or (event is InputEventKey and event.pressed and event.keycode == KEY_F):
		if is_interacting:
			stop_interaction()

# 開始與指定工廠互動
func start_interaction(factory: Factory):
	is_interacting = true
	current_factory = factory
	
	# 開啟 BuildingScreen UI 並切換狀態
	var building_screen = get_tree().get_first_node_in_group("BuildingScreen")
	if building_screen and building_screen.has_method("open_screen"):
		building_screen.open_screen()
	else:
		# 備用：若開啟邏輯放在 HUD 內
		var hud_node = get_tree().get_first_node_in_group("HUD")
		if hud_node and hud_node.has_method("open_factory_page"):
			hud_node.open_factory_page(factory.get_factory_info())

# 停止互動，恢復玩家控制
func stop_interaction():
	is_interacting = false
	current_factory = null
	
	# 鏡頭 Focus 回玩家
	player_camera.make_current()
	
	# 關閉 UI 並清除建築預覽
	var building_screen = get_tree().get_first_node_in_group("BuildingScreen")
	if building_screen and building_screen.has_method("close_screen"):
		building_screen.close_screen()

	var hud_node = get_tree().get_first_node_in_group("HUD")
	if hud_node and hud_node.has_method("close_factory_page"):
		hud_node.close_factory_page()

# 偵測進入工廠區域
func _on_interaction_area_entered(area):
	if area is Factory:
		current_factory = area

# 偵測離開工廠區域
func _on_interaction_area_exited(area):
	if area == current_factory and not is_interacting:
		current_factory = null
