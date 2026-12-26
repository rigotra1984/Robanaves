class_name World
extends Node3D
## El espacio: cielo, luz, planetas y las rayas que dan sensacion de velocidad. No afecta al juego.

const STREAKS := 130
const SKY := """
shader_type sky;
render_mode use_quarter_res_pass;
float hash(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x); vec3 f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void sky() {
	if (AT_QUARTER_RES_PASS) {
		vec3 p = EYEDIR * 2.4;
		p += 0.9 * vec3(noise(p + 3.0), noise(p + 7.0), noise(p + 11.0));
		float n = noise(p) * 0.55 + noise(p * 2.1) * 0.28 + noise(p * 4.3) * 0.17;
		vec3 c = mix(vec3(0.012, 0.012, 0.075), vec3(0.075, 0.025, 0.24), smoothstep(0.28, 0.5, n));
		c = mix(c, vec3(0.26, 0.045, 0.42), smoothstep(0.48, 0.66, n));
		c = mix(c, vec3(0.62, 0.10, 0.34), smoothstep(0.66, 0.85, n));
		COLOR = c;
	} else {
		vec3 g = EYEDIR * 95.0; vec3 id = floor(g); float h = hash(id);
		float d = length(fract(g) - 0.5);
		float star = h > 0.972 ? smoothstep(0.20 + 0.18 * fract(h * 91.0), 0.05, d) : 0.0;
		COLOR = QUARTER_RES_COLOR.rgb + star * mix(vec3(0.7, 0.85, 1.0), vec3(1.0, 0.85, 0.7), fract(h * 57.0));
	}
}
"""

var env := Environment.new()

var _streaks := MultiMeshInstance3D.new()
var _points := PackedVector3Array()
var _planets: Array[Node3D] = []


func _ready() -> void:
	var shader := Shader.new()
	shader.code = SKY
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = shader
	env.sky = Sky.new()
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_32
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a89cff")
	env.ambient_light_energy = 0.75
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_color = Color("fff0dd")
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 80
	add_child(sun)
	var back := DirectionalLight3D.new() # contraluz azul: separa las naves del fondo
	back.rotation_degrees = Vector3(20, 160, 0)
	back.light_color = Color("7fa4ff")
	back.light_energy = 0.6
	add_child(back)

	_planet("PlanetaAnillo", 330, Vector3(-300, 90, -620))
	_planet("PlanetaVerde", 90, Vector3(300, 150, -640))
	_planet("PlanetaMorado", 130, Vector3(250, -170, -660))
	_planet("Luna", 36, Vector3(-60, 190, -600))

	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.05, 1)
	mesh.material = Fx.glow(Color("bfe8ff"), 0.55, 1.2)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = STREAKS
	_streaks.multimesh = mm
	_streaks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_streaks.custom_aabb = AABB(Vector3(-60, -60, -200), Vector3(120, 120, 230))
	add_child(_streaks)
	for i in STREAKS:
		_points.append(_random_point(randf_range(-170, 10)))


func _planet(name: String, size: float, at: Vector3) -> void:
	var p := Models.make(name, size)
	add_child(p)
	p.position = at
	p.rotation = Vector3(0.4, randf() * TAU, 0.25)
	for m in Models.meshes(p):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_planets.append(p)


# Fuera del pasillo central, para no tapar la accion.
func _random_point(z: float) -> Vector3:
	var a := randf() * TAU
	var r := randf_range(9, 42)
	return Vector3(cos(a) * r, sin(a) * r * 0.75, z)


func tick(delta: float, speed: float) -> void:
	var long := clampf(speed * 0.09, 0.6, 9.0)
	for i in STREAKS:
		_points[i].z += speed * 1.5 * delta
		if _points[i].z > 14:
			_points[i] = _random_point(-170)
		_streaks.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(1, 1, long)), _points[i]))
	for p in _planets:
		p.rotate_object_local(Vector3.UP, 0.02 * delta)
