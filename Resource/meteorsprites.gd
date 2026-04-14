extends Resource
class_name MeteorSprites


@export var large_meteor: Array[Texture2D] = []
@export var medium_meteor: Array[Texture2D] = []
@export var small_meteor: Array[Texture2D] = []
@export var tiny_meteor: Array[Texture2D] = []


func get_large_texture():
	var i = randi_range(0,3)
	return large_meteor[i]


func get_medium_texture():
	var i = randi_range(0,1)
	return medium_meteor[i]


func get_small_texture():
	var i = randi_range(0,1)
	return small_meteor[i]


func get_tiny_texture():
	var i = randi_range(0,1)
	return tiny_meteor[i]
