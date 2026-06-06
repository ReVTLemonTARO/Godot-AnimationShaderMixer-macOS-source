@tool
class_name PngSequencePlayer2D
extends Sprite2D

@export_dir var sequence_dir := "":
	set(value):
		sequence_dir = value
		_reload_frames()

@export_file("*.gif") var gif_path := ""
@export var generated_sequence_dir := "res://inputs/generated"
@export var ffmpeg_path := "ffmpeg"
@export var fps := 30.0:
	set(value):
		fps = maxf(value, 0.001)

@export var autoplay := true
@export var loop := true
@export var frame_offset := 0
@export var centered_on_frame := true:
	set(value):
		centered_on_frame = value
		centered = value

var frames: Array[Texture2D] = []
var elapsed := 0.0
var export_locked_until_msec := 0


func _ready() -> void:
	centered = centered_on_frame
	_reload_frames()
	set_process(true)


func extract_gif_to_sequence() -> void:
	if gif_path.is_empty():
		push_warning("gif_path is empty.")
		return

	var gif_absolute := ProjectSettings.globalize_path(gif_path)
	var base_name := gif_path.get_file().get_basename()
	var output_dir := generated_sequence_dir.path_join(base_name)
	var output_absolute := ProjectSettings.globalize_path(output_dir)
	DirAccess.make_dir_recursive_absolute(output_absolute)

	var output_pattern := output_absolute.path_join("frame_%05d.png")
	var output: Array = []
	var code := OS.execute(ffmpeg_path, ["-y", "-i", gif_absolute, output_pattern], output, true)
	for line in output:
		print(line)
	if code != 0:
		push_error("GIF extraction failed with exit code %d" % code)
		return

	sequence_dir = output_dir
	_reload_frames()


func _process(delta: float) -> void:
	if Time.get_ticks_msec() < export_locked_until_msec:
		return
	if not autoplay or frames.is_empty():
		return

	elapsed += delta
	set_time(elapsed)


func set_time(seconds: float) -> void:
	if frames.is_empty():
		texture = null
		return

	var frame_index := int(floor(seconds * fps)) + frame_offset
	_set_frame_index(frame_index)


func set_export_time(seconds: float, _loop_duration: float, frame: int, _frame_count: int) -> void:
	export_locked_until_msec = Time.get_ticks_msec() + 250
	elapsed = seconds
	_set_frame_index(frame + frame_offset)


func _set_frame_index(frame_index: int) -> void:
	if frames.is_empty():
		texture = null
		return

	if loop:
		frame_index = posmod(frame_index, frames.size())
	else:
		frame_index = clampi(frame_index, 0, frames.size() - 1)

	texture = frames[frame_index]


func get_duration() -> float:
	if frames.is_empty():
		return 0.0
	return float(frames.size()) / fps


func get_frame_count() -> int:
	return frames.size()


func _reload_frames() -> void:
	frames.clear()
	texture = null

	if sequence_dir.is_empty():
		return

	var dir := DirAccess.open(sequence_dir)
	if dir == null:
		push_warning("Cannot open PNG sequence directory: %s" % sequence_dir)
		return

	var names: PackedStringArray = []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while not file_name.is_empty():
		if not dir.current_is_dir() and file_name.get_extension().to_lower() == "png":
			names.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()

	names.sort()
	for name in names:
		var full_path := sequence_dir.path_join(name)
		if full_path.begins_with("res://"):
			var loaded_texture := load(full_path) as Texture2D
			if loaded_texture:
				frames.append(loaded_texture)
				continue

		var image := Image.load_from_file(full_path)
		if image == null:
			push_warning("Cannot load PNG frame: %s" % full_path)
			continue
		frames.append(ImageTexture.create_from_image(image))

	if not frames.is_empty():
		texture = frames[0]
