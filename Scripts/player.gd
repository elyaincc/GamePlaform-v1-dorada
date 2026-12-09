class_name  FV_PLAYER
extends CharacterBody2D


#FASE2
#Crear la variable que permita instanciar una escena.
@export var attack_effect_scene: PackedScene
var facing_direction = 1
#Crear variable para controlar el ataque del personaje
var is_attacking: bool = false
#variables para las vidas
var lives: int = 3
var is_invulnerable: bool = false
#variable para perder vidas de caida
var spawn_position: Vector2


const SPEED = 130.0
const JUMP_VELOCITY = -300.0

#Crear una referencia el nodo de animacion
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
#LO del Enemigo
@onready var attack_ray: RayCast2D = $AttackRay
#Sonido salto
@onready var jump_sound: AudioStreamPlayer2D = $JumpSound
#Parte de confi de las vidas
@onready var lives_label: Label = get_node_or_null("/root/ScenaGame/CanvasLayer/LabelVidas")


#FASE2
#Crear la funcion para instanciar el effecto  de ataque 
func create_attack_efect():
	#Almacenamos la instancia  de la escena
	var attack_efect = attack_effect_scene.instantiate()
	#Agregamos esta instancia al arbol  de nodos de la  escena  actual
	get_tree().current_scene.add_child(attack_efect)
		#Asignar una posicion global
	attack_efect.global_position = global_position + Vector2(8 * facing_direction, 1)
	#cambiar la orintacion hacia donde mira este efecto visual
	attack_efect.get_node("Sprite2D").flip_h = facing_direction < 0

#funcion para las vidas
func _ready() -> void:
	spawn_position = global_position
	update_lives_label()


func _physics_process(delta: float) -> void:
	
	#Al presionar el boton de ataque, cambiamos el valor  de la variable
	#llamos el metodo  que  crear la instancia del efecto  visual de ataque y
	#reproducimos  la animacion de ataque
	if Input.is_action_just_pressed("ATACAR"):
		is_attacking = true
		create_attack_efect()
		animated_sprite_2d.play("attack")
		check_attack_hit()
	
	
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("SALTAR") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		jump_sound.play()



	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction : float = Input.get_axis("IZQUIERDA", "DERECHA")
	
	#Crear la direccion hacia donde mira el personaje y tambien el effecto de ataque
	if direction < 0:
		animated_sprite_2d.flip_h = true
		facing_direction = -1
	elif direction > 0: 
		animated_sprite_2d.flip_h = false
		facing_direction = 1


	
	#Llamar las animaciones de salto y movimiento
	if not is_attacking:
		if is_on_floor():
			if direction == 0:
				animated_sprite_2d.play("idle")
			else:
				animated_sprite_2d.play("run")
		else:
			animated_sprite_2d.play("jump")  
		


	
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)   
		
	move_and_slide()
	
func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite_2d.animation == "attack":
		is_attacking = false


func check_attack_hit():
	attack_ray.target_position.x = 40 * facing_direction
	attack_ray.force_raycast_update()
	if attack_ray.is_colliding():
		var target = attack_ray.get_collider()
		if target.has_method("take_damage"):
			target.take_damage(1)

func update_lives_label():
	if lives_label:
		lives_label.text = "Vidas: " + str(lives)

func take_damage(amount: int = 1) -> void:
	if is_invulnerable:
		return
	lives -= amount
	update_lives_label()
	if lives <= 0:
		get_tree().call_deferred("reload_current_scene")
		return
	is_invulnerable = true
	velocity.y = -200
	animated_sprite_2d.modulate = Color(1, 0.4, 0.4)
	await get_tree().create_timer(1.0).timeout
	animated_sprite_2d.modulate = Color.WHITE
	is_invulnerable = false
	
func fall_into_void() -> void:
	lives -= 1
	update_lives_label()
	if lives <= 0:
		get_tree().call_deferred("reload_current_scene")
		return
	velocity = Vector2.ZERO
	global_position = spawn_position
