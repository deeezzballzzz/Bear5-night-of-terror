extends CenterContainer

const ICONS = {
	"Bear 5": ["Assets/icon1.webp", "Assets/Bear5_icon_selected.png"],
	"Phantom Bear": ["Assets/icon2.webp", "Assets/Phantom_Bear5_icon_selected.png"],
	"Racoon": ["Assets/icon3.webp", "Assets/Bandit_icon_selected.png"],
	"Sally": ["Assets/icon8.webp", "Assets/Tinker_icon_selected.png"],
	"Puppet": ["Assets/icon4.webp", "Assets/Lullaby_icon_selected.png"],
	"Crab": ["Assets/icon5.webp", "Assets/Crab_icon_selected.png"],
	"Mime": ["Assets/tempMime.png"],
	"Rat": ["Assets/icon6.webp", "Assets/Rat_icon_selected.png"],
	"Cockroach": ["Assets/icon7.webp", "Assets/Cockroach_icon_selected.png"],
	"Jester": ["Assets/icon10.webp", "Assets/Jester_icon_selected.png"],
	"Hacky": ["Assets/icon9.webp", "Assets/Hacky_icon_selected.png"],
}

const DESCRIPTIONS = {
	"Jester": "Jester is just a distraction. He occasionally flashes on your screen to distract you. He can't kill you.",
	"Bear 5": "Bear5, the main man, starts in Parts and Service and never backtracks. He ignores your left door. Keep his camera selected to stall him, even with the cameras closed.",
	"Rat": "Rat ignores the front vent door. Only the vent snares can stop him.",
	"Cockroach": "Cockroach attacks through either vent. Close the matching vent door to stop him.",
	"Puppet": "Wind the music box to keep Puppet inactive.",
	"Phantom Bear": "Phantom Bear5 sometimes appears when you lower the cameras. Turn on your flashlight to make him disappear.",
	"Mime": "When Mr. Mime appears, keep tracking him until he disappears. He’ll kill you if his timer runs out first.",
	"Racoon": "Racoon picks a random door and makes a sound just before he appears. Listen for the cue and shut that door.",
	"Sally": "Track Sally on the cameras. You have very little time to close the door on him.",
	"Crab": "Crab occasionally walks across your screen. Put on the mask before he reaches the right side.",
	"Hacky": "Hacky won’t kill you, but he blocks your cameras. Turn around and enter the code that appears behind you to regain access.",
}
@onready var click = $ClickStfx
@onready var grid := $Menu/Grid
@onready var description: Label = $Menu/Description
@onready var start := $Menu/Actions/Start
var buttons := {}
var loading := false
var full_cast := Button.new()


@export var bus_name: StringName = &"STFX"
@export var pool_size = 6

var stfx_pool: Array[AudioStreamPlayer2D] = []
var pool_index = 0

func _ready() -> void:
	$Menu/Actions/Back.pressed.connect(click_play)
	start.pressed.connect(click_play)
	
	
	for id in ICONS:
		var tile := VBoxContainer.new()
		tile.add_theme_constant_override("separation", 0)
		grid.add_child(tile)
		var button := TextureButton.new()
		tile.add_child(button)
		button.custom_minimum_size = Vector2(168, 168)
		button.toggle_mode = true
		button.ignore_texture_size = true
		button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(click_play)
		var paths: Array = ICONS[id]
		button.texture_normal = load("res://" + paths[0])
		if paths.size() == 2:
			button.texture_pressed = load("res://" + paths[1])
		var caption := Label.new()
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tile.add_child(caption)
		buttons[id] = button
		if paths.size() < 2:
			var portrait := TextureRect.new()
			portrait.texture = button.texture_normal
			button.texture_normal = null
			portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
			button.add_child(portrait)
			portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			portrait.offset_left = 12
			portrait.offset_top = 12
			portrait.offset_right = -12
			portrait.offset_bottom = -12
			button.draw.connect(_draw_frame.bind(button, button))
		else:
			button.focus_entered.connect(button.queue_redraw)
			button.draw.connect(_draw_focus.bind(button))
		button.toggled.connect(_refresh.unbind(1))
		button.pressed.connect(_show_description.bind(id))
		button.mouse_entered.connect(_show_description.bind(id))
		button.focus_entered.connect(_show_description.bind(id))
	full_cast.text = "CRANK IT\nTO ELEVEN!\n[Select all]"
	full_cast.add_theme_font_size_override("font_size", 20)
	full_cast.add_theme_color_override("font_color", Color("f3c447"))
	full_cast.pressed.connect(_select_all)
	full_cast.custom_minimum_size = Vector2(168, 168)
	full_cast.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	grid.add_child(full_cast)
	for action: Button in [full_cast, start, $Menu/Actions/Back]:
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			action.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		action.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		action.add_theme_font_size_override("font_size", 20)
		action.add_theme_color_override("font_hover_color", Color("fff29b"))
		action.add_theme_color_override("font_disabled_color", Color("bcbccc"))
		var frame := Control.new()
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.show_behind_parent = true
		action.add_child(frame)
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.draw.connect(_draw_frame.bind(action, frame))
		action.draw.connect(frame.queue_redraw)
	start.pressed.connect(_start)
	$Menu/Actions/Back.pressed.connect(_back)
	_refresh()
	for i in range(pool_size):
		var p := AudioStreamPlayer2D.new()
		p.stream = click.stream
		p.bus = bus_name
		add_child(p)
		stfx_pool.append(p)

