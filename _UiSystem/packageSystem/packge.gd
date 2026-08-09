extends Control

var template_inv_slot = preload("res://_UiSystem/Templates/inventory_slot.tscn")
@onready var gridcontainer = get_node("InventoryPanel/M/V/ScrollContainer/GridContainer")

func _ready():
	# 綁定訊號，只要 GameSaveManager 資料存檔變動就會自動刷新 UI
	GameSaveManager.inventory_updated.connect(update_ui)
	update_ui()

# 背包畫面渲染
func update_ui():
	# 清空舊格子
	for child in gridcontainer.get_children():
		child.queue_free()
		
	# 生成 slot_1 ~ slot_49
	for i in range(1, 50):
		var slot_key = "slot_" + str(i)
		var inv_slot_new = template_inv_slot.instantiate()
		
		# 獲取子節點 Icon 與 Label
		var icon_node = inv_slot_new.get_node_or_null("Icon")
		var amount_label = inv_slot_new.get_node_or_null("AmountLabel")
		
		if icon_node and "my_slot_key" in icon_node:
			icon_node.my_slot_key = slot_key
		
		# 取得 slot 資料（預設改為 ItemID / Amount）
		var slot_data = GameSaveManager.invItem_data.get(slot_key, {"ItemID": null, "Amount": null})
		var item_id = slot_data.get("ItemID")
		
		if item_id != null and int(item_id) != 0:
			var item_info = GameData.item_data.get(str(int(item_id)))
			if item_info != null and icon_node != null:
				var item_name = item_info.get("Name", "")
				icon_node.texture = load("res://Imgs/items/" + item_name + ".png")
				icon_node.show()
				
				var item_amount = slot_data.get("Amount")
				if amount_label != null:
					if item_amount != null and int(item_amount) > 1:
						amount_label.text = str(int(item_amount))
						amount_label.show()
					else:
						amount_label.hide()
			else:
				if icon_node != null: icon_node.texture = null
				if amount_label != null: amount_label.hide()
		else:
			if icon_node != null: icon_node.texture = null
			if amount_label != null: amount_label.hide()
			
		gridcontainer.add_child(inv_slot_new, true)


# ===================================================
# 測試按鈕區域（GameSaveManager 存檔後會自動觸發 update_ui）
# ===================================================

# 【按鈕測試 1：獲得一把劍 (10001)】
func _on_button_pressed() -> void:
	GameSaveManager.add_item(10001, 1)

# 【按鈕測試 2：消耗一把劍 (10001)】
func _on_button_2_pressed() -> void:
	GameSaveManager.remove_item(10001, 1)

# 【按鈕測試 3：獲得一個盾 (10002)】
func _on_button_3_pressed() -> void:
	GameSaveManager.add_item(10002, 1)

# 【按鈕測試 4：消耗一個盾 (10002)】
func _on_button_4_pressed() -> void:
	GameSaveManager.remove_item(10002, 1)

# 【按鈕測試 5：獲得一個寶石 (10017)】
func _on_button_5_pressed() -> void:
	GameSaveManager.add_item(10017, 1)

# 【按鈕測試 6：獲得99個寶石 (10017)】
func _on_button_6_pressed() -> void:
	GameSaveManager.add_item(10017, 99)

# 【按鈕測試 7：消耗10個寶石 (10017)】
func _on_button_7_pressed() -> void:
	GameSaveManager.remove_item(10017, 10)
