class_name Settings
## Lo que el jugador puede bajar o apagar porque a algunas personas les molesta. Se guarda en user://.

const FILE := "user://ajustes.cfg"

static var rumble := 1.0 # 0, 0.5 o 1
static var shake := 1.0
static var flash := true
static var volume := 1.0
static var saves := true # la prueba automatica lo apaga


static func load_all() -> void:
	var f := ConfigFile.new()
	if saves and f.load(FILE) == OK:
		rumble = f.get_value("ajustes", "vibracion", rumble)
		shake = f.get_value("ajustes", "temblor", shake)
		flash = f.get_value("ajustes", "destellos", flash)
		volume = f.get_value("ajustes", "volumen", volume)
	apply()


static func save_all() -> void:
	apply()
	if not saves:
		return
	var f := ConfigFile.new()
	f.set_value("ajustes", "vibracion", rumble)
	f.set_value("ajustes", "temblor", shake)
	f.set_value("ajustes", "destellos", flash)
	f.set_value("ajustes", "volumen", volume)
	f.save(FILE)


static func apply() -> void:
	AudioServer.set_bus_mute(0, volume < 0.01)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.01)))
