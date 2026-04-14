extends Node

var high_score: int = 0


signal score(score:int)
signal lose_life()
signal hyperspace
signal split_enemy(size:int, curr_position:Vector2)


func set_high_score(x:int):
	if x > high_score:
		high_score = x


func get_high_score():
	return high_score
