class_name Player
extends Node3D
## La nave que se pilota: volar hacia donde mira y girar en todos los sentidos, disparar, esquivar, usar el poder y saltar a otra nave.

signal died
signal ship_changed

const CRUISE := 30.0
const RAM_BOOST := 2.1
const TURN := Vector2(1.75, 1.6) # radianes por segundo: media vuelta en menos de dos segundos
const DODGE_PUSH := 46.0
const JUMP_SIDE := Vector2(12, 8) # lo que se aparta la nave, como mucho, al saltar a otra
const HIT_RADIUS := 1.15
const RETICLE := 46.0
const DODGE_TIME := 0.42
const DODGE_WAIT := 0.75
const RAM_TIME := 1.15
const JUMP_TIME := 0.55
const ACID_JUMPS := 6
const ACID_REACH := 19.0
const CAPTURE_FADE := 0.16 # lo que baja la captura por segundo cuando no hay rayo

var game: Game
var field: Field
var kind := Ships.Kind.CARGO
var armor := 4
var energy := 0.0
var visual: Node3D
var reticle := Vector3(0, 0, -RETICLE) # a donde se apunta
var velocity := Vector3.ZERO # la del vuelo, sin esquivas ni empujones
var capture := 0.0 # de 0 a 1: con 1 se lo llevan

var _speed := CRUISE
var _turn := Vector2.ZERO # giro, de -1 a 1 en cada eje
var _aim := Vector2.ZERO
var _slide := Vector3.ZERO # esquivas y empujones, que se frenan solos
var _cool := 0.0
var _side := 1.0
var _safe := 0.0
var _dodge := 0.0
var _dodge_wait := 0.0
var _dodge_dir := 1.0
var _ram := 0.0
var _ram_smoke := 0.0
var _dead := false
var _jump := -1.0 # tiempo del salto, o -1
var _jump_to := Vector3.ZERO # como _ship_from, visto desde la nave al empezar el salto
var _jump_done := 0.0
var _ship_from := Vector3.ZERO
var _look_from := Quaternion.IDENTITY
var _scale_to := 1.0
var _teo: Node3D
var _flames: Array[MeshInstance3D] = []
var _flame_mat: StandardMaterial3D
var _time := 0.0
var _warned := false
var _warned_low := false
var _pulled := false
var _spare: Node3D # la nave que espera mientras se pilota un jefe
var _spare_kind := Ships.Kind.CARGO


func setup(g: Game) -> void:
	game = g
	field = g.field
	_teo = Models.make("Teo", 2.4)
	_teo.visible = false
	add_child(_teo)
	_flame_mat = Fx.glow(Color("39c8ff"), 0.85, 1.6)
	reset()


func reset() -> void:
	if visual:
		visual.queue_free()
	visual = Models.make("NaveTeo", Ships.DATA[Ships.Kind.CARGO].size)
	add_child(visual)
	visual.rotation.y = PI
	if _spare:
		_spare.queue_free()
		_spare = null
	capture = 0
	_dead = false
	_jump = -1.0
	_ram = 0
	_dodge = 0
	_safe = 1.5
	_speed = CRUISE
	_turn = Vector2.ZERO
	_aim = Vector2.ZERO
	_slide = Vector3.ZERO
	transform = Transform3D.IDENTITY
	velocity = Vector3.FORWARD * CRUISE
	_teo.visible = false
	_equip(Ships.Kind.CARGO)


func _equip(k: Ships.Kind) -> void:
	kind = k
	armor = Ships.DATA[k].armor
	energy = 0.0 if k == Ships.Kind.CARGO else 100.0
	_warned = false
	_warned_low = false
	for f in _flames:
		f.queue_free()
	_flames.clear()
	for x: float in [-0.5, 0.5]:
		var f := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 0.4 if Ships.is_boss(k) else 0.2
		cone.height = 1
		cone.radial_segments = 10
		f.mesh = cone
		f.material_override = _flame_mat
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.set_meta("x", x)
		add_child(f)
		_flames.append(f)
	ship_changed.emit()


func data() -> Dictionary:
	return Ships.DATA[kind]


func alive() -> bool:
	return not _dead


func rolling() -> bool:
	return _dodge > 0


func ramming() -> bool:
	return _ram > 0


func jumping() -> bool:
	return _jump >= 0


func untouchable() -> bool:
	return _safe > 0 or _dodge > 0 or _ram > 0 or _jump >= 0


func can_use_power() -> bool:
	return data().power in [Ships.Power.ACID, Ships.Power.RAM] and energy > 0


