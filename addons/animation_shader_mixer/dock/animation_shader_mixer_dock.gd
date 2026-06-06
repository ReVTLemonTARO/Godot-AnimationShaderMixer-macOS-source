@tool
extends VBoxContainer

const EXPORT_SCENE := "res://addons/animation_shader_mixer/scenes/composition_export_scene.tscn"
const PNG_SEQUENCE_PLAYER := preload("res://addons/animation_shader_mixer/nodes/png_sequence_player_2d.gd")
const FIRE_2D_SCRIPT := preload("res://addons/animation_shader_mixer/nodes/fire_2d_effect.gd")
const SPA_PARTICLE_SCRIPT := preload("res://addons/animation_shader_mixer/nodes/spa_particle_effect_2d.gd")
const GRAYSCALE_NOISE_SCRIPT := preload("res://addons/animation_shader_mixer/nodes/grayscale_noise_image_2d.gd")
const EXPORT_REQUEST_FILE := "user://animation_shader_mixer_export_request.flag"

@onready var create_sequence_player_button: Button = $CreateSequencePlayerButton
@onready var create_fire_2d_button: Button = $CreateFire2DButton
@onready var create_spa_particle_button: Button = $CreateSpaParticleButton
@onready var create_grayscale_noise_button: Button = $CreateGrayscaleNoiseButton
@onready var extract_gif_button: Button = $ExtractGifButton
@onready var open_scene_button: Button = $OpenSceneButton
@onready var run_scene_button: Button = $RunSceneButton
@onready var encode_only_button: Button = $EncodeOnlyButton
@onready var status_label: Label = $Status


func _ready() -> void:
	create_sequence_player_button.pressed.connect(_add_sequence_player)
	create_fire_2d_button.pressed.connect(_add_fire_2d)
	create_spa_particle_button.pressed.connect(_add_spa_particle)
	create_grayscale_noise_button.pressed.connect(_add_grayscale_noise)
	extract_gif_button.pressed.connect(_extract_selected_gif)
	open_scene_button.pressed.connect(_open_export_scene)
	run_scene_button.pressed.connect(_run_current_scene)
	encode_only_button.pressed.connect(_encode_only)


func _add_sequence_player() -> void:
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty():
		_set_status("Select Viewport/Stage or another Node2D parent first.")
		return

	var parent := selected[0]
	if not parent is Node:
		_set_status("Selection is not a node.")
		return

	var player := Sprite2D.new()
	player.name = "PngSequencePlayer2D"
	player.set_script(PNG_SEQUENCE_PLAYER)
	parent.add_child(player)
	player.owner = EditorInterface.get_edited_scene_root()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(player)
	_set_status("Added PngSequencePlayer2D. Set sequence_dir in the Inspector.")


func _add_fire_2d() -> void:
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty():
		_set_status("Select Viewport/Stage first.")
		return

	var parent := selected[0]
	if not parent is Node:
		_set_status("Selection is not a node.")
		return

	var fire1 := Node2D.new()
	fire1.name = "Fire2DEffectA"
	fire1.set_script(FIRE_2D_SCRIPT)
	var fire2 := Node2D.new()
	fire2.name = "Fire2DEffectB"
	fire2.set_script(FIRE_2D_SCRIPT)
	fire1.position = Vector2(430, 720)
	fire2.position = Vector2(590, 720)
	parent.add_child(fire2)
	parent.add_child(fire1)
	fire1.owner = EditorInterface.get_edited_scene_root()
	fire2.owner = EditorInterface.get_edited_scene_root()

	var png_player := _find_direct_child_with_method(parent, "set_time")
	if png_player:
		var png_index := png_player.get_index()
		parent.move_child(fire2, png_index)
		parent.move_child(fire1, png_player.get_index() + 1)

	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(fire1)
	_set_status("Added two Fire2DEffect nodes. Assign fire_texture and distortion_texture in Inspector.")


func _add_spa_particle() -> void:
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty():
		_set_status("Select Viewport/Stage first.")
		return

	var parent := selected[0]
	if not parent is Node:
		_set_status("Selection is not a node.")
		return

	var spa := CPUParticles2D.new()
	spa.name = "SpaParticleEffect2D"
	spa.set_script(SPA_PARTICLE_SCRIPT)
	spa.position = Vector2(512, 650)
	parent.add_child(spa)
	spa.owner = EditorInterface.get_edited_scene_root()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(spa)
	_set_status("Added SpaParticleEffect2D. Tune direction, spread, velocity, lifetime, and colors in Inspector.")


