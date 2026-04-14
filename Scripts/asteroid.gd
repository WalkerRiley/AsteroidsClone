extends Area2D
class_name Asteroid

const METEOR_SPRITES = preload("res://Resource/meteor_sprites.tres")
const NEW_METEOR = preload("res://Scenes/asteroid.tscn")


@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var screen_size = get_viewport_rect().size

var speed = 200
var current_size = 0
var direction_x
var direction_y


func _ready() -> void:
	add_to_group("enemies")
	set_size(current_size)
	direction_x = 1.0 if randf() > 0.5 else -1.0
	direction_y = randf_range(-0.5, 0.5)


func _process(delta: float) -> void:
	position += Vector2(direction_x, direction_y) * speed * delta
	global_position.x = wrapf(global_position.x, 0, screen_size.x)
	global_position.y = wrapf(global_position.y, 0, screen_size.y)


func set_size(i) -> void:
	match i:
		0:
			sprite.texture = METEOR_SPRITES.get_large_texture()
			collision.shape.set_deferred("radius", 50)
			current_size = 0
		1:
			sprite.texture = METEOR_SPRITES.get_medium_texture()
			collision.shape.set_deferred("radius", 25)
			current_size = 1
		2:
			sprite.texture = METEOR_SPRITES.get_small_texture()
			collision.shape.set_deferred("radius", 15)
			current_size = 2
		3:
			sprite.texture = METEOR_SPRITES.get_tiny_texture()
			collision.shape.set_deferred("radius", 10)
			current_size = 3
	

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("bullet"):
		SignalBus.score.emit(current_size)
		current_size += 1
		if current_size < 4:
			call_deferred("split")
		else:
			queue_free()


func set_current_size(x:int):
	current_size = x


func split() -> void:
	SignalBus.split_enemy.emit(current_size, position)
	call_deferred("queue_free")
	#for i in 2:
		#var new_meteor = NEW_METEOR.instantiate()
		#new_meteor.position = position
		#new_meteor.set_current_size(current_size)
		#get_parent().add_child(new_meteor)
		#new_meteor.tree_exited.connect(get_parent().check_if_wave_is_complete)
	#queue_free()