## A la nave robada le queda poco. Los jefes no avisan: duran segundos y se lanzan solos.
func low_energy() -> bool:
	return kind != Ships.Kind.CARGO and not Ships.is_boss(kind) and energy > 0 and energy <= Ships.LOW_ENERGY


## Punto del que sale el gancho.
func muzzle() -> Vector3:
	return world(Vector3(0, -0.2, -2.2))


## Un punto del espacio visto desde la nave: -z es delante, x derecha, y arriba.
func local(at: Vector3) -> Vector3:
	return (at - position) * basis


## Al reves que local.
func world(at: Vector3) -> Vector3:
	return position + basis * at


func tick(delta: float, pilot: Pilot) -> void:
	if _dead:
		velocity = Vector3.ZERO
		return
	_time += delta
	if not _pulled:
		capture = maxf(capture - CAPTURE_FADE * delta, 0)
	_pulled = false
	_safe = maxf(_safe - delta, 0)
	_cool -= delta
	_dodge_wait -= delta
	if _jump >= 0:
		_tick_jump(delta)
	else:
		_move(delta, pilot)
		_weapons(delta, pilot)
	_dress(delta)


func _move(delta: float, pilot: Pilot) -> void:
	var stick := pilot.stick.limit_length(1)
	if pilot.dodge and _dodge_wait <= 0 and _ram <= 0:
		_dodge = DODGE_TIME
		_dodge_wait = DODGE_WAIT
		_dodge_dir = signf(stick.x) if absf(stick.x) > 0.1 else [-1.0, 1.0].pick_random()
		var to := stick.normalized() if stick.length() > 0.2 else Vector2(_dodge_dir, 0)
		_slide = basis * Vector3(to.x, to.y, 0) * DODGE_PUSH
		Sfx.play("esquiva", -10)
		Gamepad.rumble(0.25, 0.1, 0.12)
	_dodge = maxf(_dodge - delta, 0)
	# Se gira sobre los ejes de la propia nave: no hay arriba ni abajo, asi que se puede dar la vuelta entera.
	_turn = _turn.lerp(stick, 1 - exp(-7 * delta))
	basis = (basis * Basis(Vector3.UP, -_turn.x * TURN.x * delta) * Basis(Vector3.RIGHT, _turn.y * TURN.y * delta)).orthonormalized()
	_aim = _aim.lerp(stick, 1 - exp(-9 * delta))
	_fly(delta)


func _fly(delta: float) -> void:
	_speed = lerpf(_speed, CRUISE * (RAM_BOOST if _ram > 0 else 1.0), 1 - exp(-6 * delta))
	velocity = -basis.z * _speed
	_slide *= exp(-5 * delta)
	position += (velocity + _slide) * delta
	reticle = world(Vector3(_aim.x * 9, _aim.y * 6, -RETICLE))


## Ha chocado con algo que esta en `from`: sale despedida hacia el otro lado, para no quedarse dentro.
func bump(from: Vector3) -> void:
	_slide = (position - from).normalized() * 40


func _weapons(delta: float, pilot: Pilot) -> void:
	if kind != Ships.Kind.CARGO:
		energy = maxf(energy - data().drain * delta, 0)
		if energy <= 0 and Ships.is_boss(kind):
			_leave_boss()
			return
		if low_energy() and not _warned_low:
			_warned_low = true
			Sfx.play("agotada", -10, 1.5)
			Gamepad.rumble(0.3, 0, 0.15)
			game.say("¡Poca energía!", Color("ffd23b"))
		if energy <= 0 and not _warned:
			_warned = true
			Sfx.play("agotada", -6)
			Gamepad.rumble(0.3, 0.5, 0.35)
			game.say("¡Sin energía! Roba otra", Color("ffd23b"))
	if Ships.is_boss(kind):
		_mega()
	elif pilot.fire and _cool <= 0:
		var worn := kind != Ships.Kind.CARGO and energy <= 0 # una nave gastada dispara a medias
		_cool = 0.26 if worn else 0.13
		_side = -_side
		field.shots.player_fire(world(Vector3(_side * 1.5, -0.1, -1.6)), reticle, data().damage)
		Sfx.play("disparo", -17)
		Gamepad.rumble(0.15, 0, 0.05)
	if pilot.power and _ram <= 0:
		if can_use_power():
			energy = maxf(energy - Ships.POWER_COST, 0)
			game.notes.power()
			if data().power == Ships.Power.ACID:
				_acid()
			else:
				_ram = RAM_TIME
				Sfx.play("embestida", -2)
				Gamepad.rumble(0.5, 0.8, RAM_TIME * 0.8)
				Fx.shake(0.25)
		else:
			Sfx.play("gancho_falla", -6)
	if _ram > 0:
		_ram -= delta
		_burn(delta)


