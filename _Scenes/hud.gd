extends CanvasLayer
class_name  HUD
@onready var packg_panel = $UIroot
@export var specific_cursor_texture: Texture2D
var previous_cursor_texture: Texture2D

func _ready() -> void:
	# 1. 遊戲一進入這個場景，先偷偷記下原本的游標圖片
	previous_cursor_texture = Cursor.sprite.texture
	
	# 2. 把全域游標替換成這個場景專屬的圖片
	if specific_cursor_texture != null:
		Cursor.sprite.texture = specific_cursor_texture
		
func _on_setting_btn_pressed() -> void:
	pass # Replace with function body.


func _on_inventory_btn_pressed() -> void:
	packg_panel.visible = !packg_panel.visible
	
	var intro_panel = get_tree().get_first_node_in_group("ItemIntroPanel")
	if intro_panel and intro_panel.has_method("hide_info"):
		intro_panel.hide_info()
		
func _exit_tree() -> void:
	# 3. 離開時，乖乖把游標還原成進來之前的樣子
	if Cursor != null and Cursor.sprite != null:
		Cursor.sprite.texture = previous_cursor_texture
	
