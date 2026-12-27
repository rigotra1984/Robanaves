class_name Shots
extends Node3D
## Disparos de los dos bandos. Los del enemigo tienen un color reservado y se dibujan por encima de los efectos.

const ENEMY_COLOR := Color("ff2f8f")
const AIM_COLOR := Color("ff9a3c") # la mira y la nave apuntada, cuando un disparo le daria
const ENEMY_SPEED := 40.0 # respecto al jugador: tambien le alcanzan por la espalda
const PLAYER_SPEED := 150.0
const RANGE := 72.0 # mas lejos no se llega: las naves se tienen que ver antes de caer
const ASSIST := 1.4 # cuanto se perdona al apuntar, en unidades alrededor del blanco
const LEAD_ANGLE := 0.1 # a menos de este angulo de la mira, el disparo sale hacia donde estara el blanco

const AIM_KEEP := 0.12 # lo que aguanta la marca al perder el blanco, para que no parpadee
const AIM_SOUND_WAIT := 0.3 # entre dos avisos: al barrer una formacion no debe ametrallar

var field: Field
var aimed: Thing # la nave a la que daria un disparo ahora mismo, o null

var _mine: Array[Dictionary] = []
var _theirs: Array[Dictionary] = []
var _pool := {true: [], false: []}
var _mesh := {}
var _clearing := false
var _aim_left := 0.0
var _aim_quiet := 0.0
var _aim_time := 0.0


func _init() -> void:
	for mine: bool in [true, false]:
		var core := CapsuleMesh.new()
		core.radius = 0.13 if mine else 0.42
		core.height = 3.4 if mine else 1.7
		core.radial_segments = 8
		core.rings = 3
		core.material = Fx.glow(Color("8ff4ff") if mine else Color.WHITE, 1.0, 1.5)
		if not mine:
			var shell := Fx.glow(ENEMY_COLOR, 0.8, 1.3)
			shell.grow = true
			shell.grow_amount = 0.28
			shell.no_depth_test = true
			shell.render_priority = 10
			core.material.next_pass = shell
			var top := core.material as StandardMaterial3D
			top.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			top.no_depth_test = true
			top.render_priority = 11
		_mesh[mine] = core


func _take(mine: bool) -> MeshInstance3D:
	if _pool[mine]:
		var old: MeshInstance3D = _pool[mine].pop_back()
		old.visible = true
		return old
	var m := MeshInstance3D.new()
	m.mesh = _mesh[mine]
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


func _drop(mine: bool, list: Array[Dictionary], i: int) -> void:
	list[i].node.visible = false
	_pool[mine].append(list[i].node)
	list.remove_at(i)


func _place(s: Dictionary) -> void:
	s.node.transform = Transform3D(s.look, s.pos)


func player_fire(from: Vector3, toward: Vector3, damage: float) -> void:
	var dir := _lead(from, (toward - from).normalized())
	var s := {node = _take(true), pos = from, vel = dir * PLAYER_SPEED + field.player.velocity, look = Fx.along(dir), damage = damage, life = RANGE / PLAYER_SPEED}
	_mine.append(s)
	_place(s)


# Todos se mueven: quien pone la mira encima de una nave espera darle, sin calcular la ventaja.
func _lead(from: Vector3, dir: Vector3) -> Vector3:
	var t := _nearest(from, dir)
	if not t:
		return dir
	var to := t.position - from
	return (to + (t.vel - field.player.velocity) * to.length() / PLAYER_SPEED).normalized()


# La nave a tiro mas cercana a la direccion `dir`, o null.
func _nearest(from: Vector3, dir: Vector3) -> Thing:
	var best := LEAD_ANGLE
	var found: Thing = null
	for t in field.things:
		if not t.is_enemy or t.gone:
			continue
		var to := t.position - from
		var a := dir.angle_to(to)
		if a < best and to.length() < RANGE:
			best = a
			found = t
	return found


## Marca la nave que tiene la mira encima. Usa las mismas cuentas que los disparos: si se enciende, el tiro sale hacia ella.
func mark(delta: float) -> void:
	_aim_left -= delta
	_aim_quiet -= delta
	_aim_time += delta
	Thing.pulse_aim(_aim_time)
	var p := field.player
	var found: Thing = null
	if p.alive() and not p.jumping():
		found = _in_sight(p.world(Vector3(0, -0.1, -1.6)), p.reticle)
		if found:
			_aim_left = AIM_KEEP
		elif aimed and not aimed.gone and _aim_left > 0 and _can_harm(aimed):
			found = aimed
	if found == aimed:
		return
	if aimed:
		aimed.aimed = false
	aimed = found
	if aimed:
		aimed.aimed = true
		if _aim_quiet <= 0:
			_aim_quiet = AIM_SOUND_WAIT
			Sfx.play("apuntado", -11)
			Gamepad.rumble(0.2, 0, 0.05)


