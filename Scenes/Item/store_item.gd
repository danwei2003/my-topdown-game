extends Area2D
class_name StoreItem
@onready var glow: Sprite2D = $Glow
@onready var sprite: Sprite2D = $Sprite
@onready var price: RichTextLabel = $Price

#保存不同品質物品發光顏色
@export var common_glow: Color
@export var rare_glow: Color
@export var epic_glow: Color

var data: ItemData
var can_buy_item: bool


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func setup(item_data: ItemData) -> void:#設定道具數值
	data = item_data
	sprite.texture = data.icon
	glow.self_modulate = get_rarity_color()
	price.text = "[code][img=10]Sprites/coin.png[/img][/code] %s" % data.price
	
	
func get_rarity_color() -> Color:#讀取稀有度
	match data.rarity:
		"Common":
			return common_glow
		"Rare":
			return rare_glow
		"Epic":
			return epic_glow
	return Color.WHITE
	
func buy_item() -> void:#購買道具後生效
	if not data: return
	match data.id:
		"Potion":
			Global.player_ref.health_component.heal(data.value)
		"SpeedBoost":
			Global.player_ref.data.move_speed += data.value
	queue_free()
	
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept") and can_buy_item:
		buy_item()

func _on_body_entered(body: Node2D) -> void:
	can_buy_item=true


func _on_body_exited(body: Node2D) -> void:
	can_buy_item=false
