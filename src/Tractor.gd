class_name Tractor
extends Node3D
## Rayo de captura: de la nave que lo lanza a donde apunta. Solo se dibuja; quien lo usa decide si atrapa.

var _parts: Array[MeshInstance3D] = []


func _init() -> void:
	visible = false
	for look: Array in [[Shots.ENEMY_COLOR, 0.3], [Color("ffd0e6"), 0.35]]:
		var m := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.5
		cone.bottom_radius = 0.12
		cone.height = 1
		cone.cap_top = false # sin tapas: se mira desde dentro
		cone.cap_bottom = false
		cone.radial_segments = 24
		m.mesh = cone
		m.material_override = Fx.glow(look[0], look[1], 1.3)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_parts.append(m)


func aim(from: Vector3, to: Vector3, width: float) -> void:
	visible = true
	var beat := 1.0 + 0.12 * sin(Time.get_ticks_msec() * 0.03)
	Fx.stretch(_parts[0], from, to, width * beat)
	Fx.stretch(_parts[1], from, to, width * 0.35 / beat)
