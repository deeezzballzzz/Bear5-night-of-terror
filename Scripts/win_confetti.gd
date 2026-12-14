extends Control

const COLORS := [
	preload("res://Assets/confetti-blue.png"),
	preload("res://addons/confetti-gold.png"),
	preload("res://addons/confetti-red.png"),
]
const COUNT := 120

var elapsed := 0.0
var seeds: Array[Vector4] = []

func _ready() -> void:
	for i in COUNT:
		# Horizontal position, starting height, flutter phase and fall speed.
		seeds.append(Vector4(randf(), randf_range(-0.8, 0.3), randf() * TAU, randf_range(0.38, 0.62)))

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()

func _draw() -> void:
	var zoom := minf(size.x / 1152.0, size.y / 648.0)
	for i in seeds.size():
		var piece := seeds[i]
		var y := fposmod(piece.y + elapsed * piece.w + 0.04, 1.1) - 0.04
		var phase := piece.z + elapsed * (2.0 + piece.w * 4.0)
		var x := piece.x + sin(phase) * 0.028
		var spin := phase if i % 2 == 0 else -phase
		var flip := maxf(0.12, absf(cos(phase * 1.6)))
		var scale_factor := zoom * piece.w * 4.0
		# Soften pieces crossing the lettering without interrupting their motion.
		var alpha := 1.0 - 0.72 * (1.0 - smoothstep(0.08, 0.18, absf(y - 0.5))) * (1.0 - smoothstep(0.26, 0.36, absf(x - 0.5)))
		draw_set_transform(Vector2(x, y) * size, spin, Vector2(flip, 1.0) * scale_factor)
		draw_texture(COLORS[i % COLORS.size()], Vector2(-4, -4), Color(1, 1, 1, alpha))
