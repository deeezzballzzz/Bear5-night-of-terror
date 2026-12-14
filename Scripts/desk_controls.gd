extends Control

const INK := Color("#101b20")
const MINT := Color("#9ce4cf")
const PAPER := Color("#e4ede5")
const ROWS := [
	["A / D", "Left / right door"],
	["S", "Turn around"],
	["W / V", "Front / right vent"],
	["F", "Flashlight"],
	["mask", "Mask"],
	["toggle_monitor", "Raise / lower monitor"],
	["Arrows / edges", "Pan the view"],
	["Click", "Camera or vent feed"],
	["Vent node", "Set a snare"],
	["Hold Wind box", "Wind the music box"],
	["Hover", "Track Mr. Mime"],
	["5 digits + Enter", "Submit Hacky's code"],
]

func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	draw_rect(Rect2(Vector2.ZERO, size), MINT, false, 1)
	draw_string(font, Vector2(22, 28), "OFFICE CONTROLS", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, MINT)
	draw_line(Vector2(22, 40), Vector2(size.x - 22, 40), MINT)
	for i in ROWS.size():
		var x := 22 if i < 6 else 368
		var y := 64 + (i % 6) * 25
		var key: String = ROWS[i][0]
		if key in ["mask", "toggle_monitor"]:
			key = InputMap.action_get_events(key)[0].as_text().trim_suffix(" (Physical)")
		draw_string(font, Vector2(x, y), key, HORIZONTAL_ALIGNMENT_LEFT, 127, 15, MINT)
		draw_string(font, Vector2(x + 130, y), ROWS[i][1], HORIZONTAL_ALIGNMENT_LEFT, 194, 15, PAPER)
