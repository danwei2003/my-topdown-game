extends BoxContainer

@onready var icon_texture: TextureRect = $Icon
@onready var price_label: Label = $Price
@onready var have_label: Label = $Have

func setup(material_id: String, needed_price: int) -> void:
	# 1. 修正小數點問題：將 "10010.0" 先轉 float 再轉 int，最後轉回乾淨的字串 "10010"
	var clean_id = str(int(float(material_id)))
	
	# 2. 取得 ItemData 內的材料資料
	var mat_info = GameData.get_item(clean_id)
	
	# 3. 讀取 ItemData 中的 "Name" 欄位 (如 "Screw", "Wire")
	var mat_name = mat_info.get("Name", "")
	

	# 4. 載入 Icon 圖示 (對應 Name.png)
	if icon_texture:
		if mat_name != "":
			var img_path = "res://Imgs/items/" + str(mat_name) + ".png"
			
			if ResourceLoader.exists(img_path):
				icon_texture.texture = load(img_path)
			else:
				print("【警告】找不到圖片檔案：", img_path)
		else:
			print("【警告】ItemData 找不到對應資料，ID: ", clean_id)

	# 5. 設定需求數量 Price
	if price_label:
		price_label.text = str(needed_price)
		
	# 6. 取得倉庫持有量並顯示 Have (格式: "(999)")
	var current_have = GameSaveManager.get_base_item_amount(clean_id)
	if have_label:
		have_label.text = "(" + str(current_have) + ")"
		
		# 資源不足時顯示紅色提示
		if current_have < needed_price:
			have_label.modulate = Color.RED
		else:
			have_label.modulate = Color.WHITE
