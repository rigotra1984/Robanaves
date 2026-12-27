class_name Hud
extends Control
## Todo lo que se dibuja encima del juego: mira, marca del gancho, vida, energia, avisos, portada, pausa y resultados.

enum Page { TITLE, PLAY, PAUSE, RESULTS }

const CYAN := Color("39e6ff")
const YELLOW := Color("ffd23b")
const ORANGE := Color("ff9a3c")
const INK := Color("1a0f33")

var game: Game
var page := Page.TITLE
var choice := 0
var options: Array = [] # [texto, valor] de la pausa

var _font: Font = load("res://assets/fuentes/LilitaOne.ttf")
var _time := 0.0
var _text := ""
var _text_color := Color.WHITE
var _text_age := 9.0
var _lock := 0.0
var _aim := 0.0 # de 0 a 1: la mira se cierra sobre el blanco
var _shown_score := 0.0


func setup(g: Game) -> void:
	game = g
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	g.message.connect(func(t: String, c: Color) -> void:
		_text = t
		_text_color = c
		_text_age = 0)


func tick(real: float) -> void:
	_time += real
	_text_age += real
	_lock = minf(_lock + real * 6, 1.0) if game.hook.target else 0.0
	_aim = move_toward(_aim, 1.0 if game.field.shots.aimed else 0.0, real * 9)
	_shown_score = lerpf(_shown_score, game.score, 1 - exp(-10 * real))
	queue_redraw()


func _draw() -> void:
	if Fx.whiteout > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.97, 0.85, Fx.whiteout))
	match page:
		Page.TITLE:
			_draw_title()
		Page.PLAY:
			_draw_play()
		Page.PAUSE:
			_draw_play()
			_draw_pause()
		Page.RESULTS:
			_draw_results()


# --- Ayudas -----------------------------------------------------------------------------------------------

func _write(text: String, at: Vector2, px: int, color := Color.WHITE, align := HORIZONTAL_ALIGNMENT_CENTER, outline := 0.22) -> void:
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var x := at.x - (w / 2 if align == HORIZONTAL_ALIGNMENT_CENTER else (w if align == HORIZONTAL_ALIGNMENT_RIGHT else 0.0))
	var pos := Vector2(x, at.y + px * 0.34)
	draw_string_outline(_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(px * outline), Color(INK, color.a))
	draw_string(_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, color)


# Etiqueta con el nombre de un boton.
func _button(text: String, at: Vector2, px: int, color: Color) -> void:
	var w := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x + px * 0.9
	var box := StyleBoxFlat.new()
	box.bg_color = INK
	box.border_color = color
	box.set_border_width_all(maxi(3, px / 10))
	box.set_corner_radius_all(int(px * 0.75))
	draw_style_box(box, Rect2(at - Vector2(w / 2, px * 0.75), Vector2(w, px * 1.5)))
	_write(text, at, px, color, HORIZONTAL_ALIGNMENT_CENTER, 0.0)


func _bar(at: Vector2, area: Vector2, value: float, color: Color) -> void:
	var back := StyleBoxFlat.new()
	back.bg_color = Color(INK, 0.8)
	back.set_corner_radius_all(int(area.y / 2))
	back.set_expand_margin_all(5)
	draw_style_box(back, Rect2(at, area))
	if value > 0.02:
		var front := StyleBoxFlat.new()
		front.bg_color = color
		front.set_corner_radius_all(int(area.y / 2))
		draw_style_box(front, Rect2(at, Vector2(maxf(area.x * value, area.y), area.y)))


# --- Jugando ----------------------------------------------------------------------------------------------

