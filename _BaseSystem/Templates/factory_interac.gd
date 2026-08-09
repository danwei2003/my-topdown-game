extends Area2D
class_name Factory

@export var factory_id: String = "factory_a"
@export var factory_name: String = "加工廠 A"

@onready var factory_camera: Camera2D = $FactoryCamera
@onready var Ebtn: Panel = $Ebtn

func _ready():
	Ebtn.hide()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D):
	if body is CharacterBody2D:
		Ebtn.show()

func _on_body_exited(body: Node2D):
	if body is CharacterBody2D:
		Ebtn.hide()

# 鏡頭聚焦 (當玩家按下 E 鍵互動時呼叫)
func focus_camera():
	Ebtn.hide()
	
	if factory_camera:
		factory_camera.make_current()

# 離開選單（重置鏡頭）
func unfocus_camera():
	if has_overlapping_bodies():
		Ebtn.show()

# 取得工廠資料
func get_factory_info() -> Dictionary:
	return {
		"id": factory_id,
		"name": factory_name
	}
