extends TextureRect

var my_slot_key: String = ""

# 載入預設裝備圖案
func _safe_load_default_texture(slot_name: String) -> Texture2D:
	var path_png = "res://Assets/UI_Elements/" + slot_name + "_default_icon.png"
	var path_svg = "res://Assets/UI_Elements/" + slot_name + "_default_icon.svg"
	
	if FileAccess.file_exists(path_png):
		return load(path_png)
	elif FileAccess.file_exists(path_svg):
		return load(path_svg)
	return null


# ===================================================
# 拖拽開始 (Drag Begin)
# ===================================================
func _get_drag_data(_at_position: Vector2) -> Variant:
	if my_slot_key == "":
		return null
		
	var slot_data = GameSaveManager.invItem_data.get(my_slot_key)
	if slot_data == null:
		return null
		
	# 抓取 ItemID 與 Amount
	var item_id = slot_data.get("ItemID")
	var item_amount = slot_data.get("Amount", 1)
	
	if item_id == null or int(item_id) == 0:
		return null
		
	# 打包拖拽資料
	var data = {}
	data["origin_node"] = self
	data["origin_panel"] = "Inventory"
	data["origin_slot_key"] = my_slot_key  
	data["origin_item_id"] = int(item_id)
	data["origin_amount"] = int(item_amount) if item_amount != null else 1
	data["origin_texture"] = texture
	
	# 從 GameData 取得裝備部位
	var item_info = GameData.get_item(item_id)
	data["origin_equipment_slot"] = item_info.get("EquipmentSlot", "")
	
	# 設定拖拽跟隨圖案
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
	if my_slot_key == "":
		return false
		
	var slot_data = GameSaveManager.invItem_data.get(my_slot_key, {"ItemID": null, "Amount": null})
	var target_item = slot_data.get("ItemID")
	var target_amount = slot_data.get("Amount", 0)
	
	# 背包目標格是空的
	if target_item == null or int(target_item) == 0:
		data["target_item_id"] = null
		data["target_amount"] = null
		data["target_texture"] = null
		return true
		
	# 背包目標格有東西
	else:
		data["target_item_id"] = int(target_item)
		data["target_amount"] = int(target_amount) if target_amount != null else 1
		data["target_texture"] = texture
		
		# 從角色裝備面板拖過來時的互換規則
		if data["origin_panel"] == "CharacterSheet":
			var origin_info = GameData.get_item(data["origin_item_id"])
			
			# 雙手武器不允許直接與非空格子交換
			if origin_info.get("EquipmentSlot", "") == "TwoHanded":
				return false
				
			var target_info = GameData.get_item(target_item)
			var target_equip_slot = target_info.get("EquipmentSlot", "")
			
			# 背包目標物品必須可配戴於手部才能進行替換
			if target_equip_slot == "OneHanded" or target_equip_slot == "Shield":
				return true
			return false
		else:
			return true


# ===================================================
# 拖拽放下 (Drop)
# ===================================================
func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var target_slot_key = my_slot_key
	
	# 1. 背包內部移動/交換
	if data["origin_panel"] == "Inventory":
		var origin_slot_key = data["origin_slot_key"]
		
		# 起始格放入目標格的物品
		GameSaveManager.invItem_data[origin_slot_key]["ItemID"] = data["target_item_id"]
		GameSaveManager.invItem_data[origin_slot_key]["Amount"] = data["target_amount"]
		data["origin_node"].texture = data["target_texture"]
		
		# 目標格放入起始格的物品
		GameSaveManager.invItem_data[target_slot_key]["ItemID"] = data["origin_item_id"]
		GameSaveManager.invItem_data[target_slot_key]["Amount"] = data["origin_amount"]
		texture = data["origin_texture"]

	# 2. 卸下裝備放回背包 (CharacterSheet -> Inventory)
	elif data["origin_panel"] == "CharacterSheet":
		var origin_slot = data["origin_equipment_slot"]
		var origin_item_id = data["origin_item_id"]
		var origin_info = GameData.get_item(origin_item_id)
		var origin_hand_type = origin_info.get("EquipmentSlot", "")
		
		if origin_hand_type == "TwoHanded":
			# 雙手裝備卸下：主副手皆設為 null
			GameSaveManager.equipment_data["MainHand"] = {"ID": null}
			GameSaveManager.equipment_data["OffHand"] = {"ID": null}
			
			var main_rect = data["origin_node"].get_parent().get_parent().get_node_or_null("MainHand/Icon")
			var off_rect = data["origin_node"].get_parent().get_parent().get_node_or_null("OffHand/Icon")
			if main_rect: main_rect.texture = _safe_load_default_texture("MainHand")
			if off_rect: off_rect.texture = _safe_load_default_texture("OffHand")
			
			GameSaveManager.invItem_data[target_slot_key]["ItemID"] = origin_item_id
			GameSaveManager.invItem_data[target_slot_key]["Amount"] = 1
			texture = data["origin_texture"]
		else:
			# 單手裝備卸下
			var target_old_item_id = data["target_item_id"]
			
			GameSaveManager.invItem_data[target_slot_key]["ItemID"] = origin_item_id
			GameSaveManager.invItem_data[target_slot_key]["Amount"] = 1
			texture = data["origin_texture"]
			
			if target_old_item_id != null:
				# 將原本背包裡的裝備替換穿上
				GameSaveManager.equipment_data[origin_slot] = {"ID": target_old_item_id}
				data["origin_node"].texture = data["target_texture"]
			else:
				# 空格卸下，裝備欄清空
				GameSaveManager.equipment_data[origin_slot] = {"ID": null}
				data["origin_node"].texture = _safe_load_default_texture(origin_slot)

	# 存檔並自動觸發 UI 廣播
	GameSaveManager.save_player_data()


# ===================================================
# 點擊物品顯示資訊
# ===================================================
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if my_slot_key == "":
			return
			
		var slot_data = GameSaveManager.invItem_data.get(my_slot_key)
		if slot_data != null:
			var item_id = slot_data.get("ItemID")
			var amount = slot_data.get("Amount", 1)
			
			var intro_panel = get_tree().get_first_node_in_group("ItemIntroPanel")
			
			if item_id != null and int(item_id) != 0:
				# 顯示資訊
				if intro_panel and intro_panel.has_method("display_item_info"):
					intro_panel.display_item_info(int(item_id), int(amount) if amount != null else 1)
					accept_event()
			else:
				# 點擊空格時關閉資訊面板
				if intro_panel and intro_panel.has_method("hide_info"):
					intro_panel.hide_info()
					accept_event()
