class_name Bot
extends RefCounted
## Piloto automatico para scripts/probar.sh: esquiva, dispara, roba en cuanto le conviene y usa los poderes.

var _held := 0.0
var _wait := 0.0


func think(g: Game, real: float, out: Pilot) -> void:
	var p := g.player
	out.stick = Vector2.ZERO
	out.power = false
	out.dodge = false
	out.fire = true
	_wait -= real

	# 1. Apartarse de lo que viene. Todo se mira desde la nave: el centro es por donde va a pasar.
	var away := Vector2.ZERO
	for t in g.field.things:
		if not t.is_enemy or (t is Enemy and t.kind == Enemy.Kind.TURRET):
			var at := p.local(t.position)
			var secs := -at.z / (p.velocity - t.vel).length()
			var d := -Vector2(at.x, at.y)
			if secs > -0.05 and secs < 1.3 and d.length() < t.radius + 3.5:
				away += (d.normalized() if d.length() > 0.1 else Vector2.RIGHT) * (1.5 - secs)
	for s in g.field.shots.incoming(0.45):
		var d := -Vector2(s.x, s.y)
		if d.length() < 2.4:
			away += d.normalized() if d.length() > 0.1 else Vector2.UP
			if d.length() < 1.6 and randf() < 0.1:
				out.dodge = true

	# 2. Girar hacia algo que interese, aunque este detras.
	var boss := g.field.boss()
	var want_ship := p.kind == Ships.Kind.CARGO or p.energy < 30 or p.armor <= 1 or boss != null
	if Ships.is_boss(p.kind):
		want_ship = false
	if p.capture > 0.2 and randf() < 0.06:
		out.dodge = true
	var goal: Thing = null
	var best := INF
	for t in g.field.things:
		if not t.is_enemy or t.gone or not t.solid_or_boss():
			continue
		var at := p.local(t.position)
		var cost := at.length() + 40 * at.angle_to(Vector3.FORWARD) - (80.0 if t.stealable == want_ship else 0.0) - (500.0 if t is Boss and t.stunned > 0 else 0.0)
		if cost < best:
			best = cost
			goal = t
	if away:
		out.stick = away.limit_length(1)
	elif goal:
		var at := p.local(goal.position)
		var aim := p.local(p.reticle)
		var to := Vector2(at.x, at.y).normalized() if at.z > -3 else Vector2(at.x, at.y) / -at.z - Vector2(aim.x, aim.y) / -aim.z
		out.stick = (to * 4).limit_length(1)

	# 3. Gancho y poder.
	if want_ship and g.hook.target and _wait <= 0:
		_held += real
		out.hook = _held < 0.35
		if not out.hook:
			_held = 0
			_wait = 0.6
	else:
		out.hook = false
		_held = 0
	if want_ship and goal and goal.stealable:
		out.fire = false
	if p.can_use_power() and _wait <= 0 and (g.field.enemies().size() >= 3 or boss):
		out.power = true
		_wait = 2.5