# El jefe robado dispara solo y a lo grande: cinco rayos en abanico.
func _mega() -> void:
	if _cool > 0:
		return
	_cool = 0.1
	for i in range(-2, 3):
		field.shots.player_fire(world(Vector3(i * 1.1, 0, -2.5)), reticle + basis * Vector3(i * 7, sin(_time * 7 + i) * 6, 0), data().damage)
	Sfx.play("disparo", -9, 0.6)
	Gamepad.rumble(0.4, 0.4, 0.1)


# Se acaba la energia del jefe: sale como un misil enorme y Teo vuelve a su nave.
func _leave_boss() -> void:
	var body := visual
	var at := body.global_position
	remove_child(body)
	game.launch_missile(body, kind, at, null)
	visual = _spare
	_spare = null
	add_child(visual)
	_equip(_spare_kind)
	_safe = 1.5
	Sfx.play("salto", -4)
	Fx.ring(position, 5, data().color, 0.4, true)
	game.say("¡A volar!", Color("ffd23b"))


# Embestida: la nave se envuelve en fuego y atraviesa lo que haya delante.
func _burn(delta: float) -> void:
	_ram_smoke -= delta
	if _ram_smoke <= 0:
		_ram_smoke = 0.035
		Fx.puff(world(Vector3(randf_range(-1.6, 1.6), randf_range(-1.2, 1.2), randf_range(-1, 2))), Fx.FIRE.pick_random(), randf_range(1.6, 2.6))
	for t in field.things.duplicate():
		var at := local(t.position)
		if not t.gone and at.z > (-60 if t is Boss else -20) and at.z < 3 and Vector2(at.x, at.y).length() < t.radius + 2.8:
			t.hurt(50, "embestida")
			Fx.shake(0.3)
			Gamepad.rumble(0.5, 1, 0.2)
	field.shots.clear_enemy_near(position, 5)
	if _ram <= 0:
		_safe = 0.6


# Acido: golpea al blanco mas cercano a la mira y salta de enemigo en enemigo.
func _acid() -> void:
	Sfx.play("acido", 2)
	Gamepad.rumble(0.5, 0.3, 0.25)
	var from := muzzle()
	var left := field.enemies()
	var next := field.nearest_to_reticle(left)
	if not next:
		Fx.splat(reticle, data().color, 1.5)
		Fx.arc(from, reticle, data().color)
		return
	for i in ACID_JUMPS:
		Fx.arc(from, next.position, data().color)
		Fx.splat(next.position, data().color, 1.3)
		from = next.position
		left.erase(next)
		next.hurt(6, "acido")
		next = null
		var best := ACID_REACH
		for e in left:
			var d := e.position.distance_to(from)
			if not e.gone and d < best:
				best = d
				next = e
		if not next:
			break
	Fx.shake(0.3)


## Algo ha golpeado la nave.
func hit(at: Vector3) -> void:
	if _dead or untouchable():
		return
	armor -= 1
	_safe = 1.1
	Fx.sparks(at, Color("ffd23b"), 14, 0.8)
	Fx.shake(0.5)
	Sfx.play("dano", -2)
	Gamepad.rumble(0.4, 0.7, 0.2)
	game.on_player_hit()
	if armor <= 0:
		_dead = true
		visual.visible = false
		for f in _flames:
			f.visible = false
		Fx.big_explosion(position)
		Sfx.play("explosion_grande", 0)
		Gamepad.rumble(0.6, 1, 0.6)
		died.emit()


## Un rayo tira de la nave. Con la captura llena, se lo llevan.
func pull(amount: float) -> void:
	if _dead or _jump >= 0 or _dodge > 0 or _ram > 0:
		return
	_pulled = true
	capture += amount
	Fx.shake(amount * 0.8)
	Gamepad.rumble(0.35, 0.25, 0.1)
	if capture >= 1:
		_dead = true
		visual.visible = false
		for f in _flames:
			f.visible = false
		Fx.ring(position, 6, Shots.ENEMY_COLOR, 0.6)
		Fx.splat(position, Shots.ENEMY_COLOR, 1.6)
		Sfx.play("agotada", 0, 0.8)
		Gamepad.rumble(0.6, 0.8, 0.5)
		game.notes.captures += 1
		died.emit()


func on_deflect() -> void:
	Gamepad.rumble(0.3, 0, 0.08)


