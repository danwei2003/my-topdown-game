extends CanvasLayer

#@onready var factory_title_label = $UiRoot/BuidScreen/TitleLabel
@onready var build_screen = $UIroot/BuidScreen

func _ready():
	build_screen.hide()

# 開啟工廠 UI 頁面
func open_factory_page(factory_info: Dictionary):
	build_screen.show()
	
	var factory_id = factory_info["id"]
	var factory_name = factory_info["name"]
	
	print("開啟工廠頁面，類型：", factory_id)
	
	# 根據 factory_id 呈現對應頁面或更新內容
	#match factory_id:
		#"factory_a":
			# 顯示怪物素材加工頁面 A
			#factory_title_label.text = factory_name + " - 素材提煉"
		#"factory_b":
			# 顯示零件合成頁面 B
			#factory_title_label.text = factory_name + " - 零件製造"

# 關閉 UI 頁面
func close_factory_page():
	build_screen.hide()

# UI 上的切換工廠按鈕點擊事件 (可在 UI 介面直接叫用)
func switch_to_factory(target_factory: Factory):
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.start_interaction(target_factory)
