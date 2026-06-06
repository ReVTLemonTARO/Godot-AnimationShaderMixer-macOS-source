@tool
class_name CompositionExporter
extends SubViewportContainer

const EXPORT_REQUEST_FILE := "user://animation_shader_mixer_export_request.flag"

@export var output_size := Vector2i(1024, 1024):
	set(value):
		output_size = Vector2i(maxi(value.x, 1), maxi(value.y, 1))
		if is_inside_tree():
			_apply_viewport_settings()
		queue_redraw()

# Kept for compatibility with existing scenes. Export framing now always uses
# the center of output_size so the visible exporter rectangle is authoritative.
@export_storage var capture_center := Vector2(512.0, 512.0)

@export_range(0, 120, 1) var fps := 30:
	set(value):
		fps = maxi(value, 0)
@export var duration_seconds := 2.0
@export var sync_duration_to_png_sequence := true
@export var output_dir := "res://exports/png"
@export var file_prefix := "frame_"
@export var show_editor_guide := true:
	set(value):
		show_editor_guide = value
		if is_inside_tree():
			_apply_viewport_settings()
		queue_redraw()

@export var guide_color := Color(1.0, 0.1, 0.05, 0.95):
	set(value):
		guide_color = value
		if is_inside_tree():
			_apply_viewport_settings()
		queue_redraw()

@export_range(1.0, 16.0, 1.0) var guide_width := 4.0:
	set(value):
		guide_width = value
		if is_inside_tree():
			_apply_viewport_settings()
		queue_redraw()

@export var auto_export_on_play := false
@export var run_ffmpeg_after_render := true
@export var ffmpeg_output_dir := "res://exports/encoded"
@export var gif_max_mb := 8.0
@export_range(0.25, 1.0, 0.125) var gif_min_scale_before_fps := 0.75
@export_range(1, 30, 1) var gif_min_fps := 8
@export_range(0, 60, 1) var gif_fixed_fps := 0
@export var ffmpeg_path := "ffmpeg"
@export var python_path := "python3"

var viewport: SubViewport
var stage: Node2D
var export_camera: Camera2D
var guide_overlay: Panel


func _ready() -> void:
	_ensure_children()
	_apply_viewport_settings()
	if not Engine.is_editor_hint() and (auto_export_on_play or _consume_export_request()):
		call_deferred("render_png_sequence")


func _draw() -> void:
	if not Engine.is_editor_hint() or not show_editor_guide:
		return

	var rect := Rect2(Vector2.ZERO, Vector2(output_size))
	draw_rect(rect, Color(0.0, 0.0, 0.0, 0.2), false, guide_width + 2.0)
	draw_rect(rect, guide_color, false, guide_width)


func render_png_sequence() -> void:
	if Engine.is_editor_hint():
		push_warning("PNG rendering is intended for play mode. Use the dock button to run the export scene.")
		return

	await _render_png_sequence_runtime()


func _render_png_sequence_runtime() -> void:
	_ensure_children()
	_apply_viewport_settings()
	await RenderingServer.frame_post_draw
	_prepare_dir(output_dir)

	var export_fps := _resolve_export_fps()
	var frame_count := _get_export_frame_count(export_fps)
	var synced_duration := float(frame_count) / float(export_fps)
	var reported_image_resize := false
	print("Animation Shader Mixer export: %d frames at %d fps (%.3f seconds)" % [frame_count, export_fps, synced_duration])
	for frame in frame_count:
		var seconds := float(frame) / float(export_fps)
		_set_export_time(stage, seconds, synced_duration, frame, frame_count)

		viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
		await RenderingServer.frame_post_draw

		var image := viewport.get_texture().get_image()
		if not reported_image_resize and image.get_size() != output_size:
			print("Animation Shader Mixer export: viewport returned %s, saving cropped %s" % [str(image.get_size()), str(output_size)])
			reported_image_resize = true
		image = _normalize_output_image(image)
		var path := output_dir.path_join("%s%05d.png" % [file_prefix, frame])
		var error := image.save_png(ProjectSettings.globalize_path(path))
		if error != OK:
			push_error("Failed to save PNG frame %s: %s" % [path, error])
			get_tree().quit(1)
			return

	if run_ffmpeg_after_render:
		_run_encoder()

	get_tree().quit()


func _ensure_children() -> void:
	viewport = get_node_or_null("Viewport")
	if viewport == null:
		viewport = SubViewport.new()
		viewport.name = "Viewport"
		add_child(viewport)
		viewport.owner = owner

	stage = viewport.get_node_or_null("Stage")
	if stage == null:
		stage = Node2D.new()
		stage.name = "Stage"
		viewport.add_child(stage)
		stage.owner = owner

	export_camera = viewport.get_node_or_null("ExportCamera2D")
	if export_camera == null:
		export_camera = Camera2D.new()
		export_camera.name = "ExportCamera2D"
		viewport.add_child(export_camera)
		export_camera.owner = owner

	guide_overlay = get_node_or_null("EditorGuide")
	if guide_overlay == null:
		guide_overlay = Panel.new()
		guide_overlay.name = "EditorGuide"
		guide_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(guide_overlay)

	move_child(guide_overlay, get_child_count() - 1)


