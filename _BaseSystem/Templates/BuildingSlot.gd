extends Control

signal slot_clicked(building_id, building_data)

var current_building_id: String = ""
var current_building_data: Dictionary = {}

@export var hover_scale: Vector2 = Vector2(1.15, 1.15)
@export var animation_duration: float = 0.15

@onready var icon_texture: TextureRect = get_node_or_null("M/Icon")
@onready var name_label: Label = get_node_or_null("M/NameLabel")

var scale_tween: Tween

func _ready() -> void:
	resized.connect(_update_pivot_offset)
	_update_pivot_offset()
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

func _update_pivot_offset() -> void:
	pivot_offset = size / 2.0

func setup(b_id: String, b_data: Dictionary) -> void:
	current_building_id = b_id
	current_building_data = b_data
	
	var obj_name = b_data.get("Obj_name", b_data.get("Name", ""))
	
	if name_label != null:
		name_label.text = str(obj_name)
	
	if icon_texture != null and obj_name != "":
		var img_path = "res://_BaseSystem/_img/" + str(obj_name) + ".png"
		if FileAccess.file_exists(img_path):
			icon_texture.texture = load(img_path)
			icon_texture.show()
		else:
			print("【貼圖警告】找不到建築圖片：", img_path)

func _on_mouse_entered() -> void:
	_play_scale_animation(hover_scale)

func _on_mouse_exited() -> void:
	_play_scale_animation(Vector2.ONE)

func _play_scale_animation(target_scale: Vector2) -> void:
	if scale_tween and scale_tween.is_running():
		scale_tween.kill()
		
	scale_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	scale_tween.tween_property(self, "scale", target_scale, animation_duration)

# 點擊事件，發送訊號給 BuildScreen
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		slot_clicked.emit(current_building_id, current_building_data)
		accept_event()
