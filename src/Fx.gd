class_name Fx
## Explosiones, anillos, trozos, temblor y destellos. Todo son mallas de colores planos, como en un dibujo.

const FIRE := [Color("fff6c8"), Color("ffd23b"), Color("ff9a1f"), Color("ff5b1a")]
const SMOKE := [Color("6a4a72"), Color("4a3560")]

static var trauma := 0.0
static var whiteout := 0.0

static var _root: Node3D
static var _moving: Node3D # lo que cuelga de aqui viaja con el jugador en vez de quedarse atras
static var _ball: SphereMesh
static var _chunk: BoxMesh
static var _spike: PrismMesh
static var _ring: TorusMesh
static var _colored: StandardMaterial3D
static var _shrink: Curve
static var _swell: Curve


static func setup(root: Node3D) -> void:
	_root = root
	_moving = Node3D.new()
	root.add_child(_moving)
	_colored = StandardMaterial3D.new()
	_colored.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_colored.vertex_color_use_as_albedo = true
	_colored.vertex_color_is_srgb = true
	# Las explosiones se quedan donde estallan y la nave las atraviesa: pegadas a la camara no deben tapar la vista.
	_colored.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
	_colored.distance_fade_min_distance = 3.0
	_colored.distance_fade_max_distance = 9.0
	_ball = SphereMesh.new()
	_ball.radius = 0.5
	_ball.height = 1.0
	_ball.radial_segments = 12
	_ball.rings = 6
	_ball.material = _colored
	_chunk = BoxMesh.new()
	_chunk.size = Vector3(0.5, 0.8, 0.25)
	_chunk.material = _colored
	_spike = PrismMesh.new()
	_spike.size = Vector3(0.22, 1.6, 0.22)
	_spike.material = _colored
	_ring = TorusMesh.new()
	_ring.inner_radius = 0.93
	_ring.outer_radius = 1.0
	_ring.rings = 40
	_ring.ring_segments = 6
	_shrink = Curve.new()
	_shrink.add_point(Vector2(0, 1))
	_shrink.add_point(Vector2(1, 0))
	_swell = Curve.new()
	_swell.add_point(Vector2(0, 0.4))
	_swell.add_point(Vector2(0.25, 1))
	_swell.add_point(Vector2(1, 0))


