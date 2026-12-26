extends Node
## Arranque, portada, pausa y resultados.
##
## Opciones, despues de "--":
##   --bot                    juega solo una partida, escribe un resumen y termina (scripts/probar.sh)
##   --semilla=7              azar repetible para el bot
##   --capturas=CARPETA       guarda una imagen cada 5 s (necesita ventana)
##   --pantalla=pausa         enseña "portada", "pausa" o "resultados" un momento y termina
##   --cada=5                 segundos entre capturas
##   --desde=82 --hasta=90    juega solo esos segundos del nivel

var game := Game.new()
var hud := Hud.new()

var _args := {}
var _started := 0
var _shot_wait := 0.0
var _shots := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in OS.get_cmdline_user_args():
		var parts := a.trim_prefix("--").split("=")
		_args[parts[0]] = parts[1] if parts.size() > 1 else ""
	Settings.saves = not _args.has("bot") and not _args.has("pantalla")
	Settings.load_all()
	Gamepad.register()
	Sfx.setup(self)
	game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(game)
	add_child(Gamepad.new())
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.setup(game)
	layer.add_child(hud)
	game.finished.connect(_on_finished)
	_started = Time.get_ticks_msec()
	if _args.has("bot"):
		seed(int(_args.get("semilla", "1")))
		game.bot = Bot.new()
		_play()
		if _args.has("desde"):
			game._restart(float(_args.desde))
	else:
		_warm_up()
		if _args.has("pantalla"):
			_show_page(_args.pantalla)


# Crea una vez cada efecto lejos de la vista: asi la primera explosion no da un tiron al preparar sus materiales.
func _warm_up() -> void:
	var at := Vector3(0, 0, -400)
	Fx.big_explosion(at)
	Fx.shards(at, Color.WHITE, 1)
	Fx.splat(at, Color.GREEN)
	Fx.arc(at, at + Vector3.RIGHT * 5, Color.GREEN)
	Fx.trauma = 0
	Fx.whiteout = 0
	for n in ["NaveVerde", "NaveRoja", "Caza", "Cazadora", "Comepiedras", "Tragona", "Torreta", "Cristal1", "Cristal2", "Cristal3", "Roca1", "Roca2", "Roca3", "Roca4", "Roca5"]:
		var m := Models.make(n, 2)
		game.add_child(m)
		m.position = at
		get_tree().create_timer(0.5).timeout.connect(m.queue_free)


func _play() -> void:
	get_tree().paused = false
	hud.page = Hud.Page.PLAY
	game.start()


func _process(delta: float) -> void:
	var real := minf(delta, 0.05)
	hud.tick(real)
	_capture(real)
	if _args.has("bot"):
		_watch_bot()
		return
	match hud.page:
		Hud.Page.TITLE, Hud.Page.RESULTS:
			if Input.is_action_just_pressed("accept"):
				Sfx.play("aceptar", -6)
				_play()
		Hud.Page.PLAY:
			if Input.is_action_just_pressed("pause"):
				_pause(true)
		Hud.Page.PAUSE:
			_tick_pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and game.running:
		game.notes.save(false, game.score)
	elif what == NOTIFICATION_APPLICATION_FOCUS_OUT and hud.page == Hud.Page.PLAY and not _args.has("bot"):
		_pause(true)


# --- Pausa ------------------------------------------------------------------------------------------------

func _pause(on: bool) -> void:
	get_tree().paused = on
	hud.page = Hud.Page.PAUSE if on else Hud.Page.PLAY
	hud.choice = 0
	Sfx.play("menu", -8)
	_fill_options()


func _fill_options() -> void:
	hud.options = [
		["Seguir", ""],
		["Vibración", ["No", "Suave", "Completa"][int(Settings.rumble * 2)]],
		["Temblor de cámara", ["No", "Suave", "Completo"][int(Settings.shake * 2)]],
		["Destellos", "Sí" if Settings.flash else "No"],
		["Volumen", "%d %%" % roundi(Settings.volume * 100)],
		["Empezar de nuevo", ""],
	]
	if not OS.has_feature("console"):
		hud.options.append(["Salir", ""])


func _tick_pause() -> void:
	if Input.is_action_just_pressed("pause"):
		_pause(false)
		return
	var move := int(Input.is_action_just_pressed("menu_down")) - int(Input.is_action_just_pressed("menu_up"))
	if move:
		hud.choice = wrapi(hud.choice + move, 0, hud.options.size())
		Sfx.play("menu", -10)
	if not Input.is_action_just_pressed("accept"):
		return
	Sfx.play("aceptar", -8)
	match hud.choice:
		0:
			_pause(false)
			return
		1:
			Settings.rumble = fmod(Settings.rumble + 0.5, 1.5)
			Gamepad.rumble(0.5, 0.7, 0.3)
		2:
			Settings.shake = fmod(Settings.shake + 0.5, 1.5)
		3:
			Settings.flash = not Settings.flash
		4:
			Settings.volume = fmod(Settings.volume + 0.25, 1.25)
		5:
			game.notes.save(false, game.score)
			_play()
			return
		6:
			game.notes.save(false, game.score)
			get_tree().quit()
	Settings.save_all()
	_fill_options()


func _on_finished() -> void:
	if _args.has("bot"):
		_report(true)
		return
	await get_tree().create_timer(1.2).timeout
	hud.page = Hud.Page.RESULTS
	game.idle()


# --- Prueba automatica ------------------------------------------------------------------------------------

func _show_page(name: String) -> void:
	if name == "pausa":
		_play()
		_pause(true)
	elif name == "resultados":
		hud.page = Hud.Page.RESULTS
	get_tree().create_timer(2.0).timeout.connect(func() -> void: get_tree().quit())


func _capture(real: float) -> void:
	if not _args.has("capturas"):
		return
	_shot_wait -= real
	if _shot_wait <= 0:
		_shot_wait = float(_args.get("cada", "5"))
		_shots += 1
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [_args.capturas, _shots], 0.9)


func _watch_bot() -> void:
	if _args.has("hasta") and game.clock > float(_args.hasta):
		_report(true)
	elif game.notes.time > 600:
		_report(false)


func _report(done: bool) -> void:
	var n := game.notes
	print("RESULTADO ", JSON.stringify({terminada = done, segundos = snappedf(n.time, 0.1), robos = n.steals, primer_robo = snappedf(n.first_steal, 0.1),
		fallados = n.misses, bajas_misil = n.missile_kills, poderes = n.powers, golpes = n.hits, derrotas = n.deaths, capturas_sufridas = n.captures, jefes = n.bosses, puntos = game.score,
		nodos = get_tree().get_node_count(), huerfanos = Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)}))
	get_tree().quit(0 if done else 1)
