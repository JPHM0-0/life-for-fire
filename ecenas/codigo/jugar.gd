extends KinematicBody2D

# Constantes
const GRAVEDAD = 20
const VELOCIDAD_MAXIMA = 200
const VELOCIDAD_MOVIMIENTO = 70
const ALTURA_SALTO = -450

# Variables
var movimiento = Vector2.ZERO
onready var animationPlayer = $AnimationPlayer
onready var sprite = $Sprite

func _physics_process(delta):
	# Entrada de movimiento
	var input_dir = 0
	if Input.is_action_pressed("ui_right"):
		input_dir += 1
	elif Input.is_action_pressed("ui_left"):
		input_dir -= 1

	# Voltear sprite
	if input_dir > 0:
		sprite.flip_h = false
		if animationPlayer and is_on_floor():
			animationPlayer.play("caminar")
	elif input_dir < 0:
		sprite.flip_h = true
		if animationPlayer and is_on_floor():
			animationPlayer.play("caminar")
	else:
		if animationPlayer and is_on_floor():
			animationPlayer.play("quieto")

	# Movimiento horizontal con aceleración
	if input_dir != 0:
		var accel = VELOCIDAD_MOVIMIENTO * delta
		if input_dir > 0:
			movimiento.x = min(movimiento.x + accel, VELOCIDAD_MAXIMA)
		else:
			movimiento.x = max(movimiento.x - accel, -VELOCIDAD_MAXIMA)
	else:
		# Fricción: más fuerte en el suelo, suave en el aire
		var fric = 0.0
		if is_on_floor():
			fric = 800.0
		else:
			fric = 100.0
		movimiento.x = move_toward(movimiento.x, 0, fric * delta)

	# Salto
	if is_on_floor() and Input.is_action_just_pressed("ui_accept"):
		movimiento.y = ALTURA_SALTO
		if animationPlayer:
			animationPlayer.play("salto")

	# Gravedad
	movimiento.y += GRAVEDAD

	# Mover al personaje
	movimiento = move_and_slide(movimiento, Vector2.UP)
# jugar.gd (agrega esto al final del script)
func morir():
	print("Jugador murió")
	# Aquí puedes agregar animación de muerte, sonido, etc.
	# Por ahora, simplemente recargamos la escena
	get_tree().reload_current_scene()
