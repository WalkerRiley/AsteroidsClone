extends Node2D

@onready var score: Label = $CanvasLayer/Score
@onready var high_score: Label = $CanvasLayer/HighScore
@onready var ship: RigidBody2D = $Ship
@onready var screen_size = get_viewport_rect().size

@onready var meteor = preload("res://Scenes/asteroid.tscn")

var lives_left: int = 3
var game_over: bool = false

var level: int = 1


func _ready() -> void:
	SignalBus.connect("score", _on_score)
	SignalBus.connect("lose_life", _on_lose_life)
	SignalBus.connect("hyperspace", _on_hyperspace)
	SignalBus.connect("split_enemy", _on_split_enemy)
	high_score.text = str(SignalBus.get_high_score())
	generate_meteors()


func _on_score(size:int):
	match size:
		0:
			score.text = str(int(score.text) + 10)
			$OnHit.pitch_scale = 0.7
		1:
			score.text = str(int(score.text) + 50)
			$OnHit.pitch_scale = 1.0
		2:
			score.text = str(int(score.text) + 100)
			$OnHit.pitch_scale = 1.5
		3:
			score.text = str(int(score.text) + 500)
			$OnHit.pitch_scale = 2.0
	$OnHit.play()



func _on_lose_life():
	lives_left -= 1
	if lives_left < 0:
		_game_over()
	else:
		match lives_left:
			2:
				$CanvasLayer/L3.hide()
			1:
				$CanvasLayer/L2.hide()
			0:
				$CanvasLayer/L1.hide()


func _game_over():
	game_over = true
	ship.on_game_over(true)
	SignalBus.set_high_score(int(score.text))
	$CanvasLayer/GameOverTimer.start()


func generate_meteors():
	for i in level:
		var m = meteor.instantiate()
		m.position = get_random_exlusion_zone(ship.position, 50)
		add_child(m)
		m.tree_exited.connect(check_if_wave_is_complete)


func next_wave():
	$CanvasLayer/NextWave.show()
	$CanvasLayer/NextWaveTimer.start()
	level += 1


func check_if_wave_is_complete() -> void:
	for child in get_children():
		if child is Asteroid:
			return
	next_wave()


func _on_game_over_timer_timeout() -> void:
	$CanvasLayer/NewGame.show()


func _on_new_game_pressed() -> void:
	get_tree().reload_current_scene()


func _on_hyperspace() -> void:
	if $CanvasLayer/HyperspaceReady.visible == false:
		$CanvasLayer/HyperspaceReady.show()
	else: $CanvasLayer/HyperspaceReady.hide()


func get_random_exlusion_zone(exclusion_pos: Vector2, exclusion_size: float) -> Vector2:
	var half = exclusion_size / 2.0
	var x: float
	var y: float
	
	while true:
		x = randf_range(0, screen_size.x)
		y = randf_range(0, screen_size.y)
		if abs(x - exclusion_pos.x) > half and abs(y - exclusion_pos.y) > half:
			break
	return Vector2(x,y)


func _on_next_wave_timer_timeout() -> void:
	$CanvasLayer/NextWave.hide()
	generate_meteors()


func _on_split_enemy(size:int, curr_position:Vector2) -> void:
	for i in 2:
		var new_meteor = meteor.instantiate()
		new_meteor.position = curr_position
		new_meteor.set_current_size(size)
		add_child(new_meteor)
		new_meteor.tree_exited.connect(check_if_wave_is_complete)
