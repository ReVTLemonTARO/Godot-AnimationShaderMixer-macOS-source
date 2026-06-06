@tool
class_name Effect3DViewport2D
extends Sprite2D

@export var viewport_size := Vector2i(512, 512):
	set(value):
		viewport_size = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
		_apply_settings()

@export var effect_scene: PackedScene:
	set(value):
		effect_scene = value
		_rebuild_effect()

@export var camera_position := Vector3(0.0, 0.0, 6.0):
	set(value):
		camera_position = value
		_apply_settings()

@export var camera_rotation_degrees := Vector3.ZERO:
	set(value):
		camera_rotation_degrees = value
		_apply_settings()

@export_range(1.0, 120.0, 0.1) var camera_fov := 45.0:
	set(value):
		camera_fov = value
		_apply_settings()

@export var glow_enabled := true:
	set(value):
		glow_enabled = value
		_apply_environment()

@export_range(0.0, 8.0, 0.05) var glow_strength := 1.6:
	set(value):
		glow_strength = value
		_apply_environment()

@export_range(0.0, 8.0, 0.05) var glow_intensity := 1.25:
	set(value):
		glow_intensity = value
		_apply_environment()

var viewport: SubViewport
var root_3d: Node3D
var camera: Camera3D
var environment_node: WorldEnvironment
var effect_instance: Node


func _ready() -> void:
	_ensure_nodes()
	_apply_settings()
	_rebuild_effect()


func _ensure_nodes() -> void:
	viewport = get_node_or_null("EffectViewport")
	if viewport == null:
		viewport = SubViewport.new()
		viewport.name = "EffectViewport"
		add_child(viewport)

	root_3d = viewport.get_node_or_null("Root3D")
	if root_3d == null:
		root_3d = Node3D.new()
		root_3d.name = "Root3D"
		viewport.add_child(root_3d)

	camera = root_3d.get_node_or_null("Camera3D")
	if camera == null:
		camera = Camera3D.new()
		camera.name = "Camera3D"
		root_3d.add_child(camera)

	environment_node = root_3d.get_node_or_null("GlowEnvironment")
	if environment_node == null:
		environment_node = WorldEnvironment.new()
		environment_node.name = "GlowEnvironment"
		root_3d.add_child(environment_node)


func _apply_settings() -> void:
	if not is_inside_tree():
		return

	_ensure_nodes()
	viewport.size = viewport_size
	viewport.transparent_bg = true
	viewport.own_world_3d = true
	viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	camera.current = true
	camera.position = camera_position
	camera.rotation_degrees = camera_rotation_degrees
	camera.fov = camera_fov

	texture = viewport.get_texture()
	centered = true
	_apply_environment()


func _apply_environment() -> void:
	if not is_inside_tree():
		return

	_ensure_nodes()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CLEAR_COLOR
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(1.0, 0.58, 0.28)
	environment.ambient_light_energy = 0.2
	environment.glow_enabled = glow_enabled
	environment.glow_strength = glow_strength
	environment.glow_intensity = glow_intensity
	environment.glow_bloom = 0.35
	environment_node.environment = environment


func _rebuild_effect() -> void:
	if not is_inside_tree():
		return

	_ensure_nodes()
	if effect_instance:
		effect_instance.queue_free()
		effect_instance = null

	if effect_scene:
		effect_instance = effect_scene.instantiate()
		effect_instance.name = "EffectScene"
		root_3d.add_child(effect_instance)

	_apply_settings()
