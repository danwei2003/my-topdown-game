extends Control

# 綁定主手和副手的 Icon 節點位置
@onready var main_hand_icon = get_node_or_null("PlayerPanel/M/V/H/MainHand/Icon")
@onready var off_hand_icon = get_node_or_null("PlayerPanel/M/V/H/OffHand/Icon")

func _ready():
	# 1. 監聽 GameSaveManager 的數據更新訊號，一旦存檔、資料變更就重新繪製裝備欄 UI
	if GameSaveManager.has_signal("inventory_updated"):
		GameSaveManager.inventory_updated.connect(refresh_equipment_ui)
		
	# 2. 開局立刻刷新一次，把上次存檔的裝備顯示出來
	refresh_equipment_ui()

# 刷新函式
func refresh_equipment_ui():
	_update_slot_icon("MainHand", main_hand_icon)
	_update_slot_icon("OffHand", off_hand_icon)

# 刷新單一格子貼圖
func _update_slot_icon(slot_name: String, icon_node: TextureRect):
	if icon_node == null:
		return
		
	# 從 GameSaveManager 取得該裝備槽資料
	var slot_data = GameSaveManager.equipment_data.get(slot_name)
	var item_id = null
	
	# 相容字典格式 {"ID": 10001} 與舊有的直接數值格式
	if slot_data is Dictionary:
		item_id = slot_data.get("ID")
	else:
		item_id = slot_data
	
	# 如果該裝備槽有裝備
	if item_id != null and int(item_id) != 0:
		var item_info = GameData.item_data.get(str(int(item_id)))
		if item_info != null:
			var item_name = item_info.get("Name", "")
			var img_path = "res://Imgs/items/" + item_name + ".png"
			
			if FileAccess.file_exists(img_path):
				icon_node.texture = load(img_path)
			else:
				print("【貼圖警告】找不到裝備圖片檔：", img_path)
				icon_node.texture = null
		else:
			icon_node.texture = null
	else:
		# 載入預設背景圖案
		icon_node.texture = _get_default_texture(slot_name)

# 裝備槽預設圖案
func _get_default_texture(slot_name: String) -> Texture2D:
	var path_png = "res://Imgs/items/" + slot_name + "_default_icon.png"
	var path_svg = "res://Imgs/items/" + slot_name + "_default_icon.svg"
	
	if FileAccess.file_exists(path_png):
		return load(path_png)
	elif FileAccess.file_exists(path_svg):
		return load(path_svg)
	
	return null
