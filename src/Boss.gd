class_name Boss
extends Enemy
## Nave jefe: grande, con barra de vida y ataques que se turnan. Los disparos le hacen poco; el misil y los poderes, mucho.
## Al quedarse sin vida se apaga unos segundos: es el momento de engancharla. Si no se roba a tiempo, se recupera.

const BOSSES := {
	Kind.MINER: {name = "COMEPIEDRAS", home = Vector3(0, 4, -42), attacks = ["rocks", "fan", "rocks", "spiral"]},
	Kind.MOTHER: {name = "LA GRAN TRAGONA", home = Vector3(0, 4, -50), attacks = ["ring", "tractor", "fan", "hunters", "ring", "rocks"]},
}
const ARRIVE := 3.4
const STUN := 12.0
const HARM := {disparo = 0.55, misil = 2.6, acido = 2.4, embestida = 0.6, choque = 0.0}

var max_hp := 100.0
var stunned := 0.0

var _attack := -1
var _step := 0.0 # tiempo dentro del ataque
var _rest := 1.2
var _fired := 0
var _ram_wait := 0.0
var _beam := Tractor.new()
var _beam_at := Vector3.ZERO
var _smoke := 0.0


func setup(f: Field, k: Kind, _at: Vector3, _seconds: float) -> void:
	super(f, k, BOSSES[k].home, INF)
	stealable = false
	solid = false
	max_hp = hp
	_from = Vector3(0, 20, 45) # llega por detras y pasa por encima de la camara
	position = _from
	add_child(_beam)
	_beam.top_level = true
	Sfx.play("jefe_llega", 2, 0.7)
	Sfx.play("alarma", -2)
	Sfx.open_music(12)
	Gamepad.rumble(0.2, 0.8, 1.0)
	Fx.shake(0.7)
	f.game.say("¡Nave jefe!", Color("ff6a9a"))


func ready_to_grab() -> bool:
	return stunned > 0 and not gone


func hurt(amount: float, source: String) -> bool:
	if gone or stunned > 0 or _age < ARRIVE * 0.7:
		return false
	if source == "embestida":
		if _ram_wait > 0:
			return false
		_ram_wait = 1.2
	hp -= amount * HARM[source]
	if source != "disparo":
		_flash_now()
		Fx.explosion(position + Vector3(randf_range(-4, 4), randf_range(-2, 2), radius * 0.7), 1.4, DATA[kind].color)
		Sfx.play("explosion", -2, 0.8)
	if hp <= 0:
		hp = 0
		_stun()
	return false


func _stun() -> void:
	stunned = STUN
	stealable = true
	_beam.visible = false
	_charge.visible = false
	Fx.big_explosion(position + Vector3(0, 0, radius * 0.6))
	Sfx.play("explosion_grande", 2)
	Gamepad.rumble(0.6, 1, 0.5)
	field.game.slow(0.25, 0.35)
	field.shots.clear_soon()
	field.game.say("¡Ahora! ¡Engánchala!", Color("39e6ff"))


func tick(delta: float) -> void:
	fade_flash(delta)
	_age += delta
	_ram_wait -= delta
	if _age < ARRIVE:
		var t := _age / ARRIVE
		position = _from.lerp(home, 1 - pow(1 - t, 2.4)) + Vector3(0, sin(t * PI) * 5, 0)
		visual.rotation.y = PI * (1 - smoothstep(0.6, 1.0, t)) # de espaldas al adelantar; luego se da la vuelta
		if t < 0.5:
			Fx.shake(delta * 2.2)
		return
	if stunned > 0:
		_tick_stun(delta)
		return
	var sway := Vector3(sin(_age * 0.55) * 7, sin(_age * 0.8) * 2.2, 0)
	position = position.lerp(home + sway, 1 - exp(-2 * delta))
	visual.rotation.z = lerpf(visual.rotation.z, cos(_age * 0.55) * -0.15, 1 - exp(-3 * delta))
	_look(delta)
	if field.player.alive():
		_fight(delta)
	else:
		_beam.visible = false


