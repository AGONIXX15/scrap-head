class_name TitleScreen extends Control

const ARENA_SCENE := "res://game/level/main.tscn"
const MUSIC_SILENT_DB := -60.0
const FADE_IN_TIME := 0.35
const FADE_OUT_TIME := 0.3
const LOGO_BOB_AMP := 3.0
const LOGO_BOB_SPEED := 2.0
const PARALLAX_FAR_SPEED := 4.0
const PARALLAX_MID_SPEED := 9.0
const PARALLAX_FRONT_SPEED := 16.0

const AMBER := Color("ffb02e")
const OUTLINE_COLOR := Color("1a1030")
const TEXT_COLOR := Color("dce0ea")
const MUTED_COLOR := Color("a0a6b8")
const BUTTON_BG := Color("3b3a4c")
const BUTTON_HOVER := Color("6e2f1c")
const BUTTON_PRESSED := Color("23202e")
const BUTTON_BORDER := Color("ff7a1a")
const BUTTON_BORDER_W := 2
const BUTTON_PAD := 6
const BUTTON_FONT_SIZE := 11
const BUTTON_OUTLINE := 3
const HINT_SIZE := 8
const HINT_OUTLINE := 2

@onready var logo: TextureRect = %Logo
@onready var subtitle: Label = %Subtitle
@onready var buttons_box: Control = $Buttons
@onready var btn_play: Button = %BtnPlay
@onready var btn_quit: Button = %BtnQuit
@onready var hint: Label = %Hint
@onready var fade: ColorRect = $Fade
@onready var music: AudioStreamPlayer = $Music
@onready var bg_far: TextureRect = $Backdrop/Far
@onready var bg_mid: TextureRect = $Backdrop/Mid
@onready var bg_front: TextureRect = $Backdrop/Front

var _starting := false
var _time := 0.0
var _logo_base_y := 0.0
var _level_panel: PanelContainer
var _level_desc: Label
var _level_buttons: Array[Button] = []

func _ready() -> void:
	get_tree().paused = false
	_setup_styles()
	_build_level_selector()
	_logo_base_y = logo.position.y

	btn_play.pressed.connect(_on_play_pressed)
	btn_quit.pressed.connect(_on_quit_pressed)
	btn_play.grab_focus()

	fade.modulate.a = 1.0
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	create_tween().tween_property(fade, "modulate:a", 0.0, FADE_IN_TIME)

func _unhandled_input(event: InputEvent) -> void:
	if _level_panel and _level_panel.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close_level_selector()

func _process(delta: float) -> void:
	_time += delta
	logo.position.y = _logo_base_y + sin(_time * LOGO_BOB_SPEED) * LOGO_BOB_AMP
	_drift(bg_far, PARALLAX_FAR_SPEED, 180.0)
	_drift(bg_mid, PARALLAX_MID_SPEED, 400.0)
	_drift(bg_front, PARALLAX_FRONT_SPEED, 660.0)

func _drift(layer: TextureRect, speed: float, span: float) -> void:
	if layer and span > 0.0:
		var t := (sin(_time * speed / span) + 1.0) * 0.5
		layer.position.x = -t * span

func _on_play_pressed() -> void:
	if _starting:
		return
	Sfx.play("ui_click")
	_open_level_selector()

func _open_level_selector() -> void:
	buttons_box.hide()
	_level_panel.show()
	var idx := clampi(LevelConfig.current_level, 0, _level_buttons.size() - 1)
	if not _level_buttons.is_empty():
		_level_buttons[idx].grab_focus()
		_update_level_desc(idx)

func _close_level_selector() -> void:
	if _starting:
		return
	Sfx.play("ui_click")
	_level_panel.hide()
	buttons_box.show()
	btn_play.grab_focus()

func _start_level(level: int) -> void:
	if _starting:
		return
	_starting = true
	LevelConfig.set_level(level)
	Sfx.play("ui_click")
	for b in _level_buttons:
		b.disabled = true
	btn_play.disabled = true
	btn_quit.disabled = true
	if music and music.playing:
		create_tween().tween_property(music, "volume_db", MUSIC_SILENT_DB, FADE_OUT_TIME)
	var tw := create_tween()
	tw.tween_property(fade, "modulate:a", 1.0, FADE_OUT_TIME)
	tw.tween_callback(_load_arena)

