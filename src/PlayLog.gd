class_name PlayLog
extends RefCounted
## Anota cada partida en user://pruebas.csv para contestar a la pregunta de la demo:
## ¿se entiende el robo sin ayuda y la gente quiere repetir?

const FILE := "user://pruebas.csv"
const COLUMNS := ["fecha", "partida_seguida", "terminada", "segundos", "primer_apuntado", "primer_robo", "robos", "ganchos_fallados", "bajas_misil", "poderes", "golpes", "derrotas", "capturas", "jefes", "puntos"]

static var streak := 0 # partidas desde que se abrio el juego: mas de 1 es que quisieron repetir

var time := 0.0
var first_hook := -1.0
var first_steal := -1.0
var steals := 0
var misses := 0
var missile_kills := 0
var best_missile := 0
var powers := 0
var hits := 0
var deaths := 0
var captures := 0
var bosses := 0

var _saved := false


func hook(locked: bool) -> void:
	if first_hook < 0:
		first_hook = time
	if not locked:
		misses += 1


func steal() -> void:
	if first_steal < 0:
		first_steal = time
	steals += 1


func power() -> void:
	powers += 1


func save(finished: bool, score: int) -> void:
	if _saved or not Settings.saves or time < 5:
		return
	_saved = true
	var fresh := not FileAccess.file_exists(FILE)
	var f := FileAccess.open(FILE, FileAccess.WRITE if fresh else FileAccess.READ_WRITE)
	if not f:
		return
	f.seek_end()
	if fresh:
		f.store_csv_line(PackedStringArray(COLUMNS))
	f.store_csv_line(PackedStringArray([Time.get_datetime_string_from_system(), str(streak), "si" if finished else "no", "%.1f" % time,
		"%.1f" % first_hook, "%.1f" % first_steal, str(steals), str(misses), str(missile_kills), str(powers), str(hits), str(deaths), str(captures), str(bosses), str(score)]))