func _draw_play() -> void:
	var p := game.player
	if game.hurt_glow > 0:
		for i in 6:
			draw_rect(Rect2(Vector2.ZERO, size).grow(-i * 14.0), Color(1, 0.15, 0.2, game.hurt_glow * 0.5 * (1 - i / 6.0)), false, 14)
	if p.alive() and not p.jumping():
		_draw_marks()
		_draw_reticle()
		_draw_lock()
		_draw_threats()
		_draw_chase()
	_draw_boss()
	_draw_ship_panel()
	_write("%d" % roundi(_shown_score), Vector2(size.x - 60, 70), 60, Color.WHITE, HORIZONTAL_ALIGNMENT_RIGHT)
	_draw_progress()
	if _text_age < 1.8:
		var grow := 1.0 + 0.6 * maxf(0, 1 - _text_age * 7)
		_write(_text, Vector2(size.x / 2, size.y * 0.2), int(84 * grow), Color(_text_color, clampf((1.8 - _text_age) * 3, 0, 1)))


func _draw_reticle() -> void:
	var at := game.camera.unproject_position(game.player.reticle)
	var near := game.camera.unproject_position(game.player.position.lerp(game.player.reticle, 0.45))
	draw_arc(near, 13, 0, TAU, 20, Color(1, 1, 1, 0.45), 3, true)
	# Con una nave a tiro cambia de color y tambien de forma: se cierra, gira y saca cuatro puntas.
	var color := Color.WHITE.lerp(Shots.AIM_COLOR, _aim)
	var r := lerpf(34, 27, _aim)
	for i in 4:
		var a := i * PI / 2 + PI / 4 * (1 + _aim)
		draw_arc(at, r, a - 0.5, a + 0.5, 10, INK, 10 + 2 * _aim, true)
		draw_arc(at, r, a - 0.5, a + 0.5, 10, color, 5 + 2 * _aim, true)
		if _aim > 0:
			var d := Vector2.from_angle(a)
			draw_line(at + d * r, at + d * (r + 20 * _aim), INK, 11, true)
			draw_line(at + d * r, at + d * (r + 17 * _aim), color, 6, true)
	draw_circle(at, 5 + 2 * _aim, color)


# Esquinas alrededor de lo que se puede robar: es lo que dice "esta si".
func _draw_marks() -> void:
	for t in game.field.things:
		if t == game.hook.target or not t is Enemy or not t.ready_to_grab():
			continue
		var at := game.camera.unproject_position(t.position)
		var r := maxf(at.distance_to(game.camera.unproject_position(t.position + game.camera.global_basis.x * t.radius)) * 1.25, 34)
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var corner := at + c * r
			var pts := PackedVector2Array([corner - Vector2(c.x * r * 0.4, 0), corner, corner - Vector2(0, c.y * r * 0.4)])
			draw_polyline(pts, INK, 9, true)
			draw_polyline(pts, CYAN, 5, true)


# Flecha en el borde hacia cada nave que no se ve: hacia ahi hay que girar. Celeste si se puede robar.
func _draw_threats() -> void:
	var cam := game.camera
	for t in game.field.things:
		if not t.is_enemy or t.gone or t is Enemy and t.hunting:
			continue
		var at := cam.to_local(t.position)
		if at.length() > 170 or at.z < 0 and Rect2(Vector2.ZERO, size).has_point(cam.unproject_position(t.position)):
			continue
		var dir := Vector2(at.x, -at.y)
		dir = dir.normalized() if dir.length() > 0.5 else Vector2.DOWN
		var near := clampf(1.2 - at.length() / 130, 0.45, 1.0)
		var tip := size / 2 + dir * Vector2(size.x * 0.4, size.y * 0.36)
		var long := 44 * near * (2.4 if t is Boss else 1.0) * (1.35 if t.charging() else 1.0)
		var side := dir.orthogonal() * long * 0.62
		var color := CYAN if t.stealable else (YELLOW if t.charging() else ORANGE)
		var pts := PackedVector2Array([tip + dir * long, tip + side, tip + dir * long * 0.3, tip - side])
		draw_colored_polygon(pts, color)
		pts.append(pts[0])
		draw_polyline(pts, INK, 5, true)


