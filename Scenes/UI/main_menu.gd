extends Control
class_name MainMenu

@export var menu_cursor: Texture2D

@onready var main_buttons: Control = $MainButtons
# 這裡抓取的就是你剛剛做好的、帶有 🎬 圖示的設定選單模組
@onready var settings_buttons: Control = $SettingsButtons 

@onready var ui_sound: AudioStreamPlayer = $UISound
@onready var hover_sound: AudioStreamPlayer = $HoverSound

func _ready() -> void:
	Cursor.sprite.texture = menu_cursor
	
	# 【關鍵對接】監聽設定選單發出的「關閉請求 (close_requested)」訊號
	settings_buttons.close_requested.connect(_on_settings_menu_closed)

# ----------------- 主菜單原本的三個按鈕 -----------------

func _on_play_button_pressed() -> void:
	ui_sound.play()
	Transition.transition_to("res://Scenes/UI/CharacterSelection/character_selection.tscn")

func _on_settings_button_pressed() -> void:
	ui_sound.play()
	# 播放選單滑出的動畫
	var tween := create_tween()
	tween.tween_property(main_buttons, "global_position:y", 350, 0.2)
	tween.tween_interval(0.1)
	tween.tween_property(settings_buttons, "global_position:x", 145, 0.3)

func _on_quit_button_pressed() -> void:
	ui_sound.play()
	Global.save_data()
	get_tree().quit()

# ----------------- 接收到設定選單訊號後的動作 -----------------

func _on_settings_menu_closed() -> void:
	ui_sound.play()
	# 播放選單收回的動畫
	var tween := create_tween()
	tween.tween_property(settings_buttons, "global_position:x", 558.0, 0.3)
	tween.tween_interval(0.1)
	tween.tween_property(main_buttons, "global_position:y", 115, 0.2)

# ----------------- 其他音效與系統存檔 -----------------

func _on_button_mouse_entered() -> void:
	hover_sound.play()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Global.save_data()
