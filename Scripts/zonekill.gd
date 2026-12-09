extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(body: Node2D) -> void:
	if body is FV_PLAYER:
		body.fall_into_void()
	
	#print("HAZ MUERTO")
	#timer.start()


func _on_timer_timeout() -> void:
	get_tree().reload_current_scene()
