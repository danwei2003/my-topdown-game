extends Control

@onready var title_label: Label = $IntroPanel/M/V/title
@onready var intro_label: Label = $IntroPanel/M/V/intro
@onready var acount_label: Label = $IntroPanel/M/V/acount
@onready var intro_panel: Control = $IntroPanel

func _ready():
	visible = false

# 點擊物品顯示資訊
func display_item_info(item_id: int, amount: int = 1):
	var item_info = GameData.get_item(item_id)
	
	if item_info.is_empty():
		visible = false
		return
		
	# 1. 標題 
	var item_name = item_info.get("物品名", item_info.get("Name", "未知物品"))
	title_label.text = str(item_name)
	
	# 2. 描述 
	var item_desc = item_info.get("Description", item_info.get("描述", "尚無詳細介紹。"))
	intro_label.text = str(item_desc)
	
	# 3. 數量顯示 (如果數量 > 0 顯示數量，否則隱藏)
	if amount > 0:
		acount_label.text = "持有數量：" + str(amount)
		acount_label.show()
	else:
		acount_label.hide()
		
	visible = true

# 隱藏面板
func hide_info():
	visible = false

# 點擊畫面空白處關閉面板
func _input(event: InputEvent) -> void:
	if visible and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_pos = event.global_position
		
		# 點擊在面板內部
		if intro_panel.get_global_rect().has_point(mouse_pos):
			return
			
		# 點擊在格子上 (重新切換內容)
		var hovered_control = get_viewport().gui_get_hovered_control()
		if hovered_control != null:
			if "Slot" in hovered_control.name or "Slot" in hovered_control.get_parent().name:
				return
		
		hide_info()