func _add_grayscale_noise() -> void:
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty():
		_set_status("Select Viewport/Stage first.")
		return

	var parent := selected[0]
	if not parent is Node:
		_set_status("Selection is not a node.")
		return

	var effect := Sprite2D.new()
	effect.name = "GrayscaleNoiseImage2D"
	effect.set_script(GRAYSCALE_NOISE_SCRIPT)
	effect.position = Vector2(512, 512)
	parent.add_child(effect)
	effect.owner = EditorInterface.get_edited_scene_root()
	EditorInterface.get_selection().clear()
	EditorInterface.get_selection().add_node(effect)
	_set_status("Added grayscale loop noise. Assign a texture and tune shader parameters in Inspector.")


func _find_direct_child_with_method(parent: Node, method_name: String) -> Node:
	for child in parent.get_children():
		if child.has_method(method_name):
			return child
	return null


func _extract_selected_gif() -> void:
	var selected := EditorInterface.get_selection().get_selected_nodes()
	if selected.is_empty():
		_set_status("Select a PngSequencePlayer2D first.")
		return

	var player := selected[0]
	if not player.has_method("extract_gif_to_sequence"):
		_set_status("Selected node is not a PngSequencePlayer2D.")
		return

	player.call("extract_gif_to_sequence")
	_set_status("Extracted GIF. If ffmpeg failed, check the Output panel.")


func _open_export_scene() -> void:
	EditorInterface.open_scene_from_path(EXPORT_SCENE)
	_set_status("Opened export scene.")


func _run_current_scene() -> void:
	var root := EditorInterface.get_edited_scene_root()
	var exporter := _find_current_exporter(root)
	if exporter == null:
		_set_status("Select one visible CompositionExporter, or hide the others.")
		return

	if not _write_export_request(root, exporter):
		_set_status("Cannot create export request. Check Output panel.")
		return

	EditorInterface.play_current_scene()
	_set_status("Running export: %s" % exporter.name)


func _encode_only() -> void:
	var root := EditorInterface.get_edited_scene_root()
	var exporter := _find_current_exporter(root)
	if exporter == null:
		_set_status("Select one visible CompositionExporter, or hide the others.")
		return

	exporter.call("_run_encoder")
	_set_status("Started encoder for %s." % exporter.name)


func _find_current_exporter(root: Node) -> Node:
	if root == null:
		return null

	var selected := EditorInterface.get_selection().get_selected_nodes()
	for node in selected:
		var selected_exporter := _find_ancestor_exporter(node)
		if selected_exporter != null and _is_exporter_visible(selected_exporter):
			return selected_exporter

	var visible_exporters: Array[Node] = []
	_collect_visible_exporters(root, visible_exporters)
	if visible_exporters.size() == 1:
		return visible_exporters[0]

	return null


func _find_ancestor_exporter(node: Node) -> Node:
	var current := node
	while current != null:
		if _is_exporter(current):
			return current
		current = current.get_parent()
	return null


func _collect_visible_exporters(node: Node, exporters: Array[Node]) -> void:
	if node == null:
		return

	if _is_exporter(node) and _is_exporter_visible(node):
		exporters.append(node)

	for child in node.get_children():
		_collect_visible_exporters(child, exporters)


func _find_exporter(node: Node) -> Node:
	if node == null:
		return null
	if _is_exporter(node):
		return node

	for child in node.get_children():
		var found := _find_exporter(child)
		if found != null:
			return found
	return null


func _is_exporter(node: Node) -> bool:
	return node.get_script() and node.has_method("_run_encoder") and node.has_method("render_png_sequence")


func _is_exporter_visible(node: Node) -> bool:
	if node is CanvasItem:
		return node.visible
	return node.process_mode != Node.PROCESS_MODE_DISABLED


func _set_status(message: String) -> void:
	status_label.text = "Status: %s" % message


func _write_export_request(root: Node, exporter: Node) -> bool:
	var file := FileAccess.open(EXPORT_REQUEST_FILE, FileAccess.WRITE)
	if file == null:
		push_error("Cannot create export request: %s" % FileAccess.get_open_error())
		return false

	file.store_line(str(root.get_path_to(exporter)))
	file.store_line(str(Time.get_unix_time_from_system()))
	return true
