class_name Sfx
## Sonidos. play("explosion") elige al azar entre assets/sonidos/explosion_1, _2, _3... (.ogg, .mp3 o .wav).
## Para cambiar un sonido basta con cambiar los archivos.

const MAX_VOICES := 28

static var _root: Node
static var _cache := {}
static var _voices := 0
static var _last := {}
static var _music: AudioStreamPlayer
static var _filter: AudioEffectLowPassFilter
static var _open := 0.0
static var _engine: AudioStreamPlayer


static func setup(root: Node) -> void:
	_root = root
	_voices = 0
	AudioServer.add_bus()
	AudioServer.set_bus_name(1, "Musica")
	_filter = AudioEffectLowPassFilter.new()
	AudioServer.add_bus_effect(1, _filter)
	_music = _loop(load("res://assets/musica/combate.ogg"), -13, "Musica")
	_engine = _loop(_load("motor")[0], -26, "Master")


static func _loop(stream: AudioStream, db: float, bus: String) -> AudioStreamPlayer:
	if stream is AudioStreamOggVorbis:
		stream.loop = true
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = db
	p.bus = bus
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	_root.add_child(p)
	p.play()
	return p


static func _load(name: String) -> Array:
	if not _cache.has(name):
		var found := []
		var more := true
		while more:
			more = false
			for ext: String in ["ogg", "mp3", "wav"]:
				var path := "res://assets/sonidos/%s_%d.%s" % [name, found.size() + 1, ext]
				if ResourceLoader.exists(path):
					found.append(load(path))
					more = true
					break
		if found.is_empty():
			push_error("No hay sonidos llamados %s_1" % name)
		_cache[name] = found
	return _cache[name]


## El mismo sonido no se repite antes de 40 ms: solo haria ruido.
static func play(name: String, db := 0.0, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec()
	if not _root or _voices >= MAX_VOICES or now - _last.get(name, -100) < 40:
		return
	_last[name] = now
	var options := _load(name)
	if options.is_empty():
		return
	var p := AudioStreamPlayer.new()
	p.stream = options.pick_random()
	p.volume_db = db
	p.pitch_scale = pitch * randf_range(0.95, 1.06)
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	_voices += 1
	p.tree_exited.connect(func() -> void: _voices -= 1)
	p.finished.connect(p.queue_free)
	_root.add_child(p)
	p.play()


## La musica suena apagada y se abre al robar: hace de "capa 3" hasta que haya musica por capas de verdad.
static func open_music(seconds: float) -> void:
	_open = maxf(_open, seconds)


static func tick(real: float, playing: bool, boost: float) -> void:
	_open = maxf(_open - real, 0.0)
	var target := 18000.0 if _open > 0 else (2600.0 if playing else 700.0)
	var k := 1.0 - exp(-6.0 * real)
	_filter.cutoff_hz = lerpf(_filter.cutoff_hz, target, k)
	_music.volume_db = lerpf(_music.volume_db, -8.0 if _open > 0 else -13.0, k)
	_engine.pitch_scale = lerpf(_engine.pitch_scale, 1.0 + boost, k)
