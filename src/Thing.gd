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
var aimed := false: # esta en la mira: se tiñe mientras lo este
	set(on):
		if on != aimed:
			aimed = on
			_tint()

static var _white: StandardMaterial3D
static var _aimed_mat: StandardMaterial3D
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
	_tint()


## El color de la mira late: asi se nota tambien en las naves amarillas o naranjas.
static func pulse_aim(time: float) -> void:
	if _aimed_mat:
		_aimed_mat.albedo_color.a = 0.5 + 0.25 * sin(time * 13)


# El destello del golpe manda sobre el color de la mira.
func _tint() -> void:
	if not _white:
		_white = Fx.glow(Color.WHITE, 0.75)
		_aimed_mat = Fx.glow(Shots.AIM_COLOR, 0.5, 1.3)
	Models.overlay(visual, _white if _flash > 0 else (_aimed_mat if aimed else null))


func fade_flash(delta: float) -> void:
	if _flash > 0:
		_flash -= delta
		if _flash <= 0:
			_tint()


func _die(_source: String) -> void:
	pass
