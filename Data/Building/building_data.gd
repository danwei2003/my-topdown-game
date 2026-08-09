extends Resource
class_name BuildingData

enum BuildType { Decoration, Factory }
@export var id: String
@export var building_name: String
@export var icon: Texture2D
@export var build_type: BuildType

@export var description: String

# 材料需求陣列
@export var recipe: Array[MeterialsRequirement] = []

@export var special_effect: String