# Las cazadoras van detras de la camara o casi: el aviso se dibuja en el borde, con lo que hay que pulsar.
func _draw_chase() -> void:
	var beam := false
	for t in game.field.hunters():
		var blink := fmod(_time, 0.3) < 0.18
		var x: float = size.x * (0.5 + 0.15 * t._side)
		var tip := Vector2(x, size.y - 96)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -34), tip + Vector2(38, 26), tip + Vector2(-38, 26)]), Shots.ENEMY_COLOR if blink else Color("ffd0e6"))
		_write("¡Detrás!", tip + Vector2(0, 62), 38, Color("ffd0e6"))
		beam = beam or t.beaming()
	var p := game.player
	if p.capture > 0.02:
		var at := game.camera.unproject_position(p.position)
		draw_arc(at, 128, -PI / 2, -PI / 2 + TAU, 48, Color(INK, 0.6), 16, true)
		draw_arc(at, 128, -PI / 2, -PI / 2 + TAU * minf(p.capture, 1), 48, Shots.ENEMY_COLOR, 11, true)
	if beam:
		_button(Gamepad.label("dodge"), game.camera.unproject_position(p.position) - Vector2(0, 176), 40 + int(6 * absf(sin(_time * 9))), YELLOW)


func _draw_boss() -> void:
	var b := game.field.boss()
	if not b:
		return
	var w := 900.0
	var at := Vector2(size.x / 2 - w / 2, 112)
	_write(Boss.BOSSES[b.kind].name, Vector2(size.x / 2, 82), 38, Color("ffb0cf"))
	if b.stunned > 0:
		_bar(at, Vector2(w, 20), b.stunned / Boss.STUN, CYAN if fmod(_time, 0.3) < 0.18 else Color.WHITE)
	else:
		_bar(at, Vector2(w, 20), b.hp / b.max_hp, Shots.ENEMY_COLOR)


func _draw_lock() -> void:
	var e := game.hook.target
	if not e or game.hook.state > Hook.State.AIM:
		return
	var at := game.camera.unproject_position(e.position)
	var edge := game.camera.unproject_position(e.position + game.camera.global_basis.x * e.radius * 1.5)
	var aiming := game.hook.state == Hook.State.AIM
	var r := maxf(at.distance_to(edge), 40) * (2.0 - ease(_lock, 0.3)) * (1.0 + 0.05 * sin(_time * 9))
	var color := CYAN if aiming else Color(CYAN, 0.8)
	draw_arc(at, r, 0, TAU, 48, color, 7 if aiming else 4, true)
	draw_arc(at, r * 1.16, _time * 3, _time * 3 + TAU * 0.7, 40, color, 4, true)
	if aiming:
		for i in 4:
			var d := Vector2.from_angle(i * PI / 2 - _time * 2)
			draw_line(at + d * r * 1.25, at + d * r * 1.6, color, 8, true)
	var tag := at - Vector2(0, r * 1.16 + 46)
	tag.y = maxf(tag.y, 60)
	if aiming:
		_write("¡Suelta!", tag, 46, YELLOW)
	else:
		_button(Gamepad.label("hook"), tag, int(34 + 4 * absf(sin(_time * 5))), CYAN)


func _draw_ship_panel() -> void:
	var p := game.player
	var d := p.data()
	var y := size.y - 74
	for i in int(d.armor):
		var c := Vector2(74 + i * 50, y)
		var low := p.armor == 1 and fmod(_time, 0.5) < 0.25
		var pts := PackedVector2Array([c + Vector2(-19, -20), c + Vector2(19, -20), c + Vector2(19, 4), c + Vector2(0, 24), c + Vector2(-19, 4)])
		draw_colored_polygon(pts, (Color("ff5a5a") if low else d.color) if i < p.armor else Color(INK, 0.75))
		pts.append(pts[0])
		draw_polyline(pts, INK, 6, true)
	if d.power == Ships.Power.NONE:
		return
	y -= 66
	var fill: Color = YELLOW if p.low_energy() and fmod(_time, 0.4) < 0.2 else d.color
	_bar(Vector2(55, y - 13), Vector2(330, 26), p.energy / 100.0, fill)
	var steps := int(100 / Ships.POWER_COST)
	for i in range(1, steps + 1):
		var x := 55 + 330 * i * Ships.POWER_COST / 100.0
		draw_line(Vector2(x, y - 13), Vector2(x, y + 13), INK, 4)
	if d.power == Ships.Power.MEGA:
		_write("¡JEFE ROBADO!", Vector2(410, y), 36, d.color, HORIZONTAL_ALIGNMENT_LEFT)
	elif p.energy > 0:
		var fresh := game.notes.powers == 0 # hasta que lo usa una vez, llama la atencion
		_button(Gamepad.label("power"), Vector2(470, y), 30 + int(6 * absf(sin(_time * 6)) if fresh else 0.0), d.color)
		_write("Ácido" if d.power == Ships.Power.ACID else "Embestida", Vector2(560, y), 34, d.color, HORIZONTAL_ALIGNMENT_LEFT)
	else:
		_write("Sin energía: roba otra", Vector2(410, y), 32, YELLOW if fmod(_time, 0.6) < 0.4 else Color.WHITE, HORIZONTAL_ALIGNMENT_LEFT)


