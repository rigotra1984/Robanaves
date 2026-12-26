class_name Field
extends Node3D
## Lo que hay en el espacio: enemigos, rocas y disparos. Los crea, los mueve y los retira.

const FAR := -175.0
const MAX_ENEMIES := 6
const NEAR := 0.66 # acerca a todos los enemigos a la vez, sin tocar las distancias de Level

var game: Game
var player: Player
var shots := Shots.new()
var things: Array[Thing] = []
var speed := 34.0

var _queue := [] # las que faltan por llegar: [clase, sitio, espera]
var _queue_wait := 0.0
var _belt := 0.0 # segundos de campo de asteroides que quedan
var _belt_rate := 4.0
var _belt_crystals := 0.0
var _belt_next := 0.0


func setup(g: Game) -> void:
	game = g
	shots.field = self
	add_child(shots)


func tick(delta: float) -> void:
	for t in things.duplicate():
		if not t.gone:
			t.tick(delta)
	shots.tick(delta)
	_tick_belt(delta)
	_tick_queue(delta)
	_crash()
	for i in range(things.size() - 1, -1, -1):
		if things[i].gone:
			things[i].queue_free()
			things.remove_at(i)


func clear() -> void:
	for t in things:
		t.queue_free()
	things.clear()
	_belt = 0
	_queue.clear()
	shots.clear()


func _crash() -> void:
	if not player.alive() or player.untouchable():
		return
	for t in things:
		# Se perdona un poco: rozar una roca no cuenta.
		if not t.gone and t.solid and absf(t.position.z - player.position.z) < t.radius and t.position.distance_to(player.position) < t.radius * 0.9 + Player.HIT_RADIUS * 0.6:
			t.hurt(4, "choque")
			player.hit(player.position)
			return


func on_destroyed(t: Thing, source: String) -> void:
	game.on_destroyed(t, source)


func enemies() -> Array[Thing]:
	var found: Array[Thing] = []
	for t in things:
		if t.is_enemy and not t.gone and t.solid_or_boss() and t.position.z < -5 and t.position.z > -110 and t.position.length() < 120:
			found.append(t)
	return found


func stealable_count() -> int:
	return things.filter(func(t: Thing) -> bool: return (t.stealable and not t.gone)).size()


func nearest_to_reticle(list: Array[Thing]) -> Thing:
	var cam := game.camera.global_position
	var aim := (player.reticle - cam).normalized()
	var best: Thing = null
	var best_a := 0.9
	for t in list:
		var a := aim.angle_to((t.position - cam).normalized())
		if a < best_a:
			best_a = a
			best = t
	return best


# --- Aparicion --------------------------------------------------------------------------------------------

func _add(t: Thing) -> void:
	add_child(t)
	things.append(t)


func enemy(kind: Enemy.Kind, at: Vector3, stay := 12.0) -> void:
	var e := Enemy.new()
	e.setup(self, kind, at * Vector3(1, 1, NEAR), stay)
	_add(e)


## Oleada: sus naves llegan de una en una, cada `gap` segundos, y nunca hay mas de MAX_ENEMIES a la vez.
## Los cazas vuelan en V, juntos (buen blanco para un misil); las demas se reparten por delante.
func wave(kinds: Array, gap := 1.2) -> void:
	var lead := Vector3([-5.0, 5.0].pick_random(), randf_range(1, 4), -46)
	var fighters := 0
	for k: Enemy.Kind in kinds:
		var at := Vector3(randf_range(-8, 8), randf_range(-3, 4), -31)
		if k == Enemy.Kind.FIGHTER:
			var row := (fighters + 1) / 2
			at = lead + Vector3(row * 5.5 * (1 if fighters % 2 else -1), row * 2.2, -row * 2)
			fighters += 1
		_queue.append([k, at, gap])
	_queue_wait = minf(_queue_wait, 0)


func _tick_queue(delta: float) -> void:
	_queue_wait -= delta
	if _queue.is_empty() or _queue_wait > 0:
		return
	if things.filter(func(t: Thing) -> bool: return t.is_enemy and not t is Boss).size() >= MAX_ENEMIES:
		return
	var next: Array = _queue.pop_front()
	enemy(next[0], next[1], 15.0)
	_queue_wait = next[2]


func boss_ship(kind: Enemy.Kind) -> void:
	var b := Boss.new()
	b.setup(self, kind, Vector3.ZERO, 0)
	_add(b)


## El jefe que haya, o null. Mientras hay uno, el nivel no avanza.
func boss() -> Boss:
	for t in things:
		if t is Boss and not t.gone:
			return t
	return null


func hunters() -> Array[Thing]:
	return things.filter(func(t: Thing) -> bool: return t is Enemy and t.hunting and not t.gone)


func rock(at: Vector3, size: float, crystal := false) -> Rock:
	var r := Rock.new()
	r.setup(self, at, size, crystal)
	_add(r)
	return r


## Roca que lanza un jefe: llega en algo mas de un segundo y se puede romper a tiros.
func throw_rock(from: Vector3, goal: Vector3) -> void:
	var r := rock(from, randf_range(3.6, 5.0))
	r.push = (goal - from) / 1.35 - Vector3(0, 0, speed)
	r.hp = 3


func turret(x: float, y: float) -> void:
	rock(Vector3(x, y - 4.6, FAR), 7.5).spin = Vector3.ZERO
	enemy(Enemy.Kind.TURRET, Vector3(x, y, 0), 99)


## Campo de asteroides: durante `seconds` van apareciendo rocas sueltas de todos los tamaños, con sitio entre ellas.
## rate: rocas por segundo. crystals: que parte son de cristal, de 0 a 1.
func belt(seconds: float, rate := 4.0, crystals := 0.0) -> void:
	_belt = seconds
	_belt_rate = rate
	_belt_crystals = crystals
	_belt_next = 0


func _tick_belt(delta: float) -> void:
	if _belt <= 0:
		return
	_belt -= delta
	_belt_next -= delta * speed / Game.SPEED
	if _belt_next > 0:
		return
	_belt_next = randf_range(0.5, 1.5) / _belt_rate
	for attempt in 8:
		# La mitad, donde se vuela; el resto alrededor, para que el campo parezca enorme.
		var near := randf() < 0.5
		var x := randf_range(-13, 13) if near else randf_range(-48, 48)
		var y := randf_range(-8, 8) if near else randf_range(-28, 28)
		var size := (randf_range(2.2, 4.5) if randf() < 0.6 else randf_range(5, 8)) if near else randf_range(3, 14)
		var at := Vector3(x, y, FAR - randf_range(0, 25))
		if _has_room(at, size):
			var r := rock(at, size, near and randf() < _belt_crystals)
			r.push = Vector3(randf_range(-1.2, 1.2), randf_range(-0.8, 0.8), randf_range(-3, 5))
			return


# Siempre queda hueco para pasar entre dos rocas.
func _has_room(at: Vector3, size: float) -> bool:
	for t in things:
		if t is Rock and t.position.z < FAR + 70 and t.position.distance_to(at) < (t.size + size) * 0.5 + 6.5:
			return false
	return true
