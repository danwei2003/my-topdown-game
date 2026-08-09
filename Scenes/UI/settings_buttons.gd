extends Control

signal close_requested
signal return_to_menu_requested

@export var is_in_game: bool = false 

@onready var music_label: Label = %MusicLabel
@onready var sfx_label: Label = %SFXLabel
@onready var window_label: Label = %WindowLabel

# 抓取我們剛剛設定好 % 的兩個按鈕
@onready var return_menu_btn: TextureButton = %ReturnMenuButton
@onready var back_btn: TextureButton = %BackButton

func _ready() -> void:
	# 如果在遊戲中，顯示返回菜單按鈕；如果在主菜單，就隱藏它
	if is_in_game:
		return_menu_btn.show()
	else:
		return_menu_btn.hide()

	# 初始化音效與視窗
	update_audio_bus("Music", music_label, Global.settings.music)
	update_audio_bus("SFX", sfx_label, Global.settings.sfx)
	update_fullscreen(Global.settings.fullscreen)

func update_audio_bus(bus_name: String, label: Label, is_on: bool) -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index(bus_name), not is_on)
	label.text = "%s: %s" % [bus_name, "ON" if is_on else "OFF"]

func update_fullscreen(is_on: bool) -> void:
	var mode = DisplayServer.WINDOW_MODE_FULLSCREEN if is_on else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(mode)
	window_label.text = "FULLSCREEN" if is_on else "WINDOWED"

# --- 記得在右側面板把這五個按鈕的 pressed() 訊號，連接到這個腳本裡 ---

func _on_music_button_pressed() -> void:
	Global.settings.music = not Global.settings.music
	update_audio_bus("Music", music_label, Global.settings.music)

func _on_sfx_button_pressed() -> void:
	Global.settings.sfx = not Global.settings.sfx
	update_audio_bus("SFX", sfx_label, Global.settings.sfx)

func _on_window_button_pressed() -> void:
	Global.settings.fullscreen = not Global.settings.fullscreen
	update_fullscreen(Global.settings.fullscreen)

func _on_back_button_pressed() -> void:
	emit_signal("close_requested")

func _on_return_menu_button_pressed() -> void:
	emit_signal("return_to_menu_requested")
	
func _input(event: InputEvent) -> void:
	# 如果在遊戲中、選單是開著的狀態，且按下了 ESC
	if is_in_game and visible and event.is_action_pressed("ui_cancel"):
		emit_signal("close_requested") # 發送關閉訊號給戰場
		get_viewport().set_input_as_handled() # 消耗掉這次按鍵，避免衝突
