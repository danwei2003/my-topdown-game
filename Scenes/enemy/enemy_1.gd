extends CharacterBody2D
class_name enemy

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
@onready var hurtsound: AudioStreamPlayer = $hurtsound
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var playerdetector: Area2D = $playerdetector


var can_move:bool=true

func _physics_process(delta: float) -> void:#每s呼叫60次
	if not Global.player_ref:return
	if not can_move: return
	var dir := global_position.direction_to(Global.player_ref.global_position)#獲取玩家全局位置
	velocity=dir*50.0
	move_and_slide()
	rotate_enemy()
	
func rotate_enemy()->void:#判斷左右翻轉圖片
	if global_position.x > Global.player_ref.global_position.x:
		animated_sprite_2d.flip_h = true
	elif global_position.x < Global.player_ref.global_position.x:
		animated_sprite_2d.flip_h = false


func _on_playerdetector_body_entered(body: Node2D) -> void:#死亡動畫
	animated_sprite_2d.play("die")
	await animated_sprite_2d.animation_finished#等待死亡動畫結束
	EventBus.on_enemy_die.emit()
	queue_free()
