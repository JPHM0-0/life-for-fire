extends KinematicBody2D

const SPEED = 30.0
const GRAVITY = 900.0
const FLOOR_NORMAL = Vector2.UP
const DEAD_ZONE_X = 4.0

var velocity = Vector2.ZERO
var direction = 0 # 1 derecha, -1 izquierda, 0 quieto

var player_node = null
onready var animated_sprite = $AnimatedSprite   # Asegúrate que ese nodo exista

func _ready():
	# Espera un frame para que la escena esté lista
	yield(get_tree(), "idle_frame")

	# Busca al jugador por grupo "player"
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_node = players[0]
	else:
		direction = 0
		print("[Zombie] No encontré ningún nodo en el grupo 'player'.")

	# Verifica que AnimatedSprite exista
	if animated_sprite == null:
		print("[Zombie] Falta un nodo hijo llamado 'AnimatedSprite' o cambia la ruta ($AnimatedSprite).")

func _physics_process(delta):
	# Gravedad
	velocity.y += GRAVITY * delta

	# (Re)intenta encontrar al jugador si está null
	if player_node == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player_node = players[0]

	var dx = 0.0
	if player_node != null and player_node is Node2D:
		dx = (player_node as Node2D).global_position.x - global_position.x
	else:
		# Sin player válido → quieto
		direction = 0
		if animated_sprite != null:
			animated_sprite.stop()
		velocity.x = SPEED * direction
		velocity = move_and_slide(velocity, FLOOR_NORMAL)
		return

	# Zona muerta para evitar vibración
	if abs(dx) <= DEAD_ZONE_X:
		direction = 0
	else:
		direction = sign(dx)

	# Flip + animación (si existe el sprite)
	if animated_sprite != null:
		if direction > 0:
			animated_sprite.flip_h = false
		elif direction < 0:
			animated_sprite.flip_h = true

		if direction != 0:
			if not animated_sprite.is_playing() or animated_sprite.animation != "zombicamina":
				animated_sprite.play("zombicamina")
		else:
			if animated_sprite.has_animation("idle"):
				if not animated_sprite.is_playing() or animated_sprite.animation != "idle":
					animated_sprite.play("idle")
			else:
				animated_sprite.stop()

	# Movimiento horizontal y colisiones
	velocity.x = SPEED * direction
	velocity = move_and_slide(velocity, FLOOR_NORMAL)