# --- El salto ---------------------------------------------------------------------------------------------

## El gancho ha agarrado `e`: Teo salta a ella y la nave vieja sale como misil.
func steal(e: Enemy) -> void:
	_jump = 0.0
	_jump_done = 0
	_ship_from = local(e.position)
	_jump_to = Vector3(clampf(_ship_from.x, -JUMP_SIDE.x, JUMP_SIDE.x), clampf(_ship_from.y, -JUMP_SIDE.y, JUMP_SIDE.y), 0)
	_dodge = 0
	_ram = 0
	_turn = Vector2.ZERO
	_aim = Vector2.ZERO
	_slide = Vector3.ZERO

	capture = 0
	var next: Ships.Kind = Enemy.DATA[e.kind].ship
	var old := visual
	var old_kind := kind
	var old_pos := old.global_position
	remove_child(old)
	if Ships.is_boss(next): # la nave propia espera: hara falta al dejar al jefe
		old.visible = true
		old.position = Vector3.ZERO
		_spare = old
		_spare_kind = old_kind
	else:
		game.launch_missile(old, old_kind, old_pos, e)

	Fx.shards(e.position, data().color, 0.6)
	Models.overlay(e.visual, null)
	visual = e.visual # la enemiga es algo mayor que la que se pilota, para no tapar la vista
	_scale_to = Ships.DATA[next].size / Enemy.DATA[e.kind].size
	_look_from = Quaternion((basis.inverse() * visual.global_basis).orthonormalized())
	e.remove_child(visual)
	add_child(visual)
	_equip(next)
	Fx.ring(e.position, 5.0, data().color, 0.4)
	_teo.visible = true


func _tick_jump(delta: float) -> void:
	_jump += delta
	var t := clampf(_jump / JUMP_TIME, 0, 1)
	var smooth := t * t * (3 - 2 * t)
	# La nave sigue volando recta y se aparta un poco hacia el lado de la robada, que viene a su encuentro.
	position += basis * _jump_to * (smooth - _jump_done)
	_jump_done = smooth
	_fly(delta)
	var ship := _ship_from.lerp(_jump_to, ease(t, -2.2))
	visual.position = ship - _jump_to * smooth
	visual.basis = Basis(_look_from.slerp(Quaternion(Vector3.UP, PI), smooth)) * Basis(Vector3.BACK, sin(t * PI) * 0.6)
	visual.scale = Vector3.ONE * lerpf(1.0, _scale_to, smooth)
	var hop := minf(t / 0.6, 1.0) # Teo llega antes de que la nave termine de girar
	_teo.position = ship * hop - _jump_to * smooth + Vector3(0, sin(hop * PI) * 5.0 + 0.8, 0)
	_teo.rotation = Vector3(-hop * TAU, PI, 0)
	if hop >= 1:
		_teo.visible = false
	if t >= 1:
		_jump = -1.0
		_safe = 0.9
		visual.position = Vector3.ZERO
		visual.rotation = Vector3(0, PI, 0)
		Fx.ring(position, 4.5, data().color, 0.35, true)
		Fx.shake(0.2)
		game.on_landed()


# --- Aspecto ----------------------------------------------------------------------------------------------

func _dress(delta: float) -> void:
	if _jump < 0:
		var roll := -_turn.x * 0.75
		if _dodge > 0:
			roll -= _dodge_dir * TAU * (1 - _dodge / DODGE_TIME)
		visual.rotation = Vector3(-_turn.y * 0.32, PI - _turn.x * 0.3, -roll)
		visual.visible = _safe <= 0 or _dodge > 0 or _ram > 0 or fmod(_time, 0.14) < 0.09
	var worn := kind != Ships.Kind.CARGO and energy <= 0
	if worn and randf() < delta * 14:
		Fx.puff(world(Vector3(randf_range(-0.6, 0.6), 0.5, 1.5)), Fx.SMOKE.pick_random(), 1.0)
	_flame_mat.albedo_color = Color("ff9a1f") * 1.5 if _ram > 0 or worn else Color("39c8ff") * 1.5
	_flame_mat.albedo_color.a = 0.85
	for f in _flames:
		f.visible = visual.visible and _jump < 0
		var long := (0.5 if worn else 1.7) + randf_range(-0.25, 0.25) + (2.5 if _ram > 0 or _dodge > 0 else 0.0)
		f.position = Vector3(f.get_meta("x"), 0.05, data().size * 0.42 + long / 2)
		f.basis = Basis(Vector3.RIGHT, PI / 2) * Basis.from_scale(Vector3(1, long, 1))
