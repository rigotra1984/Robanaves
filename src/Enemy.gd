class_name Enemy
extends Thing
## Perseguidores de la flota. Vienen de frente, pasan de largo, dan la vuelta y persiguen al jugador disparando. Si no
## se gira a por ellos, al rato lo adelantan y vuelven a venir de frente: siempre acaban pasando por la mira.
## Las cazadoras, al pasar, se quedan pegadas a su espalda con un rayo de captura hasta que se las esquiva.
## Las naves verde y roja se roban: el Hud las marca siempre con unas esquinas.

enum Kind { FIGHTER, GREEN, RED, TURRET, HUNTER, MINER, MOTHER }

const DATA := {
	Kind.FIGHTER: {model = "Caza", paint = Color("9fb4d8"), size = 6.6, radius = 2.4, hp = 3.0, points = 100, every = 2.3, burst = 1, color = Color("9fd0ff")},
	Kind.GREEN: {model = "NaveVerde", paint = Color("2fd06a"), size = 7.4, radius = 2.7, hp = 8.0, points = 200, every = 2.4, burst = 2, color = Color("6dff5a"), ship = Ships.Kind.GREEN},
	Kind.RED: {model = "NaveRoja", paint = Color("ea3a30"), size = 7.4, radius = 2.7, hp = 10.0, points = 250, every = 3.0, burst = 3, color = Color("ff5a4a"), ship = Ships.Kind.RED},
	Kind.TURRET: {model = "Torreta", size = 5.2, radius = 2.5, hp = 7.0, points = 300, every = 1.7, burst = 2, color = Color("dfe6ff")},
	Kind.HUNTER: {model = "Cazadora", size = 5.4, radius = 2.2, hp = 5.0, points = 300, every = 2.2, burst = 2, color = Color("ff7ae0")},
	Kind.MINER: {model = "Comepiedras", size = 24.0, radius = 9.0, hp = 130.0, points = 0, every = 9.0, burst = 1, color = Color("ffc928"), ship = Ships.Kind.MINER},
	Kind.MOTHER: {model = "Tragona", paint = Color("1fa79c"), size = 44.0, radius = 11.0, hp = 200.0, points = 0, every = 9.0, burst = 1, color = Color("4fe0d0"), ship = Ships.Kind.MOTHER},
}
enum State { COME, CHASE, OVERTAKE, HUNT, LEAVE }

const TURN := 2.3 # radianes por segundo
const CHASE_TIME := 5.0
const SETTLE := 1.9 # lo que tarda una cazadora en colocarse detras
const WARN := 0.4 # el brillo de aviso antes de disparar
const HUNT_WARN := 1.1 # lo que tarda una cazadora en encender el rayo
const HUNT_BEAM := 2.3
const HUNT_TRIES := 3
const HUNT_PULL := 0.42 # captura por segundo: hacen falta dos rayos enteros para atrapar

var kind := Kind.FIGHTER
var state := State.COME
var hunting := false # pegada a la espalda del jugador
var lane := Vector3.ZERO # por que lado del jugador pasa
var stay := 26.0

var _dir := Vector3.BACK # hacia donde vuela
var _up := Vector3.UP
var _speed := 45.0
var _age := 0.0
var _timer := 0.0 # tiempo en lo que esta haciendo ahora
var _next_shot := 0.0
var _left := 0 # disparos que faltan de la rafaga
var _charge: MeshInstance3D
var _side := 1.0
var _spot := Vector3.ZERO # sitio de la cazadora, visto desde la nave
var _hunt := 0.0
var _tries := 0
var _hunted := false # una cazadora esquivada ya no vuelve a pegarse
var _ray: Tractor


