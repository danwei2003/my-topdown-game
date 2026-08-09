extends Resource
class_name LevelData
#關卡數據
@export var num_sub_levels := 4
@export var num_rooms := 4
@export var room_size := Vector2i(1360, 960)
@export var room_scene: PackedScene
@export var h_corridor: PackedScene
@export var v_corridor: PackedScene
@export var corridor_size := Vector2i(720, 480)
@export var min_enemies_per_room := 5
@export var max_enemies_per_room := 10
@export var max_props_per_room := 12
@export var props: Array[PackedScene]
@export var enemy_scenes: Array[PackedScene]
@export var store_data: Array[LevelStoreData]

func get_random_store_item() -> ItemData:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	
	var weights: PackedFloat32Array = []
	for data in store_data:
		weights.append(data.item_prob)
	
	var index = rng.rand_weighted(weights)
	return store_data[index].item_data
