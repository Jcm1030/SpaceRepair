extends CanvasLayer

## Plays the opening ORPHEUS transmission and displays its subtitles.
## This controller is kept separate from the player controller.

const AUDIO_PATH: String = "res://audio/orpheus_intro.mp3"
const INTRO_DIALOGUE: String = "Systems initializing.\nPower restoration detected.\nLife support critical.\nEngineering personnel identification incomplete.\nWelcome back, Engineer.\nYou have been offline for an extended period.\nI recommend restoring the ship's essential systems immediately.\nAnd, Engineer... do not attempt to access the command deck.\nThat area remains restricted."

var audio_player: AudioStreamPlayer
var subtitle_panel: PanelContainer


func _ready() -> void:
	layer = 20
	_build_subtitles()
	_start_transmission()


func _build_subtitles() -> void:
	subtitle_panel = PanelContainer.new()
	subtitle_panel.name = "OrpheusSubtitlePanel"
	subtitle_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	subtitle_panel.offset_left = 80.0
	subtitle_panel.offset_top = -150.0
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
	speaker.add_theme_color_override("font_color", Color("#36D6F2"))
	speaker.add_theme_font_size_override("font_size", 12)
	content.add_child(speaker)

	var dialogue := Label.new()
	dialogue.text = INTRO_DIALOGUE
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.add_theme_color_override("font_color", Color("#E8F0F5"))
	dialogue.add_theme_font_size_override("font_size", 16)
	content.add_child(dialogue)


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
