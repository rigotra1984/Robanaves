class_name Hook
extends Node3D
## El gancho. Con el gatillo pulsado se apunta (y el tiempo va mas lento); al soltarlo, sale hacia la nave marcada.

enum State { IDLE, AIM, FLY, BACK }

const LOCK_ANGLE := 0.17 # lo lejos de la mira que puede estar la nave, en radianes desde la camara
const FLY_TIME := 0.16
const BACK_TIME := 0.25
const SLOW := 0.4
const SLOW_MAX := 1.6 # segundos reales de camara lenta por cada apuntado

var game: Game
var target: Enemy # la nave marcada, o null
var state := State.IDLE

var _t := 0.0
var _slow_left := SLOW_MAX
var _tip := Vector3.ZERO
var _miss := Vector3.ZERO
var _rope := MeshInstance3D.new()
var _coils: Array[MeshInstance3D] = []


func setup(g: Game) -> void:
	game = g
	_rope.mesh = Fx.rod()
	_rope.material_override = Fx.glow(Color("39e6ff"), 1, 1.8)
	add_child(_rope)
	for i in 14:
		var c := MeshInstance3D.new()
		var ring := TorusMesh.new()
		ring.inner_radius = 0.4
		ring.outer_radius = 0.52
		ring.rings = 14
		ring.ring_segments = 5
		c.mesh = ring
		c.material_override = _rope.material_override
		add_child(c)
		_coils.append(c)
	_show(false)


func reset() -> void:
	state = State.IDLE
	target = null
	_show(false)


func _show(on: bool) -> void:
	_rope.visible = on
	for c in _coils:
		c.visible = on


func tick(delta: float, real: float, pilot: Pilot) -> void:
	var p := game.player
	if not p.alive() or p.jumping():
		_show(false)
		target = null
		state = State.IDLE
		return
	match state:
		State.IDLE, State.AIM:
			_mark()
			if pilot.hook:
				if state == State.IDLE:
					state = State.AIM
					_slow_left = SLOW_MAX
				_slow_left -= real
				if _slow_left > 0 and target:
					game.slow(SLOW, 0.05)
			elif state == State.AIM:
				_launch()
		State.FLY:
			_t += delta / FLY_TIME
			var goal := target.position if target else _miss
			_tip = p.muzzle().lerp(goal, minf(_t, 1))
			_draw_rope(p.muzzle(), _tip)
			if target and target.gone:
				target = null
				_miss = _tip
			if _t >= 1:
				if target:
					_grab()
				else:
					state = State.BACK
					_t = 0
					_miss = _tip
		State.BACK:
			_t += delta / BACK_TIME
			_draw_rope(p.muzzle(), _miss.lerp(p.muzzle(), minf(_t, 1)))
			if _t >= 1:
				reset()


# La nave robable mas cercana a la mira, vista desde la camara. La ya marcada tiene ventaja, para que no baile.
func _mark() -> void:
	var cam := game.camera.global_position
	var aim := (game.player.reticle - cam).normalized()
	var best := LOCK_ANGLE
	var before := target
	target = null
	for t in game.field.things:
		if t is Enemy and t.stealable and t.ready_to_grab():
			var a := aim.angle_to((t.position - cam).normalized()) * (0.7 if t == before else 1.0)
			if a < best:
				best = a
				target = t
	if target and target != before:
		Sfx.play("mira", -8)


func _launch() -> void:
	state = State.FLY
	_t = 0
	_miss = game.player.reticle * Vector3(1, 1, 0.8)
	_show(true)
	Sfx.play("gancho_lanza", -4)
	game.notes.hook(target != null)


func _grab() -> void:
	var e := target
	reset()
	e.gone = true
	Sfx.play("gancho_agarra", 0)
	Sfx.play("collar_rompe", -4)
	Sfx.play("salto", -5)
	Gamepad.rumble(0.5, 0.2, 0.12)
	game.on_steal(e)


func _draw_rope(a: Vector3, b: Vector3) -> void:
	Fx.stretch(_rope, a, b, 0.22)
	var y := (b - a).normalized()
	if y.length() < 0.5:
		return
	var x := y.cross(Vector3.UP).normalized()
	for i in _coils.size():
		_coils[i].global_transform = Transform3D(Basis(x, y, x.cross(y)), a.lerp(b, (i + 0.5) / _coils.size()))
