extends Area2D

func _ready():
	$AnimatedSprite2D.play("flying")
	pass
	
func _process(dalta):
	position.x -= get_parent().speed / 2
	
