@tool
extends EditorPlugin

const DOCK_SCENE := preload("res://addons/animation_shader_mixer/dock/animation_shader_mixer_dock.tscn")

var dock: Control
var bottom_panel: Control
var bottom_panel_button: Button


func _enter_tree() -> void:
	var png_sequence_player := load("res://addons/animation_shader_mixer/nodes/png_sequence_player_2d.gd")
	var composition_exporter := load("res://addons/animation_shader_mixer/nodes/composition_exporter.gd")
	var effect_3d_viewport_2d := load("res://addons/animation_shader_mixer/nodes/effect_3d_viewport_2d.gd")
	var fire_2d_effect := load("res://addons/animation_shader_mixer/nodes/fire_2d_effect.gd")
	var spa_particle_effect_2d := load("res://addons/animation_shader_mixer/nodes/spa_particle_effect_2d.gd")
	var grayscale_noise_image_2d := load("res://addons/animation_shader_mixer/nodes/grayscale_noise_image_2d.gd")
	if png_sequence_player:
		add_custom_type("PngSequencePlayer2D", "Sprite2D", png_sequence_player, null)
	if composition_exporter:
		add_custom_type("CompositionExporter", "SubViewportContainer", composition_exporter, null)
	if effect_3d_viewport_2d:
		add_custom_type("Effect3DViewport2D", "Sprite2D", effect_3d_viewport_2d, null)
	if fire_2d_effect:
		add_custom_type("Fire2DEffect", "Node2D", fire_2d_effect, null)
	if spa_particle_effect_2d:
		add_custom_type("SpaParticleEffect2D", "CPUParticles2D", spa_particle_effect_2d, null)
	if grayscale_noise_image_2d:
		add_custom_type("GrayscaleNoiseImage2D", "Sprite2D", grayscale_noise_image_2d, null)

	dock = DOCK_SCENE.instantiate()
	dock.name = "Animation Shader Mixer"
	add_control_to_dock(DOCK_SLOT_RIGHT_UL, dock)

	bottom_panel = DOCK_SCENE.instantiate()
	bottom_panel.name = "Animation Shader Mixer"
	bottom_panel_button = add_control_to_bottom_panel(bottom_panel, "Animation Shader Mixer")
	add_tool_menu_item("Animation Shader Mixer: Open Export Scene", _open_export_scene)


func _exit_tree() -> void:
	remove_tool_menu_item("Animation Shader Mixer: Open Export Scene")
	remove_custom_type("GrayscaleNoiseImage2D")
	remove_custom_type("SpaParticleEffect2D")
	remove_custom_type("Fire2DEffect")
	remove_custom_type("Effect3DViewport2D")
	remove_custom_type("CompositionExporter")
	remove_custom_type("PngSequencePlayer2D")

	if dock:
		remove_control_from_docks(dock)
		dock.queue_free()
		dock = null

	if bottom_panel:
		remove_control_from_bottom_panel(bottom_panel)
		bottom_panel.queue_free()
		bottom_panel = null
		bottom_panel_button = null


func _open_export_scene() -> void:
	EditorInterface.open_scene_from_path("res://addons/animation_shader_mixer/scenes/composition_export_scene.tscn")
