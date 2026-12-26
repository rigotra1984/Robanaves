class_name Level
extends RefCounted
## La zona de la demo: tres minutos en cuatro tramos, con un jefe al final del segundo y otro al final.
## El reloj se para mientras hay un jefe. Cada fila es [segundo, funcion de Field, argumentos...].
## Se vuelve a empezar desde el ultimo tramo al perder la nave.

const LENGTH := 180.0
const CHECKPOINTS := [0.0, 38.0, 90.0, 128.0]
const NAMES := ["¡Te persiguen!", "Escuadrones", "Campo de cristales", "La flota entera"]
const F := Enemy.Kind.FIGHTER
const H := Enemy.Kind.HUNTER
const G := Enemy.Kind.GREEN
const R := Enemy.Kind.RED

var wave := 0 # por cual va
var waves := 0

var _next := 0
var _rows := []
var _alone := 0.0 # segundos sin nada que robar


func _init() -> void:
	_rows = [
		# 1. Aprender: primero dos cazas, luego una verde a la que robar, y la primera cazadora.
		[0.0, "belt", 9.0, 2.5],
		[2.0, "wave", [F, F]],
		[9.0, "wave", [F, F, G], 0.9],
		[19.0, "belt", 8.0, 4.0],
		[21.0, "wave", [H, F, F]],
		[29.0, "wave", [G, F, F, F]],
		# 2. Escuadrones mas largos, la nave roja, y Comepiedras.
		[39.0, "wave", [F, F, F, G, F]],
		[48.0, "belt", 12.0, 5.0],
		[51.0, "wave", [H, R, F, F]],
		[61.0, "wave", [F, F, G, F, F, R]],
		[71.0, "wave", [H, F, F, F]],
		[80.0, "boss_ship", Enemy.Kind.MINER],
		[80.5, "wave", [F, F, F, F], 0.6], # para estrenar el jefe robado
		# 3. Abrirse paso entre cristales con la embestida.
		[91.0, "belt", 32.0, 6.5, 0.3],
		[92.0, "wave", [R, F, F]],
		[101.0, "wave", [H, G, F, F]],
		[107.0, "turret", -7.0, -2.0],
		[111.0, "wave", [F, F, R, F, H]],
		[115.0, "turret", 7.0, 1.0],
		[120.0, "wave", [G, F, F, F]],
		# 4. Las oleadas mas grandes, y La Gran Tragona.
		[129.0, "wave", [G, F, F, R, F, F], 1.0],
		[139.0, "belt", 18.0, 6.0, 0.15],
		[141.0, "wave", [H, F, G, H, F], 1.0],
		[146.0, "turret", 8.0, 0.0],
		[152.0, "wave", [F, F, F, R, F, F, G], 0.9],
		[168.0, "boss_ship", Enemy.Kind.MOTHER],
		[168.5, "wave", [F, F, F, F, F], 0.6],
	]
	waves = _rows.filter(func(r: Array) -> bool: return r[1] == "wave").size()


func seek(time: float) -> void:
	_next = 0
	_alone = 0
	wave = 0
	while _next < _rows.size() and _rows[_next][0] < time:
		wave += int(_rows[_next][1] == "wave")
		_next += 1


func tick(delta: float, time: float, field: Field) -> void:
	while _next < _rows.size() and _rows[_next][0] <= time:
		var row: Array = _rows[_next]
		field.callv(row[1], row.slice(2))
		if row[1] == "wave":
			wave += 1
			Sfx.play("alarma", -14)
		_next += 1
	# Nunca pasa mucho tiempo sin nada que robar: es lo que se viene a probar.
	# Con un jefe tambien: cada robo es un misil para el.
	_alone = 0.0 if field.stealable_count() > 0 else _alone + delta
	if _alone > 3.0 and time > 8 and (time < LENGTH - 14 or field.boss()):
		_alone = 0
		field.enemy([G, R].pick_random(), Vector3([-8.0, 8.0].pick_random(), randf_range(-3, 3), -31), 14.0)


static func section(time: float) -> int:
	var s := 0
	for i in CHECKPOINTS.size():
		if time >= CHECKPOINTS[i]:
			s = i
	return s
