class_name Rock
extends Thing
## Obstaculo quieto en el espacio, girando sobre si mismo: roca (las pequeñas se rompen a tiros) o cristal (solo con misil o embestida).

var crystal := false
var spin := Vector3.ZERO
var size := 3.0
var thrown := 0.0 # segundos que le quedan si la ha lanzado un jefe; 0 es una roca quieta


func setup(f: Field, at: Vector3, s: float, is_crystal: bool) -> void:
	field = f
	size = s
	crystal = is_crystal
	position = at
	radius = s * (0.36 if crystal else 0.42)
	hp = 8.0 if crystal else s * 1.3
	points = 100 if crystal else 20
	visual = Models.make("Cristal%d" % randi_range(1, 3) if crystal else "Roca%d" % randi_range(1, 5), s,
		Color.TRANSPARENT if crystal else [Color("8d6fb0"), Color("a06a9c"), Color("6f64a6")].pick_random())
	add_child(visual)
	visual.rotation = Vector3(randf() * TAU, randf() * TAU, randf() * TAU)
	spin = Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), 0)
	visual.scale = Vector3.ONE * 0.01


func tick(delta: float) -> void:
	fade_flash(delta)
	position += vel * delta
	visual.scale = visual.scale.move_toward(Vector3.ONE, delta * 2.5)
	visual.rotate_x(spin.x * delta)
	visual.rotate_y(spin.y * delta)
	if thrown > 0:
		thrown -= delta
		gone = thrown <= 0
	elif position.distance_squared_to(field.player.position) > Field.FORGET * Field.FORGET:
		gone = true


func hurt(amount: float, source: String) -> bool:
	if crystal and source == "disparo": # rebota: asi se aprende que hace falta otra cosa
		Fx.sparks(global_position + (field.player.position - position).normalized() * radius, Color("ff9af0"), 3)
		return false
	return super(amount, source)


func _die(_source: String) -> void:
	if crystal:
		Fx.shards(global_position, Color("e05cff"), size * 0.28)
		Sfx.play("cristal", -4)
	else:
		Fx.shards(global_position, Color("7a5aa8"), size * 0.26)
		Fx.explosion(global_position, size * 0.2)
		Sfx.play("explosion", -9, 1.2)