func setup(f: Field, k: Kind, at: Vector3, seconds: float) -> void:
	field = f
	kind = k
	stay = seconds
	is_enemy = true
	stealable = k == Kind.GREEN or k == Kind.RED
	var d: Dictionary = DATA[k]
	radius = d.radius
	hp = d.hp
	points = d.points
	_next_shot = randf_range(0.3, 1.2)
	visual = Models.make(d.model, d.size, d.get("paint", Color.TRANSPARENT))
	add_child(visual)
	_charge = MeshInstance3D.new()
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1
	ball.radial_segments = 10
	ball.rings = 5
	_charge.mesh = ball
	_charge.material_override = Fx.glow(Shots.ENEMY_COLOR, 1, 1.6)
	_charge.visible = false
	add_child(_charge)
	_charge.position = Vector3(0, -0.2, radius + 0.2)
	_side = signf(at.x) if absf(at.x) > 1 else [-1.0, 1.0].pick_random()
	lane = Vector3(at.x, at.y, 0)
	if k != Kind.TURRET and lane.length() < 5.5: # pasa cerca, pero sin chocar con quien vuela recto
		lane = Vector3(_side * 5.5, at.y, 0)
	var p := f.player
	position = p.world(Vector3(at.x, at.y, -Field.FAR) if k == Kind.TURRET else Vector3(lane.x * 3, lane.y * 3, at.z - Field.FAR))
	_up = p.basis.y
	_dir = (p.position - position).normalized()
	basis = Fx.facing(_dir, _up)
	if k == Kind.HUNTER:
		_ray = Tractor.new()
		add_child(_ray)
		_ray.top_level = true


## El jugador la tiene delante y cerca: se puede apuntar y robar.
func ready_to_grab() -> bool:
	return stealable and not gone and _age > 0.5 and field.in_front(self, 7, 90)


func tick(delta: float) -> void:
	fade_flash(delta)
	_age += delta
	_timer += delta
	var p := field.player
	if kind == Kind.TURRET: # quieta sobre su roca, siguiendo al jugador con el cañon
		_dir = _toward(_dir, p.position - position, TURN * delta)
		basis = Fx.facing(_dir, _up)
		gone = position.distance_to(p.position) > Field.FORGET
		_shoot(delta)
		return
	if state == State.HUNT:
		_tick_hunt(delta)
		return
	if _age > stay and state != State.LEAVE:
		_do(State.LEAVE)
	var at := p.local(position)
	var want := vel
	match state:
		State.COME:
			# Lejos viene deprisa; cerca frena, para que de tiempo a apuntarle.
			var near := position.distance_to(p.position) < 95
			want = (p.world(lane) - position).normalized() * ((4.0 if stealable else 9.0) if near else 50.0)
			if at.z > 2:
				if at.length() < 25: # se nota pasar
					Sfx.play("esquiva", -12, 0.7)
					Gamepad.rumble(0.2, 0.15, 0.12)
				_do(State.CHASE)
		State.CHASE:
			var to := p.world(lane * 1.2 + Vector3(0, 0, 24)) - position
			want = (p.velocity + to * 1.2).limit_length(62)
			if to.length() > 40:
				_timer = minf(_timer, CHASE_TIME * 0.5)
			if kind == Kind.HUNTER and not _hunted and at.z > 0 and at.length() < 35:
				_start_hunt()
				return
			if at.z < -8: # el jugador se ha girado hacia ella: le planta cara
				_do(State.COME)
			elif _timer > CHASE_TIME:
				_do(State.OVERTAKE)
		State.OVERTAKE:
			# Las robables adelantan despacio: es otra ocasion de engancharlas.
			var to := p.world(lane * 1.3 + Vector3(0, 0, -85)) - position
			want = p.velocity + to.limit_length(14.0 if stealable and at.z < -5 else 26.0)
			if at.z < -65 or _timer > 8:
				_do(State.COME)
		State.LEAVE:
			want = (position - p.position).normalized() * 75 + _up * 20
			if at.length() > Field.FORGET:
				gone = true
	want += _avoid() * 22
	var before := _dir
	_dir = _toward(_dir, want, TURN * delta)
	_speed = lerpf(_speed, want.length(), 1 - exp(-3 * delta))
	vel = _dir * _speed
	position += vel * delta
	_up = _up.lerp(p.basis.y, 1 - exp(-3 * delta))
	basis = Fx.facing(_dir, _up)
	# Se inclina hacia donde gira.
	var bank := clampf((_dir - before).dot(basis.x) / maxf(delta, 0.001) * 0.5, -1, 1)
	visual.rotation.z = lerpf(visual.rotation.z, -bank, 1 - exp(-5 * delta))
	_shoot(delta)


func _do(next: State) -> void:
	state = next
	_timer = 0