func _in_sight(from: Vector3, toward: Vector3) -> Thing:
	var dir := (toward - from).normalized()
	var t := _nearest(from, dir)
	# Un jefe es tan grande que se le da sin apuntar a su centro; y una roca por medio para el disparo.
	var first := _first_hit(from, t.position - from if t else dir * RANGE)
	return first if first and first.is_enemy and field.in_front(first, 3, INF) and _can_harm(first) else null


# A un jefe apagado no se le dispara: se le engancha.
func _can_harm(t: Thing) -> bool:
	return not (t is Boss and t.stunned > 0)


## Sale hacia `toward` contando con el vuelo del jugador: si no gira, le da.
func enemy_fire(from: Vector3, toward: Vector3, haste := 1.0) -> void:
	var dir := (toward - from).normalized()
	var s := {node = _take(false), pos = from, vel = dir * ENEMY_SPEED * haste + field.player.velocity, look = Fx.along(dir), life = 4.0}
	_theirs.append(s)
	_place(s)
	Sfx.play("disparo_enemigo", -14)


## Como clear, pero al empezar el siguiente fotograma: vale tambien desde un impacto.
func clear_soon() -> void:
	_clearing = true


func clear() -> void:
	_clearing = false
	if aimed:
		aimed.aimed = false
		aimed = null
	while _mine:
		_drop(true, _mine, 0)
	while _theirs:
		_drop(false, _theirs, 0)


func clear_enemy_near(at: Vector3, r: float) -> void:
	for i in range(_theirs.size() - 1, -1, -1):
		if _theirs[i].pos.distance_to(at) < r:
			Fx.sparks(_theirs[i].pos, ENEMY_COLOR, 3)
			_drop(false, _theirs, i)


## Por donde pasaran, vistos desde la nave, los disparos que lleguen en menos de `seconds`. Lo usa el piloto automatico.
func incoming(seconds: float) -> Array[Vector3]:
	var found: Array[Vector3] = []
	for s in _theirs:
		var v: Vector3 = s.vel - field.player.velocity
		var d: Vector3 = s.pos - field.player.position
		var t := -d.dot(v) / maxf(v.length_squared(), 0.1)
		if t > 0 and t < seconds:
			found.append(field.player.basis.inverse() * (d + v * t))
	return found


func tick(delta: float) -> void:
	if _clearing:
		clear()
	for i in range(_mine.size() - 1, -1, -1):
		var s := _mine[i]
		var step: Vector3 = s.vel * delta
		var hit := _first_hit(s.pos, step)
		s.pos += step
		s.life -= delta
		if hit:
			Fx.sparks(s.pos.lerp(hit.position, 0.7), Color("8ff4ff"), 4)
			if not hit.hurt(s.damage, "disparo"):
				Sfx.play("golpe", -20, 1.6)
		if hit or s.life <= 0:
			_drop(true, _mine, i)
		else:
			_place(s)
	var p := field.player
	for i in range(_theirs.size() - 1, -1, -1):
		var s := _theirs[i]
		s.pos += s.vel * delta
		s.life -= delta
		if p.alive() and s.pos.distance_to(p.position) < Player.HIT_RADIUS + 0.45:
			if p.rolling():
				Fx.sparks(s.pos, Color.WHITE, 8)
				Sfx.play("golpe", -10, 1.5)
				p.on_deflect()
			else:
				p.hit(s.pos)
			_drop(false, _theirs, i)
		elif s.life <= 0:
			_drop(false, _theirs, i)
		else:
			_place(s)


# El disparo va tan rapido que se salta blancos: se mira el tramo entero.
func _first_hit(from: Vector3, step: Vector3) -> Thing:
	var best: Thing = null
	var best_t := 2.0
	for t in field.things:
		if t.gone:
			continue
		var r := t.radius + (ASSIST if t.is_enemy else 0.1)
		var u := clampf((t.position - from).dot(step) / step.length_squared(), 0, 1)
		if u < best_t and (from + step * u).distance_to(t.position) < r:
			best = t
			best_t = u
	return best