func _build_level_selector() -> void:
	_level_panel = PanelContainer.new()
	_level_panel.name = "LevelSelector"
	_level_panel.visible = false
	_level_panel.anchor_left = 0.5
	_level_panel.anchor_right = 0.5
	_level_panel.anchor_top = 1.0
	_level_panel.anchor_bottom = 1.0
	_level_panel.offset_left = -165.0
	_level_panel.offset_right = 165.0
	_level_panel.offset_top = -205.0
	_level_panel.offset_bottom = -42.0
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.07, 0.13, 0.92)
	sb.border_color = BUTTON_BORDER
	sb.set_border_width_all(BUTTON_BORDER_W)
	sb.set_content_margin_all(10)
	sb.set_corner_radius_all(4)
	_level_panel.add_theme_stylebox_override("panel", sb)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_level_panel.add_child(vbox)

	var heading := Label.new()
	heading.text = "SELECCIONA NIVEL"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 11)
	heading.add_theme_color_override("font_color", AMBER)
	heading.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	heading.add_theme_constant_override("outline_size", 3)
	vbox.add_child(heading)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 6)
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_child(hbox)

	for lvl in [LevelConfig.Level.EASY, LevelConfig.Level.NORMAL, LevelConfig.Level.HARD]:
		var data: Dictionary = LevelConfig.LEVELS[lvl]
		var btn := Button.new()
		btn.text = data.short
		btn.custom_minimum_size = Vector2(92, 30)
		_style_button(btn)
		btn.pressed.connect(_start_level.bind(lvl))
		btn.mouse_entered.connect(_update_level_desc.bind(lvl))
		btn.focus_entered.connect(_update_level_desc.bind(lvl))
		hbox.add_child(btn)
		_level_buttons.append(btn)

	_level_desc = Label.new()
	_level_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_level_desc.custom_minimum_size = Vector2(290, 28)
	_level_desc.add_theme_font_size_override("font_size", 8)
	_level_desc.add_theme_color_override("font_color", TEXT_COLOR)
	_level_desc.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	_level_desc.add_theme_constant_override("outline_size", 2)
	vbox.add_child(_level_desc)

	var btn_back := Button.new()
	btn_back.text = "Volver"
	btn_back.custom_minimum_size = Vector2(110, 26)
	btn_back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_style_button(btn_back)
	btn_back.pressed.connect(_close_level_selector)
	vbox.add_child(btn_back)

	add_child(_level_panel)
	move_child(_level_panel, fade.get_index())
	_update_level_desc(LevelConfig.current_level)

func _update_level_desc(level: int) -> void:
	if _level_desc:
		var data: Dictionary = LevelConfig.LEVELS.get(level, LevelConfig.LEVELS[LevelConfig.Level.HARD])
		_level_desc.text = "%s: %s" % [data.name, data.desc]

func _load_arena() -> void:
	get_tree().change_scene_to_file(ARENA_SCENE)

func _on_quit_pressed() -> void:
	if _starting:
		return
	Sfx.play("ui_click")
	get_tree().quit()

func _setup_styles() -> void:
	if subtitle:
		subtitle.add_theme_font_size_override("font_size", 9)
		subtitle.add_theme_color_override("font_color", AMBER)
		subtitle.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
		subtitle.add_theme_constant_override("outline_size", 3)

	if hint:
		hint.add_theme_font_size_override("font_size", HINT_SIZE)
		hint.add_theme_color_override("font_color", MUTED_COLOR)
		hint.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
		hint.add_theme_constant_override("outline_size", HINT_OUTLINE)

	for btn: Button in [btn_play, btn_quit]:
		_style_button(btn)

func _style_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	btn.add_theme_color_override("font_color", TEXT_COLOR)
	btn.add_theme_color_override("font_hover_color", AMBER)
	btn.add_theme_color_override("font_pressed_color", AMBER)
	btn.add_theme_color_override("font_focus_color", AMBER)
	btn.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	btn.add_theme_constant_override("outline_size", BUTTON_OUTLINE)

	btn.add_theme_stylebox_override("normal", _button_box(BUTTON_BG, BUTTON_BORDER))
	btn.add_theme_stylebox_override("hover", _button_box(BUTTON_HOVER, BUTTON_BORDER))
	btn.add_theme_stylebox_override("pressed", _button_box(BUTTON_PRESSED, AMBER))
	btn.add_theme_stylebox_override("focus", _button_box(BUTTON_HOVER, AMBER))

func _button_box(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(BUTTON_BORDER_W)
	s.set_content_margin_all(BUTTON_PAD)
	s.set_corner_radius_all(3)
	return s