## `from` girado hacia `to`, como mucho `angle` radianes.
static func _toward(from: Vector3, to: Vector3, angle: float) -> Vector3:
	if to.length_squared() < 0.01:
		return from
	to = to.normalized()
	var left := from.angle_to(to)
	if left <= angle:
		return to
	var axis := from.cross(to)
	if axis.length_squared() < 0.0001: # justo detras: da igual por que lado
		axis = from.cross(Vector3(from.y, from.z, -from.x))
	return from.rotated(axis.normalized(), angle).normalized()


# Se aparta de las rocas y de las demas naves.
func _avoid() -> Vector3:
	var push := Vector3.ZERO
	for t in field.things:
		if t == self or t.gone:
			continue
		var d := position - t.position
		var reach := radius + t.radius + 9
		if d.length_squared() < reach * reach:
			var far := maxf(d.length(), 0.1)
			push += d / far * (1 - far / reach) * 2
	return push


func _start_hunt() -> void:
	state = State.HUNT
	hunting = true
	solid = false
	_timer = 0
	_spot = field.player.local(position)


# La cazadora vuela pegada a la espalda y enciende el rayo. Una esquiva a tiempo la deja sin presa: se pasa de largo
# y queda delante, a tiro.
func _tick_hunt(delta: float) -> void:
	var p := field.player
	_spot = _spot.lerp(Vector3(_side * 5.2, -2.6, 4), 1 - exp(-(2.2 if _timer < SETTLE else 5.0) * delta))
	position = p.world(_spot)
	vel = p.velocity
	_up = p.basis.y
	_dir = _toward(_dir, -p.basis.z, 5 * delta)
	basis = Fx.facing(_dir, _up)
	visual.rotation = Vector3(0, _side * -0.35, sin(_age * 3) * 0.12)
	if _timer < SETTLE or not p.alive() or p.jumping():
		_ray.visible = false
		return
	_hunt += delta
	var beam := _hunt > HUNT_WARN
	if beam and p.rolling():
		Sfx.play("golpe", -6, 1.4)
		field.game.say("¡Escapaste!", Color("39e6ff"))
		_overshoot()
	elif beam:
		if not _ray.visible:
			Sfx.play("rayo", -3)
		_ray.aim(position + _dir * 1.5, p.position, 2.6)
		p.pull(HUNT_PULL * delta)
		if _hunt > HUNT_WARN + HUNT_BEAM:
			_hunt = 0
			_tries += 1
			_ray.visible = false
			if _tries >= HUNT_TRIES:
				_overshoot()


func _overshoot() -> void:
	hunting = false
	_hunted = true
	solid = true
	_ray.visible = false
	visual.rotation = Vector3.ZERO
	stay = _age + 15
	_speed = 60
	_do(State.OVERTAKE)


## Para el aviso del Hud: 0 si aun no hay rayo, 1 si esta encendido.
func beaming() -> bool:
	return hunting and _ray.visible


## A punto de disparar.
func charging() -> bool:
	return _charge.visible


func _shoot(delta: float) -> void:
	var d: Dictionary = DATA[kind]
	var to := field.player.position - position
	var active := state in [State.COME, State.CHASE] and field.player.alive() and to.length() > 13 and to.length() < 85 and _dir.angle_to(to) < 0.6
	if not active:
		_charge.visible = false
		return
	_next_shot -= delta
	_charge.visible = _next_shot < WARN
	_charge.scale = Vector3.ONE * (0.4 + 1.1 * clampf(1 - _next_shot / WARN, 0, 1))
	if _next_shot > 0:
		return
	if _left <= 0:
		_left = d.burst
	_left -= 1
	_next_shot = 0.22 if _left > 0 else d.every * randf_range(0.8, 1.25) * (1.4 if state == State.CHASE else 1.0)
	# Por la espalda tira peor: avisa de que hay que girarse, sin castigar a quien aun no la ha visto.
	var miss := basis * Vector3(randf_range(-4, 4), randf_range(-4, 4), 0) if state == State.CHASE else Vector3.ZERO
	field.shots.enemy_fire(_charge.global_position, field.player.position + miss)


func _die(source: String) -> void:
	Fx.explosion(global_position, 1.25 if stealable else 0.95, DATA[kind].color)
	Sfx.play("explosion", -3)
	Fx.shake(0.12 if source == "disparo" else 0.2)
