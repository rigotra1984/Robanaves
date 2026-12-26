class_name Gamepad
extends Node
## Controles, nombre de los botones segun el mando que se usa, y vibracion.

const SONY_VENDOR := "1356"
const PLAYSTATION := {hook = "L2", fire = "R2", power = "Cuadrado", dodge = "Cruz", pause = "Options"}
const XBOX := {hook = "LT", fire = "RT", power = "X", dodge = "A", pause = "Start"}
const KEYBOARD := {hook = "Clic derecho", fire = "Clic", power = "E", dodge = "Espacio", pause = "Esc"}

static var active := OS.has_feature("console") # lo ultimo que se toco fue un mando
static var _device := 0


static func register() -> void:
	_action("left", [KEY_A, KEY_LEFT], [], JOY_AXIS_LEFT_X, -1)
	_action("right", [KEY_D, KEY_RIGHT], [], JOY_AXIS_LEFT_X, 1)
	_action("up", [KEY_W, KEY_UP], [], JOY_AXIS_LEFT_Y, -1)
	_action("down", [KEY_S, KEY_DOWN], [], JOY_AXIS_LEFT_Y, 1)
	_action("fire", [KEY_J], [JOY_BUTTON_RIGHT_SHOULDER], JOY_AXIS_TRIGGER_RIGHT, 1, MOUSE_BUTTON_LEFT)
	_action("hook", [KEY_K], [JOY_BUTTON_LEFT_SHOULDER], JOY_AXIS_TRIGGER_LEFT, 1, MOUSE_BUTTON_RIGHT)
	_action("power", [KEY_E, KEY_L], [JOY_BUTTON_X])
	_action("dodge", [KEY_SPACE], [JOY_BUTTON_A])
	_action("pause", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_action("accept", [KEY_ENTER, KEY_SPACE], [JOY_BUTTON_A, JOY_BUTTON_START], -1, 0, MOUSE_BUTTON_LEFT)
	_action("menu_up", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1)
	_action("menu_down", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1)
	for a in ["left", "right", "up", "down"]:
		InputMap.action_set_deadzone(a, 0.15)


static func _action(name: String, keys: Array, buttons: Array, axis := -1, side := 0, mouse := 0) -> void:
	InputMap.add_action(name, 0.4)
	for k in keys:
		var e := InputEventKey.new()
		e.physical_keycode = k
		InputMap.action_add_event(name, e)
	for b in buttons:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		e.device = -1
		InputMap.action_add_event(name, e)
	if axis >= 0:
		var e := InputEventJoypadMotion.new()
		e.axis = axis
		e.axis_value = side
		e.device = -1
		InputMap.action_add_event(name, e)
	if mouse:
		var e := InputEventMouseButton.new()
		e.button_index = mouse
		InputMap.action_add_event(name, e)


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton and e.pressed or e is InputEventJoypadMotion and absf(e.axis_value) > 0.5:
		_device = e.device
		active = true
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	elif e is InputEventKey or e is InputEventMouseButton:
		active = OS.has_feature("console")


static func label(action: String) -> String:
	if not active:
		return KEYBOARD[action]
	if OS.has_feature("ps4") or Input.get_joy_info(_device).get("vendor_id", "") == SONY_VENDOR:
		return PLAYSTATION[action]
	return XBOX[action]


## Vibra. soft y strong, de 0 a 1, son los dos motores.
static func rumble(soft: float, strong: float, seconds: float) -> void:
	if active and Settings.rumble > 0:
		Input.start_joy_vibration(_device, soft * Settings.rumble, strong * Settings.rumble, seconds)
