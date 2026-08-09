extends TextureRect

@onready var current_slot: String = get_parent().name

# 載入預設裝備圖案
func _safe_load_default_texture(slot_name: String) -> Texture2D:
	var path_png = "res://Assets/UI_Elements/" + slot_name + "_default_icon.png"
	var path_svg = "res://Assets/UI_Elements/" + slot_name + "_default_icon.svg"
	
	if FileAccess.file_exists(path_png):
		return load(path_png)
	elif FileAccess.file_exists(path_svg):
		return load(path_svg)

	return null

# 輔助函式：從 GameSaveManager 安全取得裝備 ID (相容字典與數值格式)
func _get_equip_item_id(slot_name: String):
	var slot_data = GameSaveManager.equipment_data.get(slot_name)
	if slot_data is Dictionary:
		return slot_data.get("ID")
	return slot_data


# ===================================================
# 拖拽開始 (Drag Begin)
# ===================================================
func _get_drag_data(_at_position: Vector2) -> Variant:
	var current_item_id = _get_equip_item_id(current_slot)
	
	if current_item_id == null or int(current_item_id) == 0:
		return null
		
	var data = {}
	data["origin_node"] = self
	data["origin_panel"] = "CharacterSheet"
	data["origin_item_id"] = int(current_item_id)
	data["origin_amount"] = 1
	data["origin_equipment_slot"] = current_slot
	data["origin_texture"] = texture
	
	var item_info = GameData.get_item(current_item_id)
	var hand_type = item_info.get("EquipmentSlot", "")
	data["is_two_handed"] = (hand_type == "TwoHanded")
	
	# 設定拖拽預覽圖示
	var drag_texture = TextureRect.new()
	drag_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	drag_texture.texture = texture
	drag_texture.size = Vector2(100, 100)
	
	var control = Control.new()
	control.add_child(drag_texture)
	drag_texture.position = -0.5 * drag_texture.size
	set_drag_preview(control)
	
	return data


# ===================================================
# 拖拽檢查 (Can Drop)
# ===================================================
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var drag_item_id = data.get("origin_item_id")
	if drag_item_id == null:
		return false
		
	var item_info = GameData.get_item(drag_item_id)
	var drag_hand_type = item_info.get("EquipmentSlot", "")

	# 1. 從背包拖曳過來穿上
	if data["origin_panel"] == "Inventory":
		if drag_hand_type != "OneHanded" and drag_hand_type != "TwoHanded" and drag_hand_type != "Shield":
			return false
			
		# 雙手武器：必須主副手皆空才能裝備
		if drag_hand_type == "TwoHanded":
			var main_val = _get_equip_item_id("MainHand")
			var off_val = _get_equip_item_id("OffHand")
			if (main_val == null or int(main_val) == 0) and (off_val == null or int(off_val) == 0):
				return true
			return false
		else:
			# 單手裝備：若當前主手是雙手武器，則不允許直接裝備
			var main_id = _get_equip_item_id("MainHand")
			if main_id != null and int(main_id) != 0:
				var main_info = GameData.get_item(main_id)
				if main_info.get("EquipmentSlot", "") == "TwoHanded":
					return false
			return true

	# 2. 裝備欄之間互換 (主手 <-> 副手)
	elif data["origin_panel"] == "CharacterSheet":
		# 雙手武器不允許移動互換
		if data.get("is_two_handed", false):
			return false
			
		var target_current_id = _get_equip_item_id(current_slot)
		if target_current_id != null and int(target_current_id) != 0:
			var target_info = GameData.get_item(target_current_id)
			if target_info.get("EquipmentSlot", "") == "TwoHanded":
				return false
				
			data["target_item_id"] = int(target_current_id)
			data["target_texture"] = texture
		else:
			data["target_item_id"] = null
			data["target_texture"] = null
			
		return true

	return false


# ===================================================
# 拖拽放下 (Drop)
# ===================================================
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var target_slot = current_slot
	var drag_item_id = data["origin_item_id"]
	var item_info = GameData.get_item(drag_item_id)
	var drag_hand_type = item_info.get("EquipmentSlot", "")

	# 1. 背包裝備到裝備欄 (Inventory -> CharacterSheet)
	if data["origin_panel"] == "Inventory":
		var origin_slot_key = data["origin_slot_key"]
		
		if drag_hand_type == "TwoHanded":
			# 雙手武器占據主副手
			GameSaveManager.equipment_data["MainHand"] = {"ID": drag_item_id}
			GameSaveManager.equipment_data["OffHand"] = {"ID": drag_item_id}
			
			# 背包該格子清空
			GameSaveManager.invItem_data[origin_slot_key]["ItemID"] = null
			GameSaveManager.invItem_data[origin_slot_key]["Amount"] = null
			
			var main_rect = get_parent().get_parent().get_node_or_null("MainHand/Icon")
			var off_rect = get_parent().get_parent().get_node_or_null("OffHand/Icon")
			if main_rect: main_rect.texture = data["origin_texture"]
			if off_rect: off_rect.texture = data["origin_texture"]
		else:
			# 單手裝備 / 盾牌
			var target_old_item_id = _get_equip_item_id(target_slot)
			GameSaveManager.equipment_data[target_slot] = {"ID": drag_item_id}
			texture = data["origin_texture"]
			
			if target_old_item_id != null and int(target_old_item_id) != 0:
				# 若原本已有裝備，將舊裝備放入背包原格子
				GameSaveManager.invItem_data[origin_slot_key]["ItemID"] = target_old_item_id
				GameSaveManager.invItem_data[origin_slot_key]["Amount"] = 1
				data["origin_node"].texture = data["target_texture"]
			else:
				# 背包原格子清空
				GameSaveManager.invItem_data[origin_slot_key]["ItemID"] = null
				GameSaveManager.invItem_data[origin_slot_key]["Amount"] = null
				data["origin_node"].texture = null
				
	# 2. 主副手裝備互換
	elif data["origin_panel"] == "CharacterSheet":
		var origin_slot = data["origin_equipment_slot"]
		var target_old_item_id = _get_equip_item_id(target_slot)
		
		GameSaveManager.equipment_data[target_slot] = {"ID": drag_item_id}
		GameSaveManager.equipment_data[origin_slot] = {"ID": target_old_item_id}
		
		texture = data["origin_texture"]
		if target_old_item_id != null and int(target_old_item_id) != 0:
			data["origin_node"].texture = data["target_texture"]
		else:
			data["origin_node"].texture = _safe_load_default_texture(origin_slot)

	# 存檔並自動發送 UI 刷新訊號
	GameSaveManager.save_player_data()


# ===================================================
# 點擊顯示裝備資訊
# ===================================================
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var current_item_id = _get_equip_item_id(current_slot)
		
		if current_item_id != null and int(current_item_id) != 0:
			var intro_panel = get_tree().get_first_node_in_group("ItemIntroPanel")
			if intro_panel and intro_panel.has_method("display_item_info"):
				# 裝備數量固定為 1
				intro_panel.display_item_info(int(current_item_id), 1)
