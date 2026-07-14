extends Node2D
class_name WeaponController

var currrent_weapon: Weapon
var target_pos: Vector2

func _process(delta: float) -> void:
	target_pos = get_global_mouse_position()
	rotate_weapon()

func equip_weapon() -> void:
	var weapon: Weapon = Global.get_weapon().instantiate()
	weapon.global_position.y = -8
	currrent_weapon = weapon
	currrent_weapon.data = Global.selected_weapon
	add_child(weapon)

func rotate_weapon() -> void:
	if not currrent_weapon:
		return
	
	currrent_weapon.pivot.look_at(target_pos)
