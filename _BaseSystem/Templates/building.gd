extends Area2D
class_name BuildingSite

# Inspector 直接設定建築 ID（例如 "1", "2" 等，對應 BaseObjData 的 Key）
@export var building_id: String = "1"

# 圖片所在的資料夾路徑
const BUILDINGS_PATH: String = "res://Imgs/buldings/"

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $BuildingCamera

var is_built: bool = false

func _ready() -> void:
	add_to_group("building_sites")
	load_building_texture()
	update_state()

# 根據 building_id 查詢 GameData 內的 Obj_name 並載入圖片
func load_building_texture() -> void:
	if sprite == null:
		return
		
	# 從全域資料庫取得對應 ID 的資料
	var base_obj_data = GameData.base_obj_data
	if base_obj_data.has(building_id):
		var obj_info = base_obj_data[building_id]
		var obj_name = obj_info.get("Obj_name", "")
		
		# 拼出完整的圖片路徑 (例如 res://_BaseSystem/_img/Obj_img1.png)
		var texture_path = BUILDINGS_PATH + obj_name + ".png"
		
		if ResourceLoader.exists(texture_path):
			sprite.texture = load(texture_path)
		else:
			print("【警告】找不到建築圖片檔：", texture_path)

# 根據玩家存檔更新顯示與碰撞狀態
func update_state() -> void:
	var player_base_obj = GameSaveManager.baseObj_data
	if player_base_obj.has(building_id):
		is_built = player_base_obj[building_id].get("Exist", false)
	else:
		is_built = false
	
	visible = is_built
	modulate.a = 1.0 if is_built else 0.0

	# 動態開關 StaticBody2D 的碰撞（若未建造則停用碰撞阻擋）
	if has_node("StaticBody2D/CollisionShape2D"):
		$StaticBody2D/CollisionShape2D.disabled = not is_built

# 預覽模式：半透明顯示 (0.5 Alpha)
func preview_building() -> void:
	if is_built:
		return
		
	# 預覽時確保貼圖有載入
	load_building_texture()
	visible = true
	modulate.a = 0.5

# 取消預覽
func cancel_preview() -> void:
	if not is_built:
		visible = false
		modulate.a = 0.0

# 鏡頭聚焦
func focus_camera() -> void:
	if camera:
		camera.make_current()