static func glow(color: Color, alpha := 1.0, energy := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(color.r * energy, color.g * energy, color.b * energy, alpha)
	if alpha < 1:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


## Lo que viaja con el jugador avanza con el.
static func tick(delta: float, velocity: Vector3) -> void:
	_moving.position += velocity * delta


static func _view() -> Basis:
	var cam := _root.get_viewport().get_camera_3d()
	return cam.global_basis if cam else Basis.IDENTITY


## Orientacion de un modelo (miran hacia +Z) que va hacia `dir`. Vale tambien en vertical y boca abajo.
static func facing(dir: Vector3, up: Vector3) -> Basis:
	if dir.length_squared() < 0.0001:
		return Basis.IDENTITY
	if dir.cross(up).length_squared() < 0.0004 * dir.length_squared():
		up = Vector3(up.y, up.z, up.x)
	return Basis.looking_at(dir, up, true)


## Base con el eje Y a lo largo de `y`, para capsulas, cuerdas y rayas.
static func along(y: Vector3) -> Basis:
	var x := y.cross(Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).normalized()
	return Basis(x, y, x.cross(y))


static func shake(amount: float) -> void:
	trauma = minf(trauma + amount * Settings.shake, 1.0)


static func flash(amount: float) -> void:
	if Settings.flash:
		whiteout = maxf(whiteout, amount)


static func _burst(mesh: Mesh, at: Vector3, n: int, life: float, speed: float, size: float, colors: Array, curve: Curve) -> void:
	var p := CPUParticles3D.new()
	p.mesh = mesh
	p.amount = n
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = Vector3(0, 0, 1)
	p.spread = 180
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = speed * 0.35
	p.initial_velocity_max = speed
	p.damping_min = speed * 0.9
	p.damping_max = speed * 1.3
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	p.scale_amount_curve = curve
	p.angle_min = -180
	p.angle_max = 180
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ramp := Gradient.new()
	ramp.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	ramp.offsets = PackedFloat32Array(range(colors.size()).map(func(i: int) -> float: return i / float(colors.size())))
	ramp.colors = PackedColorArray(colors)
	p.color_initial_ramp = ramp
	if mesh == _spike:
		p.particle_flag_align_y = true
	p.position = at # antes de entrar en la escena: si no, las primeras particulas salen del origen
	p.emitting = true
	_root.add_child(p)
	p.finished.connect(p.queue_free)


static func ring(at: Vector3, radius: float, color: Color, seconds := 0.35, follow := false) -> void:
	var m := MeshInstance3D.new()
	var mat := glow(color, 0.95, 1.4)
	m.mesh = _ring
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(_moving if follow else _root).add_child(m)
	m.global_position = at
	m.global_basis = _view() * Basis.from_euler(Vector3(PI / 2 + randf_range(-0.25, 0.25), 0, randf_range(-0.25, 0.25)))
	m.scale = Vector3.ONE * radius * 0.2
	var t := m.create_tween().set_parallel()
	t.tween_property(m, "scale", Vector3.ONE * radius, seconds).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	t.tween_property(mat, "albedo_color:a", 0.0, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	t.chain().tween_callback(m.queue_free)


static func explosion(at: Vector3, size: float, tint := Color("ff5b1a")) -> void:
	_burst(_ball, at, 9, 0.6, 6.0 * size, minf(1.2 * size, 1.9), SMOKE, _swell)
	_burst(_ball, at, 14 + int(size * 5), 0.45, 5.5 * size, minf(1.5 * size, 2.6), FIRE + [tint], _swell)
	_burst(_spike, at, 14, 0.4, 20.0 * size, 0.9 * size, [Color.WHITE, Color("ffd23b"), tint], _shrink)
	_burst(_chunk, at, 7, 0.9, 13.0 * size, minf(0.7 * size, 1.1), [Color("4a4468"), tint], _shrink)
	ring(at, 2.6 * size, Color("ffe98a"))


static func big_explosion(at: Vector3) -> void:
	explosion(at, 2.3)
	ring(at, 11.0, Color("ff9a1f"), 0.5)
	ring(at, 8.0, Color.WHITE, 0.35)
	shake(0.65)
	flash(0.35)


static func sparks(at: Vector3, color: Color, n := 6, size := 0.5) -> void:
	_burst(_spike, at, n, 0.25, 14, size, [Color.WHITE, color], _shrink)


static func splat(at: Vector3, color: Color, size := 1.0) -> void:
	_burst(_ball, at, 16, 0.55, 9.0 * size, 0.9 * size, [color, color.lightened(0.4), color.darkened(0.3)], _swell)


static func puff(at: Vector3, color: Color, size: float) -> void:
	_burst(_ball, at, 1, 0.45, 1.5, size, [color], _swell)


static func shards(at: Vector3, color: Color, size: float) -> void:
	_burst(_chunk, at, 16, 0.9, 12.0 * size, 1.1 * size, [color, color.lightened(0.35), color.darkened(0.35)], _shrink)


## Rayo entre dos puntos: el acido que salta.
static func arc(a: Vector3, b: Vector3, color: Color) -> void:
	var steps := 7
	var before := a
	for i in range(1, steps + 1):
		var p := a.lerp(b, i / float(steps))
		if i < steps:
			p += _view() * Vector3(randf_range(-0.9, 0.9), randf_range(-0.9, 0.9) + sin(PI * i / steps) * 2.0, 0)
		var m := MeshInstance3D.new()
		m.mesh = rod()
		var mat := glow(color, 0.95, 1.5)
		m.material_override = mat
		_moving.add_child(m)
		stretch(m, before, p, 0.28)
		var t := m.create_tween()
		t.tween_property(mat, "albedo_color:a", 0.0, 0.4)
		t.tween_callback(m.queue_free)
		before = p


static var _rod: CylinderMesh


## Cilindro de 1x1 que stretch() coloca entre dos puntos.
static func rod() -> CylinderMesh:
	if not _rod:
		_rod = CylinderMesh.new()
		_rod.top_radius = 0.5
		_rod.bottom_radius = 0.5
		_rod.height = 1
		_rod.radial_segments = 8
		_rod.rings = 1
	return _rod


static func stretch(m: Node3D, a: Vector3, b: Vector3, width: float) -> void:
	var d := b - a
	var long := maxf(d.length(), 0.01)
	var b3 := along(d / long) if d.length() > 0.01 else Basis.IDENTITY
	m.global_transform = Transform3D(Basis(b3.x * width, b3.y * long, b3.z * width), (a + b) / 2)
