class_name Models
## Carga los .glb de assets/modelos, los centra y los deja al tamaño pedido.

static var _cache := {}


## Un modelo listo para usar: size es su lado mas largo. Mira hacia donde mire el archivo original.
## Con paint se pinta de ese color, sin su textura; las piezas negras (cabina) se quedan como estan.
static func make(name: String, size: float, paint := Color.TRANSPARENT) -> Node3D:
	var key := "%s/%s" % [name, paint.to_html()]
	if not _cache.has(key):
		_cache[key] = _prepare(name, paint)
	var holder := Node3D.new()
	var model: Node3D = _cache[key].scene.instantiate()
	_apply(model, _cache[key].materials)
	var box: AABB = _cache[key].box
	var k := size / maxf(box.get_longest_axis_size(), 0.001)
	model.scale *= k
	model.position = -box.get_center() * k
	holder.add_child(model)
	return holder


static func meshes(root: Node) -> Array[MeshInstance3D]:
	var found: Array[MeshInstance3D] = []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		found.append(n)
	if root is MeshInstance3D:
		found.append(root)
	return found


## Pinta todo el modelo de un color por encima, para los destellos de golpe. null lo quita.
static func overlay(root: Node, material: Material) -> void:
	for m in meshes(root):
		m.material_overlay = material


static func _prepare(name: String, paint: Color) -> Dictionary:
	var scene: PackedScene = load("res://assets/modelos/%s.glb" % name)
	var model: Node3D = scene.instantiate()
	var box := AABB()
	var materials := []
	for m in meshes(model):
		var place := Transform3D.IDENTITY
		var n: Node = m
		while n is Node3D: # sin entrar en el arbol no hay global_transform
			place = n.transform * place
			n = n.get_parent()
		var b := place * m.get_aabb()
		box = b if materials.is_empty() else box.merge(b)
		var own := []
		for i in m.mesh.get_surface_count():
			own.append(_cartoon(m.get_active_material(i), paint))
		materials.append(own)
	model.free()
	return {scene = scene, materials = materials, box = box}


static func _apply(model: Node, materials: Array) -> void:
	var list := meshes(model)
	for i in list.size():
		for s in materials[i].size():
			list[i].set_surface_override_material(s, materials[i][s])


# Mate y con el borde iluminado: es lo que hace que modelos de sitios distintos parezcan del mismo juego.
static func _cartoon(source: Material, paint: Color) -> Material:
	if not source is BaseMaterial3D:
		return source
	var m: BaseMaterial3D = source.duplicate()
	if paint.a > 0 and not source.resource_name in ["Black", "Orange"]:
		m = StandardMaterial3D.new()
		m.albedo_color = paint
		m.roughness = 0.8
	m.metallic = 0.0
	m.roughness = maxf(m.roughness, 0.5)
	m.metallic_specular = 0.35
	m.rim_enabled = true
	m.rim = 0.45
	m.rim_tint = 0.6
	return m
