extends CharacterBody2D
class_name enemy

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
#怪物類型
@export_enum("Chase","Weapon","Melee")var enemy_type="Chase"
#怪物行為
enum EnemyStates {
	FINDING_DESTINATION,#尋找目標位置
	MOVING,#朝目標位置移動
	ATTACKING,#到達目標位置發動攻擊並開始射擊玩家
	CHASING
}

@onready var hurtsound: AudioStreamPlayer = $hurtsound
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var playerdetector: Area2D = $playerdetector
@onready var health_bar: ProgressBar = $HealthBar
@onready var health_component: HealthComponent = $HealthComponent
@onready var enemy_dector: Area2D = $EnemyDector
@export var dead_texture: Texture2D
@export var weapon: WeaponData
@export_group("Enemy Chase")
@export_group("Enemy Weapon")
@export_group("Enemy Melee")
@onready var weapon_controller = get_node_or_null("WeaponController")
#怪物數值
@export var max_health := 5.0
@export var collision_damage := 3.0#自爆敵人傷害
@export var chase_speed := 60.0#自爆敵人速度
@export var move_speed := 40.0
@export var attack_range :=40 # 進入多少距離內開始播放攻擊動畫
@export var melee_cooldown := 1.5#近戰攻擊冷卻時間

var can_move:bool=true
var is_killed: bool
var cooldown: float


var parent_room: LevelRoom#當前房間
var enemy_state: EnemyStates#當前敵人狀態
var move_destination: Vector2#敵人的移動目標位置

func _ready() -> void:
	health_bar.value = 1.0
	health_component.init_health(max_health)
	if not weapon or not weapon_controller: return
	weapon_controller.equip_weapon(weapon)
	
func _process(delta: float) -> void:
	if not Global.player_ref: return
	rotate_enemy()
	if enemy_state == EnemyStates.ATTACKING:
		manage_weapon(delta)
	
func _physics_process(delta: float) -> void:#每s呼叫60次
	if not Global.player_ref:return
	if not can_move: return
	match enemy_type:
		"Chase":
			run_enemy_chase()
		"Weapon":
			run_enemy_weapon()
		"Melee":
			run_enemy_melee(delta) 
	
func run_enemy_chase() -> void:
	var dir := global_position.direction_to(Global.player_ref.global_position)#獲取玩家全局位置
	for Enemy: enemy in enemy_dector.get_overlapping_bodies():#敵人避讓
		if Enemy != self and Enemy.is_inside_tree():
			var vector = global_position - Enemy.global_position
			dir += 10 * vector.normalized() / vector.length()
			
	velocity=dir*chase_speed
	move_and_slide()
	
	
func run_enemy_weapon() -> void:#敵人邏輯為找目標點->移動->停下功擊 為循環
	match enemy_state:
		EnemyStates.FINDING_DESTINATION:
			var local_pos = parent_room.get_free_spawn_position()#房間內隨機一個點
			move_destination = parent_room.to_global(local_pos)#目標房間設定為父房間(局部位置轉全局)
			enemy_state = EnemyStates.MOVING#更新正在移動狀態
		
		EnemyStates.MOVING:
			var dir = global_position.direction_to(move_destination)#當前位置到移動目的的方向
			velocity = dir * move_speed#方向x移動速度
			move_and_slide()
			if global_position.distance_to(move_destination) < 2.0:#假設當前全局位置到移動目標位置<2 設定為已到達目標位置
				velocity = Vector2.ZERO#設定向量(0,0)
				enemy_state = EnemyStates.ATTACKING#更新正在攻擊狀態
			
		EnemyStates.ATTACKING:
			velocity = Vector2.ZERO
			move_and_slide()
			await get_tree().create_timer(1.0).timeout
			enemy_state = EnemyStates.FINDING_DESTINATION#重新尋找目標位置 
	
	
func rotate_enemy()->void: #根據玩家與自身位置判斷左右翻轉圖片
	if global_position.x > Global.player_ref.global_position.x:
		animated_sprite_2d.flip_h = false
	elif global_position.x < Global.player_ref.global_position.x:
		# 圖片預設朝左，所以這時候才需要翻轉讓它朝右
		animated_sprite_2d.flip_h = true