func _tick_stun(delta: float) -> void:
	stunned -= delta
	position += (Vector3(0, 1, -34) - position) * (1 - exp(-1.5 * delta))
	visual.rotation.z = sin(_age * 2) * 0.22
	visual.rotation.x = 0.2
	_smoke -= delta
	if _smoke <= 0:
		_smoke = 0.09
		Fx.puff(position + Vector3(randf_range(-5, 5), randf_range(0, 3), radius * 0.5), (Fx.SMOKE + [Color("ff9a1f")]).pick_random(), 2.2)
	if stunned <= 0:
		stealable = false
		visual.rotation.x = 0
		hp = max_hp * 0.3
		_rest = 1.0
		field.game.say("¡Se ha recuperado!", Color("ff7a5a"))


# --- Ataques ----------------------------------------------------------------------------------------------

func _fight(delta: float) -> void:
	if _rest > 0:
		_rest -= delta
		# Brillo que crece antes de cada ataque: da tiempo a prepararse.
		_charge.visible = _rest < 0.8
		_charge.position = Vector3(0, -0.5, radius)
		_charge.scale = Vector3.ONE * lerpf(4.5, 0.5, clampf(_rest / 0.8, 0, 1))
		if _rest <= 0:
			_charge.visible = false
			_attack = (_attack + 1) % BOSSES[kind].attacks.size()
			_step = 0
			_fired = 0
			_beam_at = field.player.position + Vector3([-9.0, 9.0].pick_random(), 3, 0)
			Sfx.play("jefe_ataca", -6)
		return
	_step += delta
	var gun := position + Vector3(0, -0.5, radius)
	var me := field.player.position
	var length := 1.0
	match BOSSES[kind].attacks[_attack]:
		"rocks": # asteroides lanzados hacia donde esta el jugador
			length = 2.6
			if _due(0.5, 5):
				var goal := me + Vector3(randf_range(-4, 4), randf_range(-3, 3), 0)
				field.throw_rock(position + Vector3([-6.0, 6.0].pick_random(), 0, 4), goal)
				Sfx.play("misil", -10, 0.8)
		"fan": # abanico
			length = 2.0
			if _due(0.6, 3):
				for i in range(-2, 3):
					field.shots.enemy_fire(gun, me + Vector3(i * 4.2, 0, 0))
		"spiral":
			length = 3.0
			if _due(0.11, 26):
				var a := _fired * 0.62
				field.shots.enemy_fire(gun, Vector3(cos(a) * 8, sin(a) * 5, 0))
		"ring": # anillo que se cierra sobre el jugador, con un hueco
			length = 2.4
			if _due(0.9, 2):
				var gap := randi_range(0, 11)
				for i in 12:
					if i != gap and i != (gap + 1) % 12:
						var a := i * TAU / 12
						field.shots.enemy_fire(gun + Vector3(cos(a), sin(a), 0) * 5, me + Vector3(cos(a), sin(a), 0) * 2.4)
		"tractor": # rayo que persigue al jugador
			length = 4.2
			_beam_at = _beam_at.move_toward(me, 9.5 * delta)
			_beam.aim(gun, _beam_at, 4.4)
			if _due(1.1, 4):
				Sfx.play("rayo", -4)
			if Vector2(_beam_at.x - me.x, _beam_at.y - me.y).length() < 2.4:
				field.player.pull(0.62 * delta)
		"hunters":
			length = 1.2
			if _due(0.5, 2):
				field.enemy(Kind.HUNTER, Vector3(-7 if _fired == 1 else 7, 2, -30), 9.0)
	if _step > length:
		_beam.visible = false
		_rest = 1.5 if hp > max_hp * 0.4 else 1.0


# Verdadero cada `every` segundos, hasta `times` veces por ataque.
func _due(every: float, times: int) -> bool:
	if _fired < times and _step >= _fired * every:
		_fired += 1
		return true
	return false
