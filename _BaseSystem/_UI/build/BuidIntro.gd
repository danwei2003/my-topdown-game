extends Control

@export var price_slot_scene: PackedScene = preload("res://_BaseSystem/Templates/Price.tscn")

@onready var title_label: Label = $M/V/title
@onready var intro_label: Control = $M/V/intro 
@onready var price_container: HBoxContainer = $M/V/H

func display_building_info(b_id: String, b_data: Dictionary) -> void:
	show()
	
	# 更新標題
	if title_label:
		title_label.text = str(b_data.get("Obj_title", b_data.get("Obj_name", "未命名建築")))

	# 更新簡介
	if intro_label:
		var text_content = str(b_data.get("Obj_intro", b_data.get("Intro", "暫無說明。")))
		if intro_label is TextEdit:
			intro_label.deselect()
			intro_label.set_caret_column(0)
			intro_label.set_caret_line(0)
			intro_label.text = text_content
		elif "text" in intro_label:
			intro_label.text = text_content

	# 清空舊 Price 預置物
	if price_container:
		for child in price_container.get_children():
			child.queue_free()

	# 讀取材料需求
	for i in range(1, 4):
		var mat_key = "Material" + str(i) + "_ID"
		var price_key = "Material" + str(i) + "_price"
		var raw_id = b_data.get(mat_key)
		var raw_price = b_data.get(price_key)
		
		if raw_id != null and raw_price != null:
			var mat_id_str = str(raw_id).strip_edges()
			if mat_id_str != "" and mat_id_str != "null":
				var clean_id = str(int(float(mat_id_str)))
				var mat_price = int(raw_price)
				
				if mat_price > 0:
					var price_instance = price_slot_scene.instantiate()
					price_container.add_child(price_instance)
					
					if price_instance.has_method("setup"):
						price_instance.setup(clean_id, mat_price)

func clear_info() -> void:
	if title_label: title_label.text = ""
	if intro_label:
		if intro_label is TextEdit:
			intro_label.deselect()
			intro_label.set_caret_column(0)
			intro_label.set_caret_line(0)
		if "text" in intro_label:
			intro_label.text = ""
			
	if price_container:
		for child in price_container.get_children():
			child.queue_free()
