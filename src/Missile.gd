class_name Missile
extends Node3D
## La nave que se abandona. Vuela en curva hacia el enemigo mas cercano a la mira y explota.

const SPEED := 75.0
const BLAST := 11.0
const DAMAGE := 14.0

var game: Game
var kind := Ships.Kind.CARGO
var target: Thing
var gone := false

var _vel := Vector3.ZERO
var _age := 0.0
var _goal := Vector3.ZERO
var _carry := Vector3.ZERO # velocidad del blanco: el misil vuela respecto a el, asi siempre lo alcanza
var _trail := 0.0


func setup(g: Game, body: Node3D, k: Ships.Kind, at: Vector3, goal: Thing) -> void:
	game = g
	kind = k
	target = goal
	_goal = goal.position if goal else g.player.world(Vector3(0, 2, -90))
	add_child(body)
	body.visible = true
	body.position = Vector3.ZERO
	position = at
	_carry = goal.vel if goal else g.player.velocity
	_vel = g.player.basis * Vector3(randf_range(-10, 10), 13, 5) # primero se aparta, para que se vea
	Sfx.play("misil", -4)


func tick(delta: float) -> void:
	_age += delta
	if target and not target.gone:
		_goal = target.position
		_carry = _carry.lerp(target.vel, 1 - exp(-8 * delta))
	else:
		target = null
		_goal += _carry * delta
	var want := (_goal - position).normalized() * SPEED
	_vel = _vel.lerp(want, 1 - exp(-(2.0 + _age * 16) * delta))
	position += (_vel + _carry) * delta
	var body: Node3D = get_child(0)
	if _vel.length() > 1:
		body.global_basis = Fx.facing(_vel.normalized(), game.player.basis.y) * Basis(Vector3.BACK, _age * 14)
		body.scale = Vector3.ONE * 1.1
	_trail -= delta
	if _trail <= 0:
		_trail = 0.025
		Fx.puff(position - _vel.normalized() * 2, (Fx.FIRE + Fx.SMOKE).pick_random(), 1.7)
	if position.distance_to(_goal) < (target.radius * 0.7 if target is Boss else 3.0) + SPEED * delta or _age > 2.2:
		_explode()


func _explode() -> void:
	gone = true
	Fx.big_explosion(position)
	if Ships.is_boss(kind):
		Fx.big_explosion(position + game.player.basis * Vector3(6, 2, 0))
		Fx.big_explosion(position + game.player.basis * Vector3(-6, -1, 2))
	Sfx.play("explosion_grande", 0)
	Sfx.play("explosion", 0, 0.8)
	Gamepad.rumble(0.6, 1, 0.4)
	game.slow(0.25, 0.09)
	var kills := 0
	for t in game.field.things.duplicate():
		if not t.gone and t.position.distance_to(position) < BLAST * (2.2 if Ships.is_boss(kind) else 1.0) + t.radius:
			# Las naves que se pueden robar aguantan una explosion ajena: si no, el misil te quitaria la siguiente que robar.
			var full: bool = t == target or not t.stealable
			if t.hurt(DAMAGE if full else 3.0, "misil") and t.is_enemy:
				kills += 1
	game.on_missile(kills)
