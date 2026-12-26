class_name Enemy
extends Thing
## Perseguidores de la flota. Llegan por detras, adelantan al jugador, se dan la vuelta y disparan.
## Las cazadoras se quedan pegadas a su espalda con un rayo de captura hasta que se las esquiva.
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
const ENTER := 1.9
const WARN := 0.4 # el brillo de aviso antes de disparar
const HUNT_WARN := 1.1 # lo que tarda una cazadora en encender el rayo
const HUNT_BEAM := 2.3
const HUNT_TRIES := 3
const HUNT_PULL := 0.42 # captura por segundo: hacen falta dos rayos enteros para atrapar

var kind := Kind.FIGHTER
var hunting := false # pegada a la espalda del jugador
var home := Vector3.ZERO # donde se queda
var stay := 12.0

var _from := Vector3.ZERO
var _age := 0.0
var _phase := randf() * TAU
var _next_shot := 0.0
var _left := 0 # disparos que faltan de la rafaga
var _charge: MeshInstance3D
var _side := 1.0
var _hunt := 0.0
var _tries := 0
var _tracers := 2 # disparos desde atras que le quedan
var _ray: Tractor


func setup(f: Field, k: Kind, at: Vector3, seconds: float) -> void:
	field = f
	kind = k
	home = at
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
	if k == Kind.TURRET:
		_from = Vector3(at.x, at.y, -190)
	else: # sale de detras de la camara, por el lado que le toca
		_side = signf(at.x) if absf(at.x) > 1 else [-1.0, 1.0].pick_random()
		_from = Vector3(_side * randf_range(13, 20), at.y + randf_range(-2, 7), 26)
		solid = false
		hunting = k == Kind.HUNTER
		if hunting:
			_ray = Tractor.new()
			add_child(_ray)
			_ray.top_level = true
	position = _from


## Ya esta en su sitio: se puede apuntar y robar.
func ready_to_grab() -> bool:
	return stealable and not gone and _age > ENTER * 0.75 and position.z < -7 and position.z > -80


func tick(delta: float) -> void:
	fade_flash(delta)
	_age += delta
	if kind == Kind.TURRET: # va sobre una roca y pasa de largo con ella
		position.z += field.speed * delta
		if position.z > 12:
			gone = true
	elif hunting:
		_tick_hunt(delta)
		return
	elif _age < ENTER:
		var t := _age / ENTER
		var out := _from.lerp(home, smoothstep(0.0, 1.0, t))
		position = out + Vector3(_side * sin(t * PI) * 5, 0, 0) # se abre para no atravesar al jugador
		visual.rotation = Vector3(0, PI * (1 - smoothstep(0.65, 1.0, t)), _side * sin(t * PI) * 0.7)
		if _tracers > 0 and _age > ENTER * (0.34 - 0.12 * _tracers) and position.z > 6 and field.player.alive():
			_tracers -= 1
			# Pasan rozando: avisan de que vienen, pero no dan a quien vuela recto sin verlos.
			var miss := Vector3(_side * randf_range(2.6, 4.5), randf_range(-2.5, 2.5), 0)
			field.shots.enemy_fire(position + Vector3(0, 0, -2), field.player.position + miss, 1.7)
		return
	elif _age < ENTER + stay:
		solid = true
		var t := (_age - ENTER)
		var drift := Vector3(sin(t * 0.9 + _phase) - sin(_phase), (cos(t * 1.3 + _phase) - cos(_phase)) * 0.6, 0) * (1.0 if stealable else 1.8)
		position = position.lerp(home + drift, 1 - exp(-6 * delta))
		visual.rotation.z = lerpf(visual.rotation.z, cos(t * 0.9 + _phase) * -0.25, 1 - exp(-5 * delta))
	else: # se marcha hacia arriba y adelante
		position += Vector3(signf(home.x) * 14, 16, -30) * delta * minf(_age - ENTER - stay, 2.0)
		if position.y > 45:
			gone = true
	_look(delta)
	_shoot(delta)


# La cazadora vuela pegada a la espalda y enciende el rayo. Una esquiva a tiempo la deja sin presa: se pasa de largo
# y queda delante, a tiro.
func _tick_hunt(delta: float) -> void:
	var p := field.player
	var spot := p.position + Vector3(_side * 5.2, -2.6 if p.position.y > -2 else 3.4, 4.0)
	position = position.lerp(spot, 1 - exp(-(2.2 if _age < ENTER else 5.0) * delta))
	visual.rotation = Vector3(0, PI + _side * 0.35, sin(_age * 3) * 0.12)
	if _age < ENTER or not p.alive() or p.jumping():
		_ray.visible = false
		return
	_hunt += delta
	var beaming := _hunt > HUNT_WARN
	if beaming and p.rolling():
		Sfx.play("golpe", -6, 1.4)
		field.game.say("¡Escapaste!", Color("39e6ff"))
		_overshoot()
	elif beaming:
		if not _ray.visible:
			Sfx.play("rayo", -3)
		_ray.aim(position + Vector3(0, 0, -1.5), p.position, 2.6)
		p.pull(HUNT_PULL * delta)
		if _hunt > HUNT_WARN + HUNT_BEAM:
			_hunt = 0
			_tries += 1
			_ray.visible = false
			if _tries >= HUNT_TRIES:
				_overshoot()


func _overshoot() -> void:
	hunting = false
	_ray.visible = false
	_from = position
	_age = 0.0


## Para el aviso del Hud: 0 si aun no hay rayo, 1 si esta encendido.
func beaming() -> bool:
	return hunting and _ray.visible


func _look(delta: float) -> void:
	var to := field.player.position - position
	var yaw := clampf(atan2(to.x, to.z), -0.6, 0.6)
	visual.rotation.y = lerp_angle(visual.rotation.y, yaw, 1 - exp(-4 * delta))


func _shoot(delta: float) -> void:
	var d: Dictionary = DATA[kind]
	var active := _age > ENTER and _age < ENTER + stay and position.z < -11 and position.z > -75 and field.player.alive()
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
	_next_shot = 0.22 if _left > 0 else d.every * randf_range(0.8, 1.25)
	field.shots.enemy_fire(_charge.global_position, field.player.position)


func _die(source: String) -> void:
	Fx.explosion(global_position, 1.25 if stealable else 0.95, DATA[kind].color)
	Sfx.play("explosion", -3)
	Fx.shake(0.12 if source == "disparo" else 0.2)
