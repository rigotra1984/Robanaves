class_name Pilot
extends RefCounted
## Lo que se pide en cada fotograma. Lo rellena el mando (read) o el piloto automatico (Bot).

var stick := Vector2.ZERO # y hacia arriba
var fire := false
var hook := false # mantenido: apunta; al soltarlo, dispara el gancho
var power := false # solo el instante en que se pulsa
var dodge := false


func read() -> void:
	stick = Input.get_vector("left", "right", "down", "up")
	fire = Input.is_action_pressed("fire")
	hook = Input.is_action_pressed("hook")
	power = Input.is_action_just_pressed("power")
	dodge = Input.is_action_just_pressed("dodge")