func _show_description(id: String) -> void:
	description.text = DESCRIPTIONS.get(id, id)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color.BLACK)

func _draw_focus(button: TextureButton) -> void:
	if (button.has_focus() or button.is_hovered()) and not button.button_pressed:
		button.draw_rect(Rect2(Vector2.ZERO, button.size).grow(-2), Color("fff29b"), false, 3)

func _draw_frame(button: BaseButton, surface: Control) -> void:
	var active := not button.disabled and (button.button_pressed or button.is_hovered() or button.has_focus())
	var edge := Color("301800") if active else Color("0a0912")
	var light := Color("fff29b") if active else Color("9696a3")
	var mid := Color("f3c447") if active else Color("60626d")
	var dark := Color("ad7013") if active else Color("343641")
	var p := 4 if button.size.y > 60 else 3
	var rect := Rect2(Vector2.ZERO, button.size)
	surface.draw_rect(rect, edge)
	rect = rect.grow(-p)
	surface.draw_rect(rect, dark)
	surface.draw_rect(Rect2(rect.position, rect.size - Vector2(p, p)), light)
	surface.draw_rect(rect.grow(-p), mid)
	surface.draw_rect(rect.grow(-2 * p), Color("281e0b") if active else Color("100e19"))
	for x in [p, button.size.x - 2 * p]:
		for y in [p, button.size.y - 2 * p]:
			surface.draw_rect(Rect2(x, y, p, p), light)
			surface.draw_rect(Rect2(x + (p if x == p else -p), y, p, p), dark)

func _select_all() -> void:
	for button in buttons.values():
		button.set_pressed_no_signal(true)
	_refresh()

func _refresh() -> void:
	var count := 0
	for id in buttons:
		var button: TextureButton = buttons[id]
		var caption: Label = button.get_parent().get_child(1)
		caption.text = ("[x] " if button.button_pressed else "") + id
		caption.modulate = Color("f3c447") if button.button_pressed else Color.WHITE
		if button.button_pressed:
			count += 1
	start.disabled = count == 0
	$Menu/Actions/Count.text = "%d / %d selected" % [count, buttons.size()]


func click_play() -> void:
	if stfx_pool.is_empty():
		return
	var player :=find_available_player()
	player.play()

func find_available_player() -> AudioStreamPlayer2D:
	for p in stfx_pool:
		if not p.playing:
			return p
	var fallback := stfx_pool[pool_index]
	pool_index = (pool_index + 1) % stfx_pool.size()
	return fallback


func _start() -> void:
	if loading or start.disabled:
		return
	loading = true
	SceneLoader.lineup.clear()
	for id in buttons:
		if buttons[id].button_pressed:
			SceneLoader.lineup.append(id)
	SceneLoader.load_scene("res://Scenes/main_game.tscn")

func _back() -> void:
	if not loading:
		loading = true
		SceneLoader.load_scene("res://Scenes/main_menu.tscn")
