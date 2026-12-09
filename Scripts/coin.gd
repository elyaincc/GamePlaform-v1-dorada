extends Area2D

#Sonido recoger icoin
@onready var icoin_sound: AudioStreamPlayer2D = $IcoinSound

func _on_body_entered(body):
	if body is FV_PLAYER:
		icoin_sound.play()
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		await icoin_sound.finished
		queue_free()
	
