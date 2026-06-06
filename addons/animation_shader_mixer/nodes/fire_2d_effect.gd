@tool
class_name Fire2DEffect
extends Node2D

const CORE_SHADER := preload("res://addons/animation_shader_mixer/shaders/fire_2d_distort.gdshader")
const GLOW_SHADER := preload("res://addons/animation_shader_mixer/shaders/fire_2d_distort_add.gdshader")

@export var fire_texture: Texture2D:
	set(value):
		fire_texture = value
		_rebuild()

@export var distortion_texture: Texture2D:
	set(value):
		distortion_texture = value
		_rebuild()

@export var effect_scale := Vector2(1.0, 1.0):
	set(value):
		effect_scale = value
		_rebuild()

@export var distortion_direction := Vector2(0.45, -1.0):
	set(value):
		distortion_direction = value
		_apply_shader_params()

@export_range(0.0, 0.2, 0.001) var distortion_strength := 0.035:
	set(value):
		distortion_strength = value
		_apply_shader_params()

@export_range(0.0, 0.5, 0.001) var black_cutoff := 0.055:
	set(value):
		black_cutoff = value
		_apply_shader_params()

@export_range(0.0, 8.0, 0.05) var brightness := 1.8:
	set(value):
		brightness = value
		_apply_shader_params()

@export_range(0.0, 8.0, 0.05) var distortion_cycles := 1.0:
	set(value):
		distortion_cycles = value
		_apply_shader_params()

@export_range(0.1, 20.0, 0.1) var preview_loop_seconds := 2.0

@export_range(1, 12, 1) var export_cycle_count := 1

@export_range(0.0, 2.0, 0.01) var glow_scale := 1.28:
	set(value):
		glow_scale = value
		_rebuild()

@export_range(0, 200, 1) var spark_amount := 42:
	set(value):
		spark_amount = value
		_rebuild()

@export_range(0.25, 4.0, 0.05) var spark_area_scale := 1.9:
	set(value):
		spark_area_scale = value
		_rebuild()

var core_sprite: Sprite2D
var glow_sprite: Sprite2D
var sparks: CPUParticles2D
var export_loop_duration := 1.0
var export_driven_until_msec := 0


func _ready() -> void:
	_rebuild()
	set_process(true)


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() < export_driven_until_msec:
		return

	var phase := fmod(float(Time.get_ticks_msec()) / 1000.0, preview_loop_seconds) / preview_loop_seconds
	_set_shader_phase(phase)


func _rebuild() -> void:
	if not is_inside_tree():
		return

	_ensure_children()
	core_sprite.texture = fire_texture
	core_sprite.scale = effect_scale
	glow_sprite.texture = fire_texture
	glow_sprite.scale = effect_scale * glow_scale
	_setup_sparks()
	_apply_shader_params()


func _ensure_children() -> void:
	core_sprite = get_node_or_null("FireCore")
	if core_sprite == null:
		core_sprite = Sprite2D.new()
		core_sprite.name = "FireCore"
		add_child(core_sprite)

	glow_sprite = get_node_or_null("FireGlow_Additive")
	if glow_sprite == null:
		glow_sprite = Sprite2D.new()
		glow_sprite.name = "FireGlow_Additive"
		add_child(glow_sprite)
		move_child(glow_sprite, 0)

	sparks = get_node_or_null("TinySparks")
	if sparks == null:
		sparks = CPUParticles2D.new()
		sparks.name = "TinySparks"
		add_child(sparks)

	if core_sprite.material == null:
		var core_material := ShaderMaterial.new()
		core_material.shader = CORE_SHADER
		core_sprite.material = core_material

	if glow_sprite.material == null:
		var glow_material := ShaderMaterial.new()
		glow_material.shader = GLOW_SHADER
		glow_sprite.material = glow_material


func _apply_shader_params() -> void:
	if core_sprite == null or glow_sprite == null:
		return

	for sprite in [core_sprite, glow_sprite]:
		var material := sprite.material as ShaderMaterial
		if material == null:
			continue
		material.set_shader_parameter("distortion_texture", distortion_texture)
		material.set_shader_parameter("distortion_direction", distortion_direction)
		material.set_shader_parameter("distortion_strength", distortion_strength)
		material.set_shader_parameter("black_cutoff", black_cutoff)
		material.set_shader_parameter("brightness", brightness)
		material.set_shader_parameter("distortion_cycles", distortion_cycles)


func set_export_time(seconds: float, loop_duration: float, frame: int, frame_count: int) -> void:
	export_driven_until_msec = Time.get_ticks_msec() + 250
	export_loop_duration = maxf(loop_duration, 0.001)
	var frame_denominator := maxi(frame_count - 1, 1)
	var export_phase := (float(frame) / float(frame_denominator)) * float(export_cycle_count)
	_set_shader_phase(export_phase)
	if sparks:
		sparks.preprocess = fmod(seconds, export_loop_duration)
		sparks.restart()
		sparks.emitting = true


func _set_shader_phase(export_phase: float) -> void:
	for sprite in [core_sprite, glow_sprite]:
		if sprite == null:
			continue
		var material := sprite.material as ShaderMaterial
		if material:
			material.set_shader_parameter("export_phase", export_phase)


func _setup_sparks() -> void:
	if sparks == null:
		return

	sparks.emitting = true
	sparks.amount = spark_amount
	sparks.lifetime = 1.85
	sparks.preprocess = 1.85
	sparks.explosiveness = 0.0
	sparks.randomness = 0.94
	sparks.local_coords = false
	sparks.position = Vector2(0.0, 78.0) * effect_scale
	sparks.direction = Vector2(0.12, -1.0).normalized()
	sparks.spread = 138.0
	sparks.gravity = Vector2(distortion_direction.x * 14.0, -18.0)
	sparks.initial_velocity_min = 22.0 * spark_area_scale
	sparks.initial_velocity_max = 96.0 * spark_area_scale
	sparks.scale_amount_min = 0.16
	sparks.scale_amount_max = 0.78
	sparks.color = Color(0.898, 0.337, 0.337, 0.82)
	sparks.set("use_fixed_seed", true)
	sparks.set("random_seed", 2401)
	sparks.angular_velocity_min = -120.0
	sparks.angular_velocity_max = 120.0
	sparks.radial_accel_min = -16.0
	sparks.radial_accel_max = 28.0
	sparks.tangential_accel_min = -34.0
	sparks.tangential_accel_max = 34.0
	sparks.damping_min = 4.0
	sparks.damping_max = 18.0

	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	gradient.colors = PackedColorArray([
		Color(1.0, 0.68, 0.58, 0.0),
		Color(0.898, 0.337, 0.337, 0.86),
		Color(0.898, 0.337, 0.337, 0.0),
	])
	sparks.color_ramp = gradient
