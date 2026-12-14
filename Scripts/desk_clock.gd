extends Node2D

signal six_am

@export_range(1.0, 600.0) var seconds_per_hour := 60.0

const LED := Color("#ff7954")
const DIM := Color("#542a28")
const DIGITS := [0x3f, 0x06, 0x5b, 0x4f, 0x66, 0x6d, 0x7d, 0x07, 0x7f, 0x6f]
const SEGMENTS := [
	Rect2(1, 0, 3, 1), Rect2(4, 1, 1, 3), Rect2(4, 5, 1, 3),
	Rect2(1, 8, 3, 1), Rect2(0, 5, 1, 3), Rect2(0, 1, 1, 3), Rect2(1, 4, 3, 1)
]

var elapsed := 0.0
var minutes := 0
var colon_on := true

func _process(delta: float) -> void:
	elapsed += delta
	var next := mini(int(elapsed * 60.0 / seconds_per_hour), 6 * 60)
	var blink := fmod(elapsed, 1.0) < 0.5
	if next != minutes or blink != colon_on:
		minutes = next
		colon_on = blink
		queue_redraw()
		if minutes == 6 * 60:
			set_process(false)
			six_am.emit()

func _digit(x: int, value: int) -> void:
	for i in SEGMENTS.size():
		var segment: Rect2 = SEGMENTS[i]
		segment.position += Vector2(x, 3)
		draw_rect(segment, LED if DIGITS[value] & (1 << i) else DIM)

func _draw() -> void:
	var shell := Color("#171820")
	draw_rect(Rect2(1, 14, 41, 2), Color("#08091299"))
	draw_rect(Rect2(1, 0, 38, 15), shell)
	draw_rect(Rect2(0, 1, 40, 13), shell)
	draw_rect(Rect2(1, 0, 38, 1), Color("#657078"))
	draw_rect(Rect2(0, 1, 1, 12), Color("#414953"))
	draw_rect(Rect2(5, -1, 6, 1), Color("#393943"))
	draw_rect(Rect2(13, -1, 4, 1), Color("#393943"))
	draw_rect(Rect2(2, 2, 36, 11), Color("#190f15"))
	draw_rect(Rect2(2, 13, 36, 1), Color("#39343b"))
	var hour := int(minutes / 60.0) % 12
	if hour == 0:
		hour = 12
	if hour >= 10:
		_digit(3, 1)
	_digit(10, hour % 10)
	for y in [5, 9]:
		draw_rect(Rect2(17, y, 1, 1), LED if colon_on else DIM)
	_digit(20, int(minutes % 60 / 10.0))
	_digit(27, minutes % 10)
	# Upper indicator for AM, lower for PM.
	draw_rect(Rect2(34, 4, 2, 2), LED if minutes < 720 else DIM)
	draw_rect(Rect2(34, 9, 2, 2), LED if minutes >= 720 else DIM)
