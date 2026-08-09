extends Node

# 背包資料更新訊號
signal inventory_updated

const SAVE_PATH = "user://GameSaveManager.json"

var invItem_data: Dictionary = {}    # 背包物品數據 (slot_1 ~ slot_49)
var baseItem_data: Dictionary = {}   # 基地倉庫資源數據 ("10001": {"Amount": 999})
var baseObj_data: Dictionary = {}    # 基地建築解鎖數據 ("01": {"Exist": false})
var equipment_data: Dictionary = {}  # 玩家穿戴裝備數據 (MainHand / OffHand)

func _ready():
	print(SAVE_PATH)
	load_player_data()

# ---------------------------------------------------
# 工具：刪除字串與 ID 中的小數點
func _clean_id(item_id) -> String:
	if item_id == null:
		return ""
	var id_str = str(item_id).strip_edges()
	if id_str == "" or id_str == "null":
		return ""
	return str(int(float(id_str)))

# 載入時清除 JSON 資料小數點
func _clean_parsed_data(data: Dictionary) -> Dictionary:
	# baseItem_data
	if data.has("baseItem_data") and data["baseItem_data"] is Dictionary:
		var cleaned_base_item = {}
		for key in data["baseItem_data"].keys():
			var clean_key = _clean_id(key)
			var item_val = data["baseItem_data"][key]
			if item_val is Dictionary:
				cleaned_base_item[clean_key] = {"Amount": int(item_val.get("Amount", 0))}
		data["baseItem_data"] = cleaned_base_item

	# invItem_data
	if data.has("invItem_data") and data["invItem_data"] is Dictionary:
		for slot_key in data["invItem_data"].keys():
			var slot = data["invItem_data"][slot_key]
			if slot is Dictionary:
				if slot.get("ItemID") != null: slot["ItemID"] = int(slot["ItemID"])
				if slot.get("Amount") != null: slot["Amount"] = int(slot["Amount"])

	# baseObj_data
	if data.has("baseObj_data") and data["baseObj_data"] is Dictionary:
		var cleaned_base_obj = {}
		for key in data["baseObj_data"].keys():
			cleaned_base_obj[_clean_id(key)] = data["baseObj_data"][key]
		data["baseObj_data"] = cleaned_base_obj

	return data

# ---------------------------------------------------
# 載入/儲存數據
func load_player_data():
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		var json_str = file.get_as_text()
		file.close()
		
		var parsed_data = JSON.parse_string(json_str)
		if parsed_data is Dictionary:
			parsed_data = _clean_parsed_data(parsed_data)
			
			invItem_data = parsed_data.get("invItem_data", {})
			baseItem_data = parsed_data.get("baseItem_data", {})
			baseObj_data = parsed_data.get("baseObj_data", {})
			equipment_data = parsed_data.get("equipment_data", {})
			print("GameSaveManager 載入成功")
			inventory_updated.emit()
			return

	print("找不到存檔或解析失敗，初始化預設數據...")
	_init_default_data()

func save_player_data():
	var save_dict = {
		"invItem_data": invItem_data,
		"baseItem_data": baseItem_data,
		"baseObj_data": baseObj_data,
		"equipment_data": equipment_data
	}
	
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_dict, "\t"))
		file.close()
		print("GameSaveManager 儲存成功！")
		inventory_updated.emit()

func _init_default_data():
	invItem_data = {}
	for i in range(1, 50):
		invItem_data["slot_" + str(i)] = {"ItemID": null, "Amount": null}
		
	baseItem_data = {}
	baseObj_data = {}
	equipment_data = {
		"MainHand": {"ID": null},
		"OffHand": {"ID": null}
	}
	save_player_data()

# ---------------------------------------------------
# 基地倉庫管理
func get_base_item_amount(item_id) -> int:
	var clean_id = _clean_id(item_id)
	if clean_id == "":
		return 0
	var item_dict = baseItem_data.get(clean_id, {})
	return int(item_dict.get("Amount", 0))

func add_base_item(item_id, amount: int, auto_save: bool = true):
	var clean_id = _clean_id(item_id)
	if clean_id == "": return
	
	var current_amt = get_base_item_amount(clean_id)
	baseItem_data[clean_id] = {"Amount": current_amt + amount}
	if auto_save: save_player_data()

func consume_base_item(item_id, amount: int, auto_save: bool = true) -> bool:
	var clean_id = _clean_id(item_id)
	if clean_id == "": return false
		
	var current_amt = get_base_item_amount(clean_id)
	if current_amt >= amount:
		var new_amt = current_amt - amount
		baseItem_data[clean_id] = {"Amount": new_amt}
		print("【扣除成功】材料 ID: ", clean_id, " | 剩餘數量: ", new_amt)
		if auto_save: save_player_data()
		return true
		
	print("【扣除失敗】材料 ID: ", clean_id, " 資源不足！(持有: ", current_amt, ", 需要: ", amount, ")")
	return false

# ---------------------------------------------------
# 建築物建造
func build_structure(building_id: String, building_data: Dictionary) -> bool:
	var clean_b_id = _clean_id(building_id)
	if clean_b_id == "" or building_data.is_empty():
		print("【建造失敗】無效的建築 ID 或數據！")
		return false

	var can_build = true
	var materials_to_consume: Array = []

	for i in range(1, 4):
		var mat_key = "Material" + str(i) + "_ID"
		var price_key = "Material" + str(i) + "_price"
		
		var raw_id = building_data.get(mat_key)
		var raw_price = building_data.get(price_key)
		
		if raw_id != null and raw_price != null:
			var mat_id_str = str(raw_id).strip_edges()
			if mat_id_str != "" and mat_id_str != "null":
				var clean_id = _clean_id(mat_id_str)
				var mat_price = int(raw_price)
				
				if mat_price > 0:
					var current_have = get_base_item_amount(clean_id)
					if current_have < mat_price:
						can_build = false
						break
					else:
						materials_to_consume.append({"id": clean_id, "amount": mat_price})

	if not can_build:
		print("【建造失敗】資源不足！")
		return false

	for mat in materials_to_consume:
		consume_base_item(mat["id"], mat["amount"], false)

	if baseObj_data.has(clean_b_id):
		baseObj_data[clean_b_id]["Exist"] = true
	else:
		baseObj_data[clean_b_id] = {"Exist": true}

	save_player_data()
	print("【建造成功】建築 ID: ", clean_b_id)
	return true

# ---------------------------------------------------
# 背包增刪
func add_item(item_id: int, amount: int = 1) -> bool:
	for slot_key in invItem_data.keys():
		var slot = invItem_data[slot_key]
		if slot.get("ItemID") == item_id:
			slot["Amount"] = int(slot.get("Amount", 0)) + amount
			save_player_data()
			return true

	for slot_key in invItem_data.keys():
		var slot = invItem_data[slot_key]
		if slot.get("ItemID") == null or int(slot.get("ItemID", 0)) == 0:
			slot["ItemID"] = item_id
			slot["Amount"] = amount
			save_player_data()
			return true

	print("背包已滿！")
	return false

func remove_item(item_id: int, amount: int = 1) -> bool:
	for slot_key in invItem_data.keys():
		var slot = invItem_data[slot_key]
		if slot.get("ItemID") == item_id:
			var current_amt = int(slot.get("Amount", 0))
			if current_amt > amount:
				slot["Amount"] = current_amt - amount
			else:
				slot["ItemID"] = null
				slot["Amount"] = null
			save_player_data()
			return true
	return false
