extends CanvasLayer

## Plays the opening ORPHEUS transmission with one subtitle line at a time.

const AUDIO_PATH: String = "res://audio/orpheus_intro.mp3"

# Approximate start times in seconds, aligned to the recorded narration.
const SUBTITLE_LINES: Array[String] = [
	"Systems initializing.",
	"Power restoration detected.",
	"Life support critical.",
	"Engineering personnel identification incomplete.",
	"Welcome back, Engineer.",
	"You have been offline for an extended period.",
	"I recommend restoring the ship's essential systems immediately.",
	"And, Engineer... do not attempt to access the command deck.",
	"That area remains restricted."
]

const SUBTITLE_TIMES: Array[float] = [
	0.0, 2.0, 4.3, 6.2, 9.4, 11.2, 14.2, 18.9, 22.1
]

var audio_player: AudioStreamPlayer
var subtitle_panel: PanelContainer
var dialogue_label: Label
var current_subtitle_index: int = -1


func _ready() -> void:
	layer = 20
	_build_subtitles()
	_start_transmission()


func _process(_delta: float) -> void:
	if not is_instance_valid(audio_player) or not audio_player.playing:
		return

	var playback_time := audio_player.get_playback_position()
	var next_index := 0

	for i in range(SUBTITLE_TIMES.size()):
		if playback_time >= SUBTITLE_TIMES[i]:
			next_index = i
		else:
			break

	if next_index != current_subtitle_index:
		current_subtitle_index = next_index
		dialogue_label.text = SUBTITLE_LINES[current_subtitle_index]


func _build_subtitles() -> void:
	subtitle_panel = PanelContainer.new()
	subtitle_panel.name = "OrpheusSubtitlePanel"
	subtitle_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	subtitle_panel.offset_left = 80.0
	subtitle_panel.offset_top = -112.0
	subtitle_panel.offset_right = -80.0
	subtitle_panel.offset_bottom = -24.0

	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.015, 0.035, 0.055, 0.94)
	panel_style.border_color = Color("#36D6F2")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(5)
	panel_style.content_margin_left = 24.0
	panel_style.content_margin_right = 24.0
	panel_style.content_margin_top = 14.0
	panel_style.content_margin_bottom = 14.0
	subtitle_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(subtitle_panel)

	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 6)
	subtitle_panel.add_child(content)

	var speaker := Label.new()
	speaker.text = "ORPHEUS // SHIPBOARD INTELLIGENCE"
	speaker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speaker.add_theme_color_override("font_color", Color("#36D6F2"))
	speaker.add_theme_font_size_override("font_size", 12)
	content.add_child(speaker)

	dialogue_label = Label.new()
	dialogue_label.text = ""
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_color_override("font_color", Color("#E8F0F5"))
	dialogue_label.add_theme_font_size_override("font_size", 18)
	content.add_child(dialogue_label)


func _start_transmission() -> void:
	if not ResourceLoader.exists(AUDIO_PATH):
		push_warning("ORPHEUS intro audio not found: " + AUDIO_PATH)
		subtitle_panel.visible = false
		return

	var audio_stream := load(AUDIO_PATH) as AudioStream
	if audio_stream == null:
		push_warning("ORPHEUS intro audio could not be loaded.")
		subtitle_panel.visible = false
		return

	audio_player = AudioStreamPlayer.new()
	audio_player.name = "OrpheusIntroAudio"
	audio_player.stream = audio_stream
	audio_player.finished.connect(_on_transmission_finished)
	add_child(audio_player)
	audio_player.play()


func _on_transmission_finished() -> void:
	subtitle_panel.visible = false
