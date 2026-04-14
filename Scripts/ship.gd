extends RigidBody2D


@export var bullet: PackedScene
@export var rotation_speed: float = 180.0
@export var thrust_force: float = 500.0
@export var max_speed: float = 150.0
@onready var engine: Sprite2D = $Engine

@onready var sprite: Sprite2D = $Sprite2D
@onready var screen_size = get_viewport_rect().size
@onready var start_position = position
@onready var start_rotation = rotation
@onready var explosion: AnimatedSprite2D = $Explosion


var is_dead: bool = false
var game_over: bool = false
var is_ready: bool = true
var hyperspace_ready: bool = true


func _physics_process(_delta: float) -> void:
	if is_dead == false and is_ready == true:
		var direction = Input.get_axis("rotate_left", "rotate_right")
		angular_velocity = deg_to_rad(rotation_speed) * direction
		if Input.is_action_pressed("move forward"):
			engine.show()
			$Engine_SFX.play()
			var forward = -transform.y
			apply_central_force(forward * thrust_force)
			linear_velocity = linear_velocity.limit_length(max_speed)
		if Input.is_action_just_released("move forward"):
			engine.hide()
			$Engine_SFX.stop()
		global_position.x = wrapf(global_position.x, 0, screen_size.x)
		global_position.y = wrapf(global_position.y, 0, screen_size.y)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead == false:
		if event.is_action_pressed("fire") and is_ready == true:
			shoot()
		if event.is_action_pressed("hyperspace") and is_ready == true:
			hyperspace()
		if event.is_action_pressed("start"):
			$Area2D/CollisionShape2D.disabled = false
			sprite.show()
			$ShipReady.hide()
			self.show()
			is_ready = true


func shoot():
	var b = bullet.instantiate()
	owner.add_child(b)
	b.transform = $Marker2D.global_transform


func hyperspace():
	if hyperspace_ready:
		engine.hide()
		var random_spot_x = randf_range(0,screen_size.x)
		var random_spot_y = randf_range(0,screen_size.y)
		$Hyperspace_SFX.play()
		set_deferred("global_position", Vector2(random_spot_x, random_spot_y))
		hyperspace_ready = false
		SignalBus.hyperspace.emit()
		$HyperspaceTimer.start()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		explode()
		$Area2D/CollisionShape2D.set_deferred("disabled", true)


func explode():
	SignalBus.lose_life.emit()
	sprite.hide()
	engine.hide()
	$Explosion_SFX.play()
	if $Engine_SFX.playing:
		$Engine_SFX.stop()
	is_dead = true
	is_ready = false
	explosion.show()
	explosion.play()


func _on_timer_timeout() -> void:
	position = start_position
	rotation = start_rotation
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	is_dead = false
	$ShipReady.show()


func _on_explosion_animation_finished() -> void:
	explosion.hide()
	if not game_over:
		$Timer.start()


func on_game_over(x:bool) -> void:
	game_over = x


func _on_hyperspace_timer_timeout() -> void:
	SignalBus.hyperspace.emit()
	hyperspace_ready = true
