@tool
class_name GrayscaleNoiseImage2D
extends Sprite2D

const EFFECT_SHADER := preload("res://addons/animation_shader_mixer/shaders/grayscale_noise_loop.gdshader")

@export_range(0.1, 60.0, 0.1) var preview_loop_seconds := 3.0
@export_range(0.0, 1.0, 0.01) var grayscale_mix := 1.0:
	set(value):
		grayscale_mix = value
		_apply_parameters()
@export_range(0.0, 2.0, 0.01) var brightness := 1.0:
	set(value):
		brightness = value
		_apply_parameters()
@export_range(0.0, 2.0, 0.01) var contrast := 1.05:
	set(value):
		contrast = value
		_apply_parameters()
@export_range(0.0, 0.5, 0.001) var noise_amount := 0.055:
	set(value):
		noise_amount = value
		_apply_parameters()
@export_range(8.0, 800.0, 1.0) var grain_scale := 260.0:
	set(value):
		grain_scale = value
		_apply_parameters()
@export_range(0.0, 0.5, 0.001) var scanline_amount := 0.025:
	set(value):
		scanline_amount = value
		_apply_parameters()
@export_range(1.0, 500.0, 1.0) var scanline_density := 150.0:
	set(value):
		scanline_density = value
		_apply_parameters()
@export_range(0.0, 0.05, 0.0001) var horizontal_jitter := 0.0025:
	set(value):
		horizontal_jitter = value
		_apply_parameters()
@export_range(1.0, 300.0, 1.0) var jitter_bands := 90.0:
	set(value):
		jitter_bands = value
		_apply_parameters()
@export_range(1, 30, 1) var noise_cycles := 6:
	set(value):
		noise_cycles = value
		_apply_parameters()
@export_range(0.0, 1.0, 0.01) var flicker_amount := 0.12:
	set(value):
		flicker_amount = value
		_apply_parameters()
@export_range(1, 30, 1) var flicker_cycles := 4:
	set(value):
		flicker_cycles = value
		_apply_parameters()
@export_range(0.0, 1.0, 0.01) var noise_pulse_amount := 0.22:
	set(value):
		noise_pulse_amount = value
		_apply_parameters()
@export_range(1, 30, 1) var noise_pulse_cycles := 3:
	set(value):
		noise_pulse_cycles = value
		_apply_parameters()

var export_driven_until_msec := 0


func _ready() -> void:
	_ensure_material()
	_apply_parameters()
	set_process(true)


func _process(_delta: float) -> void:
	if Time.get_ticks_msec() < export_driven_until_msec:
		return

	var duration := maxf(preview_loop_seconds, 0.001)
	var phase := fmod(float(Time.get_ticks_msec()) / 1000.0, duration) / duration
	_set_phase(phase)


func set_export_time(_seconds: float, _loop_duration: float, frame: int, frame_count: int) -> void:
	export_driven_until_msec = Time.get_ticks_msec() + 250
	var denominator := maxi(frame_count - 1, 1)
	_set_phase(float(frame) / float(denominator))


func _ensure_material() -> void:
	var shader_material := material as ShaderMaterial
	if shader_material != null and shader_material.shader == EFFECT_SHADER:
		return

	shader_material = ShaderMaterial.new()
	shader_material.shader = EFFECT_SHADER
	material = shader_material


func _apply_parameters() -> void:
	if not is_inside_tree():
		return
	_ensure_material()
	var shader_material := material as ShaderMaterial
	shader_material.set_shader_parameter("grayscale_mix", grayscale_mix)
	shader_material.set_shader_parameter("brightness", brightness)
	shader_material.set_shader_parameter("contrast", contrast)
	shader_material.set_shader_parameter("noise_amount", noise_amount)
	shader_material.set_shader_parameter("grain_scale", grain_scale)
	shader_material.set_shader_parameter("scanline_amount", scanline_amount)
	shader_material.set_shader_parameter("scanline_density", scanline_density)
	shader_material.set_shader_parameter("horizontal_jitter", horizontal_jitter)
	shader_material.set_shader_parameter("jitter_bands", jitter_bands)
	shader_material.set_shader_parameter("noise_cycles", noise_cycles)
	shader_material.set_shader_parameter("flicker_amount", flicker_amount)
	shader_material.set_shader_parameter("flicker_cycles", flicker_cycles)
	shader_material.set_shader_parameter("noise_pulse_amount", noise_pulse_amount)
	shader_material.set_shader_parameter("noise_pulse_cycles", noise_pulse_cycles)


func _set_phase(phase: float) -> void:
	_ensure_material()
	var shader_material := material as ShaderMaterial
	shader_material.set_shader_parameter("loop_phase", phase)