func enemy_dead() -> void:#播放死亡動畫
	if is_killed:
		return
	
	is_killed=true
	can_move = false
	# 關閉碰撞，避免屍體還能撞傷玩家
	playerdetector.set_deferred("monitoring", false)
	animated_sprite_2d.play("die")
	await animated_sprite_2d.animation_finished#等待死亡動畫結束
	EventBus.on_enemy_die.emit()
	queue_free()

func _on_playerdetector_body_entered(body: Node2D) -> void:#死亡動畫
	# 檢查這隻怪物的類型是不是自爆怪 (Chase)
	if enemy_type == "Chase":
		# 如果是自爆怪，就造成碰撞傷害，並自我毀滅
		body.health_component.take_damage(collision_damage)
		enemy_dead()


func _on_health_component_on_unit_damaged(amount: float) -> void:#怪物扣血撥放著色器
	health_bar.value = health_component.current_health / max_health
	animated_sprite_2d.material=Global.HIT_MATERIAL
	await get_tree().create_timer(0.15).timeout
	animated_sprite_2d.material = null
	

func _on_health_component_on_unit_dead() -> void:
	enemy_dead() # Replace with function body.
	
	
func manage_weapon(delta: float) -> void:
	if not weapon: return
	if not weapon_controller: return
	weapon_controller.target_pos = Global.player_ref.global_position
	weapon_controller.rotate_weapon()
	cooldown -= delta
	if cooldown <= 0:
		weapon_controller.currrent_weapon.use_weapon()
		cooldown = weapon_controller.currrent_weapon.data.cooldown
		
func perform_melee_attack() -> void:
	#播放攻擊動畫
	animated_sprite_2d.play("attack") # 請確認你的揮刀動畫名稱是 "attack"
	
	#等待動畫播完 (這裡模擬把刀揮下去的時間)
	await animated_sprite_2d.animation_finished
	#關鍵防禦：如果等動畫播完的時候，發現自己已經被打死了，就立刻中斷，不要造成傷害！
	if is_killed:
		return
	
	#傷害判定！(刀揮完的瞬間，檢查玩家是否還在攻擊範圍內)
	if Global.player_ref:
		# 重新計算一次距離，避免敵人在揮刀的過程中，玩家已經跑遠了卻還是無辜扣血
		var current_distance = global_position.distance_to(Global.player_ref.global_position)
		
		# 如果玩家還在範圍內 (加一點點容錯距離，例如 attack_range + 10)
		if current_distance <= attack_range + 10.0:
			# 【關鍵句】呼叫玩家身上的 health_component 進行扣血！
			# 這裡直接借用你原本腳本裡定義好的 collision_damage (碰撞傷害) 變數
			Global.player_ref.health_component.take_damage(collision_damage)
			print("揮刀命中！玩家扣血：", collision_damage) 
	
	# 4. 攻擊結束，解除攻擊狀態重製冷卻，讓它可以繼續追逐
	cooldown = melee_cooldown
	enemy_state = EnemyStates.CHASING
		
func run_enemy_melee(delta: float) -> void:
	
	if cooldown > 0:
		cooldown -= delta
	# 如果正在攻擊中，就不執行移動邏輯（把它釘在原地）
	if enemy_state == EnemyStates.ATTACKING:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var distance_to_player = global_position.distance_to(Global.player_ref.global_position)

	# 判斷是否進入攻擊範圍
	if distance_to_player <= attack_range and cooldown <= 0:
		enemy_state = EnemyStates.ATTACKING
		perform_melee_attack() # 呼叫攻擊動作
	else:
		# 還沒到，繼續追逐玩家 (借用你原本寫好的避讓邏輯)
		var dir := global_position.direction_to(Global.player_ref.global_position)
		
		for other_enemy in enemy_dector.get_overlapping_bodies():
			if other_enemy != self and other_enemy is enemy:
				var vector = global_position - other_enemy.global_position
				if vector.length() > 0:
					dir += 10 * vector.normalized() / vector.length()
		
		velocity = dir.normalized() * chase_speed
		move_and_slide()
		
		# 確保狀態是追逐中，並且可以播放走路動畫
		enemy_state = EnemyStates.CHASING
		animated_sprite_2d.play("move") 
	
	
