class_name VictoryScreen extends CanvasLayer

signal retried

const TITLE_SCENE := "res://game/menu/title_screen.tscn"
const GOLD := Color("ffd64a")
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
const TITLE_SIZE := 24
const TITLE_OUTLINE := 6
const SUBTITLE_SIZE := 9
const SUBTITLE_OUTLINE := 3
const BUTTON_FONT_SIZE := 10
const BUTTON_OUTLINE := 3
const HINT_SIZE := 8
const HINT_OUTLINE := 2
const VICTORY_DELAY := 0.4
const FADE_TIME := 0.25

@export var waves: Node

@onready var dim: ColorRect = $Dim
@onready var panel: PanelContainer = %Panel
@onready var title: Label = %Title
@onready var subtitle: Label = %Subtitle
@onready var stats_label: Label = %Stats
@onready var hint: Label = %Hint
@onready var btn_retry: Button = %BtnRetry
@onready var btn_title: Button = %BtnTitle
@onready var btn_quit: Button = %BtnQuit

var _active := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	_setup_styles()

	btn_retry.pressed.connect(Sfx.play.bind("ui_click"))
	btn_retry.pressed.connect(restart)
	btn_title.pressed.connect(Sfx.play.bind("ui_click"))
	btn_title.pressed.connect(go_to_title)
	if btn_quit:
		btn_quit.pressed.connect(Sfx.play.bind("ui_click"))
		btn_quit.pressed.connect(quit_game)

	if not waves:
		var root := get_tree().current_scene
		if root:
			waves = root.get_node_or_null("Waves")
	if waves and is_instance_valid(waves) and waves.has_signal("all_waves_cleared"):
		if not waves.all_waves_cleared.is_connected(_on_victory):
			waves.all_waves_cleared.connect(_on_victory)

func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R:
			get_viewport().set_input_as_handled()
			restart()

func _on_victory() -> void:
	if _active:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player and "hp" in player and player.hp <= 0:
		return
	_active = true
	_update_summary(player)

	var music := get_tree().current_scene.get_node_or_null("Music") if get_tree().current_scene else null
	if music:
		create_tween().tween_property(music, "volume_db", -60.0, VICTORY_DELAY)

	await get_tree().create_timer(VICTORY_DELAY, true, false, true).timeout
	if not is_inside_tree():
		return
	get_tree().paused = true
	show()
	Sfx.play("wave_clear")
	btn_retry.grab_focus()

	dim.modulate.a = 0.0
	panel.modulate.a = 0.0
	panel.pivot_offset = panel.size / 2.0 if panel.size != Vector2.ZERO else Vector2(100, 75)
	panel.scale = Vector2(0.9, 0.9)
	var tw := create_tween().set_parallel()
	tw.tween_property(dim, "modulate:a", 1.0, FADE_TIME)
	tw.tween_property(panel, "modulate:a", 1.0, FADE_TIME)
	tw.tween_property(panel, "scale", Vector2.ONE, FADE_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_summary(player: Node) -> void:
	if not stats_label:
		return
	if player and "scrap" in player and "parts" in player:
		stats_label.text = "Chatarra: %d   |   Piezas: %d" % [player.scrap, player.parts.size()]
		stats_label.show()
	else:
		stats_label.hide()

func restart() -> void:
	_active = false
	retried.emit()
	get_tree().paused = false
	get_tree().reload_current_scene()

func go_to_title() -> void:
	_active = false
	get_tree().paused = false
	get_tree().change_scene_to_file(TITLE_SCENE)

func quit_game() -> void:
	_active = false
	get_tree().paused = false
	get_tree().quit()

func _setup_styles() -> void:
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.1, 0.08, 0.15, 0.95)
	panel_sb.border_color = Color(0.95, 0.72, 0.22, 0.95)
	panel_sb.set_border_width_all(2)
	panel_sb.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", panel_sb)

	title.text = "¡VICTORIA!"
	title.add_theme_font_size_override("font_size", TITLE_SIZE)
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	title.add_theme_constant_override("outline_size", TITLE_OUTLINE)

	if subtitle:
		subtitle.add_theme_font_size_override("font_size", SUBTITLE_SIZE)
		subtitle.add_theme_color_override("font_color", TEXT_COLOR)
		subtitle.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
		subtitle.add_theme_constant_override("outline_size", SUBTITLE_OUTLINE)

	if stats_label:
		stats_label.add_theme_font_size_override("font_size", HINT_SIZE)
		stats_label.add_theme_color_override("font_color", AMBER)
		stats_label.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
		stats_label.add_theme_constant_override("outline_size", HINT_OUTLINE)

	if hint:
		hint.add_theme_font_size_override("font_size", HINT_SIZE)
		hint.add_theme_color_override("font_color", MUTED_COLOR)
		hint.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
		hint.add_theme_constant_override("outline_size", HINT_OUTLINE)

	for btn: Button in [btn_retry, btn_title, btn_quit]:
		if btn:
			_style_button(btn)

func _style_button(btn: Button) -> void:
	btn.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	btn.add_theme_color_override("font_color", TEXT_COLOR)
	btn.add_theme_color_override("font_hover_color", GOLD)
	btn.add_theme_color_override("font_pressed_color", GOLD)
	btn.add_theme_color_override("font_focus_color", GOLD)
	btn.add_theme_color_override("font_outline_color", OUTLINE_COLOR)
	btn.add_theme_constant_override("outline_size", BUTTON_OUTLINE)

	btn.add_theme_stylebox_override("normal", _button_box(BUTTON_BG, BUTTON_BORDER))
	btn.add_theme_stylebox_override("hover", _button_box(BUTTON_HOVER, BUTTON_BORDER))
	btn.add_theme_stylebox_override("pressed", _button_box(BUTTON_PRESSED, GOLD))
	btn.add_theme_stylebox_override("focus", _button_box(BUTTON_HOVER, GOLD))

func _button_box(bg: Color, border: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(BUTTON_BORDER_W)
	s.set_content_margin_all(BUTTON_PAD)
	s.set_corner_radius_all(3)
	return s
