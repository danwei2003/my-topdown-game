extends Node2D
class_name enemyspawner
var enemies:Array[enemy]=[]
var enemies_killed:int
@export var arena: Arena

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	EventBus.on_enemy_die.connect(_on_enemy_die)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func _on_enemy_die()->void:
	enemies_killed -= 1
	if enemies_killed <= 0:
		EventBus.on_room_cleared.emit()
		enemies.clear()
		enemies_killed = 0
	
func spawn_enemies(data: LevelData, room: LevelRoom) -> void:
	if data.enemy_scenes.is_empty():
		return
	
	await get_tree().create_timer(0.5).timeout
	
	var amount = randi_range(data.min_enemies_per_room, data.max_enemies_per_room)
	enemies_killed = amount
	for i in amount:
		var spawn_local_pos = room.get_free_spawn_position()
		var spawn_global_pos = room.to_global(spawn_local_pos)
		var marker = Global.SPAWN_MARKER_SCENE.instantiate()
		marker.global_position = spawn_global_pos
		get_parent().add_child(marker)
		await marker.get_child(0).animation_finished
		marker.queue_free()
		var random_scene = data.enemy_scenes.pick_random()
		var Enemy: enemy = random_scene.instantiate()
		get_parent().add_child(Enemy)
		Enemy.parent_room=arena.current_room
		Enemy.global_position = spawn_global_pos
		enemies.append(Enemy)
