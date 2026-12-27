class_name Field
extends Node3D
## Lo que hay en el espacio: enemigos, rocas y disparos. Los crea, los mueve y los retira.

const FAR := 155.0 # a esta distancia aparecen las rocas y los enemigos
const FORGET := 185.0 # y a esta se olvida lo que ha quedado atras
const MAX_ENEMIES := 6
const ROCKS := 90 # rocas alrededor del jugador fuera de los campos de asteroides
const ROCKS_PER_RATE := 20.0 # y las que suma cada punto de `rate` en belt()

var game: Game
var player: Player
var shots := Shots.new()
var things: Array[Thing] = []

var _queue := [] # las que faltan por llegar: [clase, sitio, espera]
var _queue_wait := 0.0
var _belt := 0.0 # segundos de campo de asteroides que quedan
var _belt_rate := 4.0
var _belt_crystals := 0.0
var _rocks_due := 0.0
var _filled := false # ya hay rocas por todas partes, no solo las que van apareciendo lejos


func setup(g: Game) -> void:
	game = g
	shots.field = self
	add_child(shots)


func tick(delta: float) -> void:
	for t in things.duplicate():
		if not t.gone:
			t.tick(delta)
	shots.tick(delta)
	_belt -= delta
	_fill_rocks(delta, false)
	_tick_queue(delta)
	_crash()
	shots.mark(delta) # antes de retirar nada: suelta la marca de lo destruido
	_sweep()


## En la portada solo hay rocas, y ninguna en el camino de la nave.
func drift(delta: float) -> void:
	for t in things:
		t.tick(delta)
	_fill_rocks(delta, true)
	_sweep()


func _sweep() -> void:
	for i in range(things.size() - 1, -1, -1):
		if things[i].gone:
			things[i].queue_free()
			things.remove_at(i)


func clear() -> void:
	shots.clear()
	for t in things:
		t.queue_free()
	things.clear()
	_belt = 0
	_filled = false
	_queue.clear()


func _crash() -> void:
	if not player.alive() or player.untouchable():
		return
	for t in things:
		# Se perdona un poco: rozar una roca no cuenta.
		if not t.gone and t.solid and t.position.distance_to(player.position) < t.radius * 0.9 + Player.HIT_RADIUS * 0.6:
			t.hurt(4, "choque")
			player.bump(t.position)
			player.hit(player.position)
			return


func on_destroyed(t: Thing, source: String) -> void:
	game.on_destroyed(t, source)


## Los enemigos que el jugador tiene delante, a tiro.
func enemies() -> Array[Thing]:
	var found: Array[Thing] = []
	for t in things:
		if t.is_enemy and not t.gone and t.solid_or_boss() and in_front(t, 5, 115):
			found.append(t)
	return found


## El enemigo mas cercano en cualquier direccion, o null.
func nearest_enemy(reach: float, but: Thing = null) -> Thing:
	var best: Thing = null
	for t in things:
		if t.is_enemy and not t.gone and t.solid_or_boss() and t != but and t.position.distance_to(player.position) < reach:
			best = t
			reach = t.position.distance_to(player.position)
	return best


func in_front(t: Thing, near: float, far: float) -> bool:
	var z := -player.local(t.position).z
	return z > near and z < far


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


## `at` es por que lado del jugador pasa (x, y) y cuanto mas lejos de lo normal aparece (-z).
func enemy(kind: Enemy.Kind, at: Vector3, stay := 26.0) -> void:
	var e := Enemy.new()
	e.setup(self, kind, at, stay)
	_add(e)


## Oleada: sus naves llegan de frente, de una en una, cada `gap` segundos, y nunca hay mas de MAX_ENEMIES a la vez.
## Los cazas vuelan en V, juntos (buen blanco para un misil); las demas se reparten.
func wave(kinds: Array, gap := 1.2) -> void:
	var lead := Vector3([-5.0, 5.0].pick_random(), randf_range(1, 4), 0)
	var fighters := 0
	for k: Enemy.Kind in kinds:
		var at := Vector3(randf_range(-8, 8), randf_range(-3, 4), 0)
		if k == Enemy.Kind.FIGHTER:
			var row := (fighters + 1) / 2
			at = lead + Vector3(row * 5.5 * (1 if fighters % 2 else -1), row * 2.2, -row * 4)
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
	enemy(next[0], next[1])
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
	r.vel = (goal - from) / 1.35 + player.velocity
	r.thrown = 4.0
	r.hp = 3


## Torreta sobre una roca quieta, delante del jugador.
func turret(x: float, y: float) -> void:
	var at := player.world(Vector3(x, y, -FAR))
	rock(at - player.basis.y * 4.6, 7.5).spin = Vector3.ZERO
	enemy(Enemy.Kind.TURRET, Vector3(x, y, 0), 99)


## Campo de asteroides: durante `seconds` hay mas rocas alrededor, siempre quietas y con sitio entre ellas.
## rate: lo denso que es. crystals: que parte de las nuevas son de cristal, de 0 a 1.
func belt(seconds: float, rate := 4.0, crystals := 0.0) -> void:
	_belt = seconds
	_belt_rate = rate
	_belt_crystals = crystals


# Las rocas no se mueven: es el jugador quien pasa entre ellas. Las que deja atras se olvidan y salen otras
# lejos, hacia donde vuela.
func _fill_rocks(delta: float, clear_path: bool) -> void:
	var goal := ROCKS + (int(_belt_rate * ROCKS_PER_RATE) if _belt > 0 else 0)
	var missing := goal
	for t in things:
		missing -= int(t is Rock)
	if _filled: # poco a poco, lo que se tarda en cruzarlas: de golpe formarian un muro
		_rocks_due = minf(_rocks_due + goal / 5.0 * delta * player.velocity.length() / Player.CRUISE, 3)
		missing = mini(missing, int(_rocks_due))
		_rocks_due -= maxi(missing, 0)
	for i in missing:
		var toward := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
		var far := randf_range(FAR, FAR + 20)
		if _filled:
			toward = (toward - player.basis.z * 1.01).normalized()
		else:
			far = lerpf(40.0, FAR, pow(randf(), 0.5))
		var at := player.position + toward * far
		var dice := randf()
		var size := randf_range(2.5, 5) if dice < 0.55 else (randf_range(5, 9) if dice < 0.87 else randf_range(10, 16))
		if clear_path and player.local(at).slide(Vector3.BACK).length() < size * 0.5 + 9:
			continue
		if _has_room(at, size):
			var r := rock(at, size, _belt > 0 and randf() < _belt_crystals)
			if not _filled:
				r.visual.scale = Vector3.ONE
	_filled = true


# Siempre queda hueco para pasar entre dos rocas.
func _has_room(at: Vector3, size: float) -> bool:
	for t in things:
		if t is Rock and t.position.distance_to(at) < (t.size + size) * 0.5 + 9:
			return false
	return true
