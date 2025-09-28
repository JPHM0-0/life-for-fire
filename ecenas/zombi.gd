extends KinematicBody2D

const SPEED = 30.0
const GRAVITY = 900.0
const FLOOR_NORMAL = Vector2.UP
const DEAD_ZONE_X = 4.0

var velocity = Vector2.ZERO
var direction = 0
var player_node = null

onready var animated_sprite = $AnimatedSprite

func _ready():
	yield(get_tree(), "idle_frame")
	
	# Buscar jugador
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player_node = players[0]
		print("✅ Jugador encontrado")

func _physics_process(delta):
	# Gravedad
	velocity.y += GRAVITY * delta

	# Buscar jugador si no existe
	if player_node == null:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			player_node = players[0]

	# Seguir al jugador
	var dx = 0.0
	if player_node != null and player_node is Node2D:
		dx = player_node.global_position.x - global_position.x
	else:
		direction = 0
		if animated_sprite != null:
			animated_sprite.stop()
		velocity.x = SPEED * direction
		velocity = move_and_slide(velocity, FLOOR_NORMAL)
		return

	# Zona muerta
	if abs(dx) <= DEAD_ZONE_X:
		direction = 0
	else:
		direction = sign(dx)

	# Animaciones
	if animated_sprite != null:
		if direction > 0:
			animated_sprite.flip_h = false
		elif direction < 0:
			animated_sprite.flip_h = true

		if direction != 0:
			if not animated_sprite.is_playing() or animated_sprite.animation != "zombicamina":
				animated_sprite.play("zombicamina")
		else:
			if animated_sprite.frames.has_animation("idle"):
				if not animated_sprite.is_playing() or animated_sprite.animation != "idle":
					animated_sprite.play("idle")
			else:
				animated_sprite.stop()

	# Movimiento
	velocity.x = SPEED * direction
	velocity = move_and_slide(velocity, FLOOR_NORMAL)
	
	# 🔥 DETECCIÓN POR COLISIÓN REAL - SOLO AL TOCAR
	for i in range(get_slide_count()):
		var collision = get_slide_collision(i)
		if collision and collision.collider.is_in_group("player"):
			print("💀 CONTACTO DIRECTO - MATANDO JUGADOR!")
			if collision.collider.has_method("morir"):
				collision.collider.morir()
			else:
				get_tree().reload_current_scene()
			break
