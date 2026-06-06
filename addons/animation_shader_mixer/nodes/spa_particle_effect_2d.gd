@tool
class_name SpaParticleEffect2D
extends CPUParticles2D

@export var particle_texture: Texture2D:
	set(value):
		particle_texture = value
		_apply_settings()

@export_range(0, 300, 1) var particle_amount := 18:
	set(value):
		particle_amount = value
		_apply_settings()

@export_range(0.05, 8.0, 0.05) var particle_lifetime := 1.45:
	set(value):
		particle_lifetime = value
		_apply_settings()

@export_range(0.0, 8.0, 0.05) var prewarm_seconds := 1.45:
	set(value):
		prewarm_seconds = value
		_apply_settings()

@export var auto_play := true:
	set(value):
		auto_play = value
		_apply_settings()

@export var loop_burst := false:
	set(value):
		loop_burst = value
		_apply_settings()

@export var preview_burst := false:
	set(value):
		preview_burst = false
		if Engine.is_editor_hint() and is_inside_tree():
			burst()

@export_range(0.05, 20.0, 0.05) var loop_interval := 2.2:
	set(value):
		loop_interval = value
		_restart_loop_timer()

@export var sync_loop_interval_to_export := true
@export_range(1, 64, 1) var bursts_per_loop := 1

@export_range(0.0, 1.0, 0.01) var burst_randomness := 0.55:
	set(value):
		burst_randomness = value
		_apply_settings()

@export var emit_direction := Vector2(0.55, -1.0):
	set(value):
		emit_direction = value
		_apply_settings()

@export_range(0.0, 180.0, 1.0) var spread_degrees := 46.0:
	set(value):
		spread_degrees = value
		_apply_settings()

@export_range(0.0, 400.0, 1.0) var velocity_min := 42.0:
	set(value):
		velocity_min = value
		_apply_settings()

@export_range(0.0, 600.0, 1.0) var velocity_max := 118.0:
	set(value):
		velocity_max = value
		_apply_settings()

@export var gravity_vector := Vector2(10.0, -24.0):
	set(value):
		gravity_vector = value
		_apply_settings()

@export_range(0.01, 5.0, 0.01) var scale_min := 0.18:
	set(value):
		scale_min = value
		_apply_settings()

@export_range(0.01, 5.0, 0.01) var scale_max := 0.58:
	set(value):
		scale_max = value
		_apply_settings()

@export_range(-720.0, 720.0, 1.0) var angular_velocity_min_value := -90.0:
	set(value):
		angular_velocity_min_value = value
		_apply_settings()

@export_range(-720.0, 720.0, 1.0) var angular_velocity_max_value := 90.0:
	set(value):
		angular_velocity_max_value = value
		_apply_settings()

@export_range(-300.0, 300.0, 1.0) var radial_accel_min_value := -10.0:
	set(value):
		radial_accel_min_value = value
		_apply_settings()

@export_range(-300.0, 300.0, 1.0) var radial_accel_max_value := 24.0:
	set(value):
		radial_accel_max_value = value
		_apply_settings()

@export_range(-300.0, 300.0, 1.0) var tangential_accel_min_value := -18.0:
	set(value):
		tangential_accel_min_value = value
		_apply_settings()

@export_range(-300.0, 300.0, 1.0) var tangential_accel_max_value := 18.0:
	set(value):
		tangential_accel_max_value = value
		_apply_settings()

@export_range(0.0, 200.0, 1.0) var damping_min_value := 7.0:
	set(value):
		damping_min_value = value
		_apply_settings()

@export_range(0.0, 200.0, 1.0) var damping_max_value := 20.0:
	set(value):
		damping_max_value = value
		_apply_settings()

@export var start_color := Color(0.937, 0.847, 0.627, 0.0):
	set(value):
		start_color = value
		_apply_settings()

@export var peak_color := Color(0.937, 0.847, 0.627, 0.82):
	set(value):
		peak_color = value
		_apply_settings()

@export var end_color := Color(0.898, 0.337, 0.337, 0.0):
	set(value):
		end_color = value
		_apply_settings()

@export_range(0.0, 0.8, 0.01) var fade_in_ratio := 0.18:
	set(value):
		fade_in_ratio = value
		_apply_settings()

@export_range(0.2, 1.0, 0.01) var fade_out_start_ratio := 0.72:
	set(value):
		fade_out_start_ratio = value
		_apply_settings()

var loop_timer: Timer
var last_export_burst_slot := -1


func _ready() -> void:
	_ensure_timer()
	_apply_settings()
	if auto_play and not Engine.is_editor_hint():
		call_deferred("burst")


func burst() -> void:
	restart()
	emitting = true
	if loop_burst:
		_restart_loop_timer()


func stop_burst() -> void:
	emitting = false
	if loop_timer:
		loop_timer.stop()


func _apply_settings() -> void:
	if not is_inside_tree():
		return

	texture = particle_texture
	emitting = false
	amount = particle_amount
	lifetime = particle_lifetime
	preprocess = 0.0 if not loop_burst else prewarm_seconds
	one_shot = true
	explosiveness = 1.0
	randomness = burst_randomness
	local_coords = false
	direction = emit_direction.normalized()
	spread = spread_degrees
	gravity = gravity_vector
	initial_velocity_min = velocity_min
	initial_velocity_max = velocity_max
	scale_amount_min = scale_min
	scale_amount_max = scale_max
	angular_velocity_min = angular_velocity_min_value
	angular_velocity_max = angular_velocity_max_value
	radial_accel_min = radial_accel_min_value
	radial_accel_max = radial_accel_max_value
	tangential_accel_min = tangential_accel_min_value
	tangential_accel_max = tangential_accel_max_value
	damping_min = damping_min_value
	damping_max = damping_max_value
	color = peak_color

	var gradient := Gradient.new()
	var fade_in := minf(fade_in_ratio, fade_out_start_ratio - 0.01)
	var fade_out_start := maxf(fade_out_start_ratio, fade_in + 0.01)
	gradient.offsets = PackedFloat32Array([0.0, fade_in, fade_out_start, 1.0])
	gradient.colors = PackedColorArray([
		start_color,
		peak_color,
		Color(0.898, 0.337, 0.337, 0.34),
		end_color,
	])
	color_ramp = gradient

	if auto_play and not emitting and not Engine.is_editor_hint():
		call_deferred("burst")


func _ensure_timer() -> void:
	loop_timer = get_node_or_null("LoopTimer")
	if loop_timer == null:
		loop_timer = Timer.new()
		loop_timer.name = "LoopTimer"
		loop_timer.one_shot = false
		add_child(loop_timer)
		loop_timer.timeout.connect(burst)


func _restart_loop_timer() -> void:
	if not is_inside_tree():
		return

	_ensure_timer()
	loop_timer.stop()
	loop_timer.wait_time = loop_interval
	if loop_burst and auto_play and not Engine.is_editor_hint():
		loop_timer.start()


func set_export_time(seconds: float, loop_duration: float, frame: int, frame_count: int) -> void:
	var safe_loop_duration := maxf(loop_duration, 0.001)
	var looped_seconds := fmod(seconds, safe_loop_duration)
	var interval := safe_loop_duration / float(maxi(bursts_per_loop, 1)) if sync_loop_interval_to_export else maxf(loop_interval, 0.001)
	var phase := looped_seconds

	if loop_burst:
		phase = fmod(looped_seconds, interval)

	if frame == 0:
		last_export_burst_slot = -1

	if phase > particle_lifetime:
		emitting = false
		return

	# Rebuild the particle state deterministically for this exported frame.
	preprocess = phase
	emitting = false
	restart()
	emitting = true
