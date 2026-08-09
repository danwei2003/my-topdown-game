extends Node

# 靜態資料庫
var item_data: Dictionary = {}      # 物品資料 (ItemData)
var base_obj_data: Dictionary = {}  # 建築物資料 (BaseObjData)

func _ready():
	var file_path = "res://_UiSystem/data/GameData.json"
	
	if FileAccess.file_exists(file_path):
		var json_string = FileAccess.get_file_as_string(file_path)
		var parsed_data = JSON.parse_string(json_string)
		
		if parsed_data != null and parsed_data is Dictionary:
			# 1. 支援新版多模組 GameData.json 結構
			if parsed_data.has("ItemData") or parsed_data.has("BaseObjData"):
				item_data = parsed_data.get("ItemData", {})
				base_obj_data = parsed_data.get("BaseObjData", {})
			# 2. 相容舊版單一物品 JSON 結構
			else:
				item_data = parsed_data
				
			print("GameData 載入成功。全域物品數：", item_data.size(), "，全域建築數：", base_obj_data.size())
		else:
			print("【錯誤】GameData.json 解析失敗或格式非 Dictionary。")
	else:
		print("【錯誤】找不到檔案：", file_path)


# ===================================================
# 取得單一物品的靜態屬性
func get_item(item_id) -> Dictionary:
	if item_id == null: return {}
	return item_data.get(str(item_id), {})

# 取得單一建築物的靜態屬性
func get_base_obj(obj_id) -> Dictionary:
	if obj_id == null: return {}
	# 處理 ID 補零（例如傳入數字 1 或字串 "1" 時轉成 "01"）
	var formatted_id = obj_id
	if str(obj_id).is_valid_int():
		formatted_id = "%02d" % int(obj_id)
		
	return base_obj_data.get(str(formatted_id), {})
