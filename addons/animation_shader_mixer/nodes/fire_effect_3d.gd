@tool
class_name FireEffect3D
extends Node3D

@export_range(0.1, 4.0, 0.05) var core_scale := 1.0:
	set(value):
		core_scale = value
		_rebuild()

@export_range(0.0, 5.0, 0.05) var wind_right := 0.45:
	set(value):
		wind_right = value
		_rebuild()

@export_range(0.0, 5.0, 0.05) var wind_up := 1.0:
	set(value):
		wind_up = value
		_rebuild()

@export_range(0.0, 8.0, 0.05) var glow_energy := 3.0:
	set(value):
		glow_energy = value
		_rebuild()

@export_range(0.0, 1.0, 0.01) var spark_amount := 0.55:
	set(value):
		spark_amount = value
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree():
		return

	for child in get_children():
		remove_child(child)
		child.queue_free()

	_add_fire_layer("FireCore", 96, 1.0, Color(1.0, 0.36, 0.04, 0.72), glow_energy, 0.38, 1.0, false)
	_add_fire_layer("FireGlow_Additive", 72, 1.25, Color(1.0, 0.58, 0.08, 0.28), glow_energy * 1.8, 0.62, 1.35, true)
	_add_sparks()


func _add_fire_layer(layer_name: String, amount: int, alpha_scale: float, color: Color, emission_energy: float, size_min: float, size_max: float, additive: bool) -> void:
	var particles := CPUParticles3D.new()
	particles.name = layer_name
	add_child(particles)

	var mesh := QuadMesh.new()
	mesh.size = Vector2(1.0, 1.0) * core_scale
	mesh.material = _make_fire_material(color, emission_energy, additive)

	particles.set("emitting", true)
	particles.set("amount", amount)
	particles.set("lifetime", 0.8)
	particles.set("preprocess", 0.8)
	particles.set("randomness", 0.65)
	particles.set("local_coords", true)
	particles.set("draw_pass_1", mesh)
	particles.set("direction", Vector3(wind_right, wind_up, 0.0).normalized())
	particles.set("spread", 28.0)
	particles.set("gravity", Vector3(wind_right * 0.35, 1.4, 0.0))
	particles.set("initial_velocity_min", 0.35)
	particles.set("initial_velocity_max", 1.25)
	particles.set("scale_amount_min", size_min * alpha_scale)
	particles.set("scale_amount_max", size_max * alpha_scale)
	particles.set("color", color)
	particles.set("visibility_aabb", AABB(Vector3(-3.0, -2.0, -3.0), Vector3(6.0, 7.0, 6.0)))


func _add_sparks() -> void:
	var particles := CPUParticles3D.new()
	particles.name = "TinySparks"
	add_child(particles)

	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.045, 0.045) * core_scale
	mesh.material = _make_spark_material()

	particles.set("emitting", true)
	particles.set("amount", int(90.0 * spark_amount))
	particles.set("lifetime", 1.15)
	particles.set("preprocess", 1.15)
	particles.set("randomness", 0.85)
	particles.set("local_coords", true)
	particles.set("draw_pass_1", mesh)
	particles.set("direction", Vector3(wind_right * 0.8, wind_up, 0.0).normalized())
	particles.set("spread", 42.0)
	particles.set("gravity", Vector3(wind_right * 0.18, 0.45, 0.0))
	particles.set("initial_velocity_min", 0.6)
	particles.set("initial_velocity_max", 1.9)
	particles.set("scale_amount_min", 0.35)
	particles.set("scale_amount_max", 1.0)
	particles.set("color", Color(1.0, 0.72, 0.22, 0.75))
	particles.set("visibility_aabb", AABB(Vector3(-3.0, -2.0, -3.0), Vector3(6.0, 7.0, 6.0)))


func _make_fire_material(color: Color, emission_energy: float, additive: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = Color(color.r, color.g, color.b)
	material.emission_energy_multiplier = emission_energy
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	if additive:
		material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	else:
		material.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	return material


func _make_spark_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.7, 0.18, 0.85)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.55, 0.12)
	material.emission_energy_multiplier = glow_energy * 2.2
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	return material