func _apply_viewport_settings() -> void:
	_ensure_children()
	stretch = false
	viewport.size = output_size
	viewport.transparent_bg = true
	viewport.disable_3d = true
	viewport.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stretch = true
	custom_minimum_size = output_size
	size = Vector2(output_size)

	if export_camera:
		export_camera.enabled = true
		export_camera.make_current()
		export_camera.position = Vector2(output_size) * 0.5
		export_camera.zoom = Vector2.ONE
		export_camera.offset = Vector2.ZERO

	if guide_overlay:
		guide_overlay.visible = Engine.is_editor_hint() and show_editor_guide
		guide_overlay.position = Vector2.ZERO
		guide_overlay.size = output_size
		var style := StyleBoxFlat.new()
		style.bg_color = Color.TRANSPARENT
		style.border_color = guide_color
		style.set_border_width_all(int(guide_width))
		guide_overlay.add_theme_stylebox_override("panel", style)


func _normalize_output_image(image: Image) -> Image:
	if image.get_size() == output_size:
		return image

	var cropped := Image.create_empty(output_size.x, output_size.y, false, image.get_format())
	cropped.fill(Color.TRANSPARENT)

	var source_size := image.get_size()
	var source_rect := Rect2i(
		Vector2i(
			maxi(int((source_size.x - output_size.x) * 0.5), 0),
			maxi(int((source_size.y - output_size.y) * 0.5), 0)
		),
		Vector2i(
			mini(output_size.x, source_size.x),
			mini(output_size.y, source_size.y)
		)
	)
	var destination := Vector2i(
		maxi(int((output_size.x - source_rect.size.x) * 0.5), 0),
		maxi(int((output_size.y - source_rect.size.y) * 0.5), 0)
	)
	cropped.blit_rect(image, source_rect, destination)
	return cropped


func _resolve_export_fps() -> int:
	if fps > 0:
		return fps

	var sequence_player := _find_primary_sequence_player(stage)
	if sequence_player != null and sequence_player.get("fps") != null:
		return maxi(int(round(float(sequence_player.get("fps")))), 1)

	return 30


func _get_export_frame_count(export_fps: int) -> int:
	if sync_duration_to_png_sequence:
		var sequence_player := _find_primary_sequence_player(stage)
		if sequence_player and sequence_player.has_method("get_frame_count"):
			var count := int(sequence_player.call("get_frame_count"))
			if count > 0:
				duration_seconds = float(count) / float(export_fps)
				return count

	return maxi(int(ceil(duration_seconds * float(export_fps))), 1)


func _find_primary_sequence_player(node: Node) -> Node:
	if node == null:
		return null

	if node.has_method("get_frame_count") and node.has_method("set_time"):
		return node

	for child in node.get_children():
		var found := _find_primary_sequence_player(child)
		if found:
			return found
	return null


func _set_export_time(node: Node, seconds: float, loop_duration: float, frame: int, frame_count: int) -> void:
	if node.has_method("set_export_time"):
		node.call("set_export_time", seconds, loop_duration, frame, frame_count)
	elif node.has_method("set_time"):
		node.call("set_time", seconds)

	for child in node.get_children():
		_set_export_time(child, seconds, loop_duration, frame, frame_count)


func _prepare_dir(path: String) -> void:
	var absolute := ProjectSettings.globalize_path(path)
	DirAccess.make_dir_recursive_absolute(absolute)

	var dir := DirAccess.open(absolute)
	if dir == null:
		push_error("Cannot open output directory: %s" % absolute)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir() and file_name.begins_with(file_prefix) and file_name.get_extension().to_lower() == "png":
			dir.remove(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()


func _run_encoder() -> void:
	_ensure_children()
	_prepare_dir(ffmpeg_output_dir)
	var export_fps := _resolve_export_fps()

	var script_path := ProjectSettings.globalize_path("res://tools/encode_outputs.py")
	var args := [
		script_path,
		"--input-dir", ProjectSettings.globalize_path(output_dir),
		"--prefix", file_prefix,
		"--fps", str(export_fps),
		"--output-dir", ProjectSettings.globalize_path(ffmpeg_output_dir),
		"--max-gif-mb", str(gif_max_mb),
		"--gif-min-scale-before-fps", str(gif_min_scale_before_fps),
		"--gif-min-fps", str(gif_min_fps),
		"--gif-fixed-fps", str(gif_fixed_fps),
		"--ffmpeg", ffmpeg_path,
	]
	var output: Array = []
	var code := OS.execute(python_path, args, output, true)
	for line in output:
		print(line)
	if code != 0:
		push_error("Encoder failed with exit code %d" % code)


func _consume_export_request() -> bool:
	if not FileAccess.file_exists(EXPORT_REQUEST_FILE):
		return false

	var file := FileAccess.open(EXPORT_REQUEST_FILE, FileAccess.READ)
	if file == null:
		return false

	var requested_path := file.get_line().strip_edges()
	if not requested_path.is_empty():
		var root := get_tree().current_scene
		if root != null and str(root.get_path_to(self)) != requested_path:
			return false

	var absolute := ProjectSettings.globalize_path(EXPORT_REQUEST_FILE)
	DirAccess.remove_absolute(absolute)
	return true
