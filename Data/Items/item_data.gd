extends Resource
class_name ItemData

enum HandType { NONE, One_Handed, two_Handed }
@export var id: String
@export var item_name: String
@export var icon: Texture2D
@export var hand_type: HandType = HandType.NONE

@export var stackable: bool
@export var max_stack: int = 99
@export_multiline var description: String
