extends Area2D

onready var timer = $Timer

func _on_Killzone_body_entered(body):
	print("Moriste")
	timer.start()   # arranca el temporizador

func _on_Timer_timeout():
	get_tree().reload_current_scene()
