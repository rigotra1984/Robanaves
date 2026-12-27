class_name Game
extends Node3D
## Una partida: junta la nave, el gancho, el campo y el nivel, y lleva la puntuacion, la camara y el tiempo.

signal finished
signal message(text: String, color: Color)

const FOV := 58.0

var field := Field.new()
var player := Player.new()
var hook := Hook.new()
var camera := Camera3D.new()
var world := World.new()
var level := Level.new()
var notes := PlayLog.new()
var pilot := Pilot.new()
var bot: Bot
var clock := 0.0
var score := 0
var running := false
var over := false
var hurt_glow := 0.0 # borde rojo de la pantalla

var _missiles: Array[Missile] = []
var _section := -1
var _section_score := 0
var _slow := 1.0
var _slow_left := 0.0
var _respawn := -1.0
var _shake_time := 0.0
var _anchor := Vector3.ZERO # la nave, con retraso en las esquivas
var _view := Basis.IDENTITY # la orientacion de la nave, con retraso en los giros
var _chain := 0 # robos seguidos sin recibir daño


func _ready() -> void:
	Fx.setup(self)
	add_child(world)
	add_child(field)
	field.setup(self)
	field.player = player
	add_child(player)
	player.setup(self)
	player.died.connect(_on_died)
	add_child(hook)
	hook.setup(self)
	camera.fov = FOV
	camera.far = 1200
	add_child(camera)
	camera.make_current()
	_snap_camera()


func start() -> void:
	PlayLog.streak += 1
	notes = PlayLog.new()
	score = 0
	over = false
	running = true
	_chain = 0
	_restart(0.0)


## Vuelve a la portada: la nave vuela sola y no pasa nada.
func idle() -> void:
	running = false
	over = false
	_clear()
	player.reset()
	_snap_camera()


func _clear() -> void:
	field.clear()
	for m in _missiles:
		m.queue_free()
	_missiles.clear()
	hook.reset()


func _restart(time: float) -> void:
	_clear()
	clock = time
	_section = -1
	_respawn = -1
	level.seek(time)
	player.reset()
	_snap_camera()


## Camara lenta: manda la mas lenta que se pida.
func slow(scale: float, real_seconds: float) -> void:
	if _slow_left <= 0 or scale <= _slow:
		_slow = scale
		_slow_left = real_seconds


func say(text: String, color := Color.WHITE) -> void:
	message.emit(text, color)


func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	var real := delta
	_slow_left -= real
	if _slow_left > 0:
		delta *= _slow
	var boost := 1.0 if player.ramming() else 0.0
	Sfx.tick(real, running, boost)
	if running:
		_tick_run(delta, real)
	else:
		pilot = Pilot.new()
		player.tick(delta, pilot)
		field.drift(delta)
	world.tick(player.position, player.velocity)
	Fx.tick(delta, player.velocity)
	_move_camera(delta, real)
	Fx.trauma = maxf(Fx.trauma - real * 1.7, 0)
	Fx.whiteout = maxf(Fx.whiteout - real * 2.2, 0)
	hurt_glow = maxf(hurt_glow - real * 1.6, 0)


func _tick_run(delta: float, real: float) -> void:
	if bot:
		bot.think(self, real, pilot)
	else:
		pilot.read()
	notes.time += real
	if _respawn >= 0:
		_respawn -= real
		if _respawn < 0:
			score = _section_score
			_restart(Level.CHECKPOINTS[Level.section(clock)])
			return
	elif not over:
		if not field.boss():
			clock += delta
		level.tick(delta, clock, field)
		var s := Level.section(clock)
		if s != _section:
			_section = s
			_section_score = score
			say(Level.NAMES[s], Color("8ff4ff"))
			if s > 0:
				Sfx.play("tramo", -8)
		if clock >= Level.LENGTH:
			over = true
			field.shots.clear()
			Sfx.play("final", -4)
			notes.save(true, score)
			finished.emit()
	player.tick(delta, pilot)
	hook.tick(delta, real, pilot)
	field.tick(delta)
	for i in range(_missiles.size() - 1, -1, -1):
		_missiles[i].tick(delta)
		if _missiles[i].gone:
			_missiles[i].queue_free()
			_missiles.remove_at(i)


func _snap_camera() -> void:
	_anchor = player.position
	_view = player.basis
	_move_camera(0, 0)


# Va detras de la nave y gira con ella, tambien boca abajo. El retraso deja ver hacia donde se esta girando.
func _move_camera(delta: float, real: float) -> void:
	var k := 1 - exp(-7.0 * real)
	_anchor = (_anchor + player.velocity * delta).lerp(player.position, k)
	_view = _view.slerp(player.basis, k).orthonormalized()
	camera.look_at_from_position(_anchor + _view * Vector3(0, 2.3, 12), _anchor + _view * Vector3(0, 0.6, -30), _view.y)
	camera.fov = lerpf(camera.fov, FOV + (14.0 if player.ramming() else 0.0) + (5.0 if player.jumping() else 0.0), k)
	_shake_time += real * 28
	var s := Fx.trauma * Fx.trauma
	camera.basis *= Basis.from_euler(Vector3(sin(_shake_time * 1.1), sin(_shake_time * 1.37 + 2), sin(_shake_time * 0.93 + 4)) * s * 0.035)


# --- Lo que va pasando ------------------------------------------------------------------------------------

func on_steal(e: Enemy) -> void:
	notes.steal()
	_chain += 1
	score += 300 * _chain
	slow(0.3, 0.16)
	player.steal(e)
	Sfx.open_music(7)
	if e is Boss:
		score += 2000
		notes.bosses += 1
		say("¡Jefe robado!", player.data().color)
		return
	say("¡Robada!" if _chain == 1 else "¡Robada x%d!" % _chain, player.data().color)


func on_landed() -> void:
	Gamepad.rumble(0.3, 0.6, 0.25)


func launch_missile(body: Node3D, kind: Ships.Kind, at: Vector3, stolen: Enemy) -> void:
	var list := field.enemies()
	list.erase(stolen)
	# Primero, enemigos que no se roban; si no hay, cualquiera; y si no, la roca o el cristal mas a mano.
	# Con un jefe delante, siempre va contra el.
	var goal: Thing = field.boss()
	if goal and (goal == stolen or goal.stealable):
		goal = null
	if not goal:
		goal = field.nearest_to_reticle(list.filter(func(t: Thing) -> bool: return not t.stealable))
	if not goal:
		goal = field.nearest_to_reticle(list)
	if not goal: # nadie delante: da la vuelta y va a por quien persigue
		goal = field.nearest_enemy(140, stolen)
	if not goal:
		goal = field.nearest_to_reticle(field.things.filter(func(t: Thing) -> bool: return not t.gone and not t.is_enemy and field.in_front(t, 15, 110)))
	var m := Missile.new()
	add_child(m)
	m.setup(self, body, kind, at, goal)
	_missiles.append(m)


func on_missile(kills: int) -> void:
	notes.missile_kills += kills
	notes.best_missile = maxi(notes.best_missile, kills)
	if kills >= 2:
		score += kills * 100
		say("¡Misil x%d!" % kills, Color("ffd23b"))


func on_destroyed(t: Thing, source: String) -> void:
	if source != "choque":
		score += t.points


func on_player_hit() -> void:
	notes.hits += 1
	_chain = 0
	hurt_glow = 1.0
	slow(0.35, 0.1)


func _on_died() -> void:
	notes.deaths += 1
	_respawn = 1.6
	slow(0.3, 0.5)
	say("¡Te capturaron!" if player.capture >= 1 else "¡Otra vez!", Color("ff7a5a"))
