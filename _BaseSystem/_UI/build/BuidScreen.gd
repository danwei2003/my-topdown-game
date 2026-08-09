extends Control

@export var building_slot_scene: PackedScene = preload("res://_BaseSystem/Templates/BuildingSlot.tscn")
@onready var build_content: Control = $BuidPanel/M/V/Container/Build
@onready var factory_content: Control = $BuidPanel/M/V/Container/Factory
@onready var grid_container: GridContainer = $BuidPanel/M/V/Container/Build/ScrollContainer/M/GridContainer
@onready var intro_panel: Control = $BuidIntro

var selected_building_id: String = ""
var selected_building_data: Dictionary = {}
var current_preview_site: BuildingSite = null

var is_screen_open: bool = false

func _ready() -> void:
	# 加入 Group 方便 player.gd 或 HUD 呼叫
	add_to_group("BuildingScreen")
	# 遊戲剛啟動時隱藏，不自動執行畫面轉移
	visible = false

# ---------------------------------------------------
# 當 UI 被開啟時（例如玩家按 E 或靠近工廠開啟）
func open_screen() -> void:
	is_screen_open = true
	visible = true
	refresh_building_slots()

# 當 UI 被關閉時（例如玩家按 F 鍵退出）
func close_screen() -> void:
	is_screen_open = false
	visible = false
	
	# 清除半透明預覽
	if current_preview_site:
		current_preview_site.cancel_preview()
		current_preview_site = null

# ---------------------------------------------------
# 刷新建造列表
func refresh_building_slots() -> void:
	# 先清除前一個建築的預覽
	if current_preview_site:
		current_preview_site.cancel_preview()
		current_preview_site = null

	for child in grid_container.get_children():
		child.queue_free()

	var base_obj_data = GameData.base_obj_data
	var player_base_obj = GameSaveManager.baseObj_data
	var first_unbuilt_id = ""
	var first_unbuilt_data = {}

	for obj_id in base_obj_data.keys():
		var static_info = base_obj_data[obj_id]
		var is_exist = false
		if player_base_obj.has(obj_id):
			is_exist = player_base_obj[obj_id].get("Exist", false)
		if is_exist:
			continue

		if first_unbuilt_id == "":
			first_unbuilt_id = obj_id
			first_unbuilt_data = static_info

		var slot_instance = building_slot_scene.instantiate()
		grid_container.add_child(slot_instance)

		if slot_instance.has_method("setup"):
			slot_instance.setup(obj_id, static_info)

		if slot_instance.has_signal("slot_clicked"):
			slot_instance.slot_clicked.connect(_on_building_slot_clicked)

	# 預設選中第一個未建造的建築 Slot
	if first_unbuilt_id != "":
		_on_building_slot_clicked(first_unbuilt_id, first_unbuilt_data)
	else:
		selected_building_id = ""
		selected_building_data = {}
		if intro_panel and intro_panel.has_method("clear_info"):
			intro_panel.clear_info()

# ---------------------------------------------------
# 玩家點擊建築 Slot -> 觸發預覽與鏡頭對焦
func _on_building_slot_clicked(b_id: String, b_data: Dictionary) -> void:
	# 1. 重置前一個預覽點
	if current_preview_site:
		current_preview_site.cancel_preview()
		current_preview_site = null

	selected_building_id = b_id
	selected_building_data = b_data
	
	# 2. 更新 Intro 面板資訊
	if intro_panel and intro_panel.has_method("display_building_info"):
		intro_panel.display_building_info(b_id, b_data)

	# 3. 尋找地圖上 building_id 相符的實體點
	var sites = get_tree().get_nodes_in_group("building_sites")
	for site in sites:
		if site is BuildingSite and site.building_id == b_id:
			current_preview_site = site
			
			# 只要介面處於開啟狀態，點擊 Slot 必會顯示預覽與轉移鏡頭
			if is_screen_open:
				site.preview_building()
				site.focus_camera()
			break

# ---------------------------------------------------
# 執行建造
func request_build() -> void:
	if selected_building_id == "":
		return
		
	var success = GameSaveManager.build_structure(selected_building_id, selected_building_data)
	if success:
		if current_preview_site:
			current_preview_site.update_state()
			current_preview_site = null
		
		refresh_building_slots()

# ---------------------------------------------------
func _on_button_pressed() -> void:
	request_build()

func _on_ebtn_pressed() -> void:
	request_build()

func _on_btn_1_pressed() -> void:
	build_content.visible = true
	factory_content.visible = false

func _on_btn_2_pressed() -> void:
	build_content.visible = false
	factory_content.visible = true
	if intro_panel:
		intro_panel.visible = false