func _draw_progress() -> void:
	if game.level.wave > 0 and not game.field.boss():
		_write("Oleada %d de %d" % [game.level.wave, game.level.waves], Vector2(size.x / 2, 76), 34, Color("cfc6f5"))
	var w := 460.0
	var at := Vector2(size.x / 2 - w / 2, 34)
	var done := clampf(game.clock / Level.LENGTH, 0, 1)
	_bar(at, Vector2(w, 12), done, CYAN)
	for c: float in Level.CHECKPOINTS:
		if c > 0:
			draw_circle(at + Vector2(w * c / Level.LENGTH, 6), 9, YELLOW if game.clock >= c else Color("6a5a9a"))


# --- Pantallas --------------------------------------------------------------------------------------------

func _shade(alpha: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.02, 0.14, alpha))


func _draw_title() -> void:
	var c := size / 2
	var bob := sin(_time * 1.6) * 8
	_write("ROBANAVES", Vector2(c.x, size.y * 0.24 + bob), 190, YELLOW, HORIZONTAL_ALIGNMENT_CENTER, 0.16)
	_write("Demo del concepto", Vector2(c.x, size.y * 0.24 + 132), 44, CYAN)
	if fmod(_time, 1.1) < 0.8:
		_write("Pulsa %s" % ("Entrar" if not Gamepad.active else Gamepad.label("dodge")), Vector2(c.x, size.y * 0.86), 62)


func _draw_pause() -> void:
	_shade(0.72)
	var c := size / 2
	_write("PAUSA", Vector2(c.x, size.y * 0.2), 110, YELLOW)
	for i in options.size():
		var y := size.y * 0.38 + i * 82
		var on := i == choice
		var text: String = options[i][0] + ("" if options[i][1] == "" else ":  " + options[i][1])
		_write(text, Vector2(c.x, y), 58 if on else 48, Color.WHITE if on else Color("a99fd0"))
		if on:
			_write("»", Vector2(c.x - 420 + sin(_time * 7) * 8, y), 58, CYAN)


func _draw_results() -> void:
	_shade(0.62)
	var c := size / 2
	var n := game.notes
	_write("¡LO LOGRASTE!", Vector2(c.x, size.y * 0.17), 124, YELLOW)
	_write("%d puntos" % game.score, Vector2(c.x, size.y * 0.31), 78)
	var rows := [["Naves robadas", str(n.steals)], ["Enemigos con el misil", str(n.missile_kills)], ["Jefes robados", str(n.bosses)], ["Naves perdidas", str(n.deaths)]]
	for i in rows.size():
		var y := size.y * 0.44 + i * 70
		_write(rows[i][0], Vector2(c.x + 90, y), 46, Color("cfc6f5"), HORIZONTAL_ALIGNMENT_RIGHT)
		_write(rows[i][1], Vector2(c.x + 150, y), 54, CYAN, HORIZONTAL_ALIGNMENT_LEFT)
	if fmod(_time, 1.1) < 0.8:
		_write("%s: otra vez" % ("Entrar" if not Gamepad.active else Gamepad.label("dodge")), Vector2(c.x, size.y * 0.86), 60)
