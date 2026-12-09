extends CharacterBody2D

#Vidas de enemigo
@export var health: int = 3

# NUEVO: velocidad al caminar (se ajusta en el Inspector)
@export var speed: float = 30.0
# NUEVO: cuántos píxeles se aleja de su punto inicial hacia cada lado
@export var patrol_distance: float = 90.0

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#Daño del enemigo
@onready var hit_box: Area2D = $HitBox


var is_hurt: bool = false
# NUEVO: hacia dónde camina (1 = derecha, -1 = izquierda)
var direction: int = 1
# NUEVO: posición X donde empieza, como centro de la patrulla
var start_x: float = 0.0


func _ready() -> void:
	# NUEVO: guarda el punto de inicio
	start_x = global_position.x
	animated_sprite_2d.play("idle")


func _physics_process(delta: float) -> void:
	# Gravedad, para que el enemigo se quede en el suelo
	if not is_on_floor():
		velocity += get_gravity() * delta

	# NUEVO: camina en su dirección, salvo si recibió un golpe
	if is_hurt:
		velocity.x = 0
	else:
		velocity.x = direction * speed

	move_and_slide()

	# NUEVO: da la vuelta si choca con una pared o llega al límite
	if is_on_wall():
		direction *= -1
	elif global_position.x > start_x + patrol_distance:
		direction = -1
	elif global_position.x < start_x - patrol_distance:
		direction = 1

	# NUEVO: voltea el sprite hacia donde camina
	animated_sprite_2d.flip_h = direction < 0

	for body in hit_box.get_overlapping_bodies():
		if body is FV_PLAYER:
			body.take_damage(1)


func take_damage(amount: int = 1) -> void:
	health -= amount

	if health <= 0:
		queue_free()
		return

	if is_hurt:
		return

	is_hurt = true
	animated_sprite_2d.play("hit")
	await animated_sprite_2d.animation_finished
	animated_sprite_2d.play("idle")
	is_hurt = false
