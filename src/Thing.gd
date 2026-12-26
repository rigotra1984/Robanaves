class_name Thing
extends Node3D
## Todo lo que se puede golpear: enemigos y obstaculos. Vive en Field.things hasta que `gone` es true.

var field: Field
var radius := 1.5
var hp := 1.0
var points := 0
var stealable := false
var is_enemy := false
var gone := false
var vel := Vector3.ZERO # hacia donde va: sirve para apuntar por delante
var solid := true # se puede chocar con ella
var visual: Node3D

static var _white: StandardMaterial3D
var _flash := 0.0


func tick(_delta: float) -> void:
	pass


## Los que aun estan llegando por detras no son blanco; un jefe, siempre.
func solid_or_boss() -> bool:
	return solid or self is Boss


## Devuelve true si este golpe lo destruye. source: "disparo", "misil", "acido", "embestida" o "choque".
func hurt(amount: float, source: String) -> bool:
	if gone:
		return false
	hp -= amount
	if hp <= 0:
		gone = true
		_die(source)
		field.on_destroyed(self, source)
		return true
	_flash_now()
	return false


func _flash_now() -> void:
	_flash = 0.09
	if not _white:
		_white = Fx.glow(Color.WHITE, 0.75)
	Models.overlay(visual, _white)


func fade_flash(delta: float) -> void:
	if _flash > 0:
		_flash -= delta
		if _flash <= 0:
			Models.overlay(visual, null)


func _die(_source: String) -> void:
	pass
