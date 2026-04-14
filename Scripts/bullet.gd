extends Area2D
class_name Bullet

const SPEED = 500

func _ready() -> void:
	$Bullet.play()


func _physics_process(delta):
	position -= transform.y * SPEED * delta


func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("enemy"):
		queue_free()


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	queue_free()
