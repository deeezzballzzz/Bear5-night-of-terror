extends CanvasLayer

@export var jumpscare: TextureRect

const PORTRAITS = {
	"Bear5": preload("res://Assets/bear5JumpScare.webp"),
	"Mime": preload("res://Assets/tempMime.png"),
	"Puppet": preload("res://Assets/puppetJumpscare.webp"),
	"Sally": preload("res://Assets/SallyJumpscarea.webp"),
	"Racoon": preload("res://Assets/racoonJumpscare.webp"),
	"Phantom Bear5": preload("res://Assets/PhantomBear5Jumpscare.webp"),
	"Crab": preload("res://Assets/Crab Sprite Sheet-1.png (3).png"),
	"Rat": preload("res://Assets/RatNew.webp"),
	"Roach": preload("res://Assets/cockroachNew.webp"),
}

var sting := AudioStreamPlayer.new()

func _ready() -> void:
	hide()
	add_child(sting)
	sting.stream = _make_sting()

func play_jumpscare(cause: String) -> void:
	if not PORTRAITS.has(cause):
		return
	jumpscare.texture = PORTRAITS[cause]
	jumpscare.pivot_offset = jumpscare.size * 0.5
	jumpscare.scale = Vector2.ONE * 0.75
	show()
	sting.play()
	var zoom := create_tween()
	zoom.tween_property(jumpscare, "scale", Vector2.ONE * 1.45, 0.13).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	zoom.tween_property(jumpscare, "scale", Vector2.ONE * 1.65, 0.87)
	var shake := create_tween()
	for i in range(20):
		var offset := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (20 - i)
		shake.tween_property(self, "offset", offset, 0.05)
	await zoom.finished

# A descending distorted tone with a short burst of noise.
func _make_sting() -> AudioStreamWAV:
	var sound := AudioStreamWAV.new()
	sound.mix_rate = 22050
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var samples := PackedByteArray()
	samples.resize(sound.mix_rate * 2)
	var noise := RandomNumberGenerator.new()
	var phase := 0.0
	for i in range(sound.mix_rate):
		var t := float(i) / sound.mix_rate
		phase += TAU * (75.0 + 440.0 * exp(-7.0 * t)) / sound.mix_rate
		var wave := tanh(3.0 * sin(phase) + sin(phase * 3.17))
		var sample := (wave + noise.randf_range(-0.7, 0.7)) * (1.0 - t)
		samples.encode_s16(i * 2, int(sample * 8500))
	sound.data = samples
	return sound
