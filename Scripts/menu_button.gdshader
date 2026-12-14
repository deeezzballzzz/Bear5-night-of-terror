shader_type canvas_item;
render_mode unshaded;

uniform bool controls = false;
uniform bool expanded = false;
uniform bool highlighted = false;
uniform bool pressed = false;

void fragment() {
	// Keep the original pixel lettering, replacing only its rectangular border.
	vec2 p = floor(UV * vec2(178.0, 40.0));
	vec2 edge = min(p, vec2(177.0, 39.0) - p);
	float rim = min(min(edge.x, edge.y), (edge.x + edge.y - 5.0) * 0.707);
	if (rim < 0.0) { discard; }
	vec3 accent = pressed ? vec3(1.0, 0.16, 0.12) :
		(controls ? vec3(0.55, 0.79, 1.0) : vec3(1.0, 0.75, 0.34));
	vec3 shade = pressed ? vec3(0.32, 0.035, 0.055) : vec3(0.12, 0.18, 0.33);
	vec3 ink = shade * (1.12 - 0.8 * UV.y);
	if (mod(p.y, 3.0) == 0.0) { ink *= 0.83; }
	if (highlighted) {
		float sweep = fract(TIME * 0.65) * 1.6 - 0.3;
		ink += accent * (0.07 + 0.16 * (1.0 - smoothstep(0.0, 0.16, abs(UV.x + UV.y * 0.08 - sweep))));
	}
	if (rim < 3.0) { ink = vec3(0.025, 0.035, 0.075); }
	if (rim >= 1.0 && rim < 2.0) {
		ink = highlighted || pressed ? accent : vec3(0.36, 0.47, 0.67) * (1.3 - UV.y);
	}
	if (edge.x < 12.0 && rim >= 1.0 && rim < 3.0) { ink = accent; }
	// Sample the glyphs at their native resolution.
	vec2 q = p - vec2(15.0, 2.0);
	if (q.x >= 4.0 && q.x < 156.0 && edge.y >= 6.0) {
		vec4 glyph = texture(TEXTURE, (q + 0.5) * TEXTURE_PIXEL_SIZE);
		vec3 paper = pressed ? accent : vec3(1.0, 0.965, 0.88);
		ink = mix(ink, paper, glyph.r * glyph.a);
	}
	// A pair of pixel stars or folding chevrons.
	vec2 icon = floor(vec2(edge.x - 7.0, p.y - 13.0) / 2.0);
	if (icon.x >= 0.0 && icon.x <= 6.0 && icon.y >= 0.0 && icon.y <= 6.0) {
		float dx = abs(icon.x - 3.0);
		float y = expanded ? 6.0 - icon.y : icon.y;
		bool mark = controls ? (dx <= 2.0 && y + dx >= 4.0 && y + dx <= 5.0) :
			(dx <= floor(y * 0.5) || y == 2.0 || (y == 3.0 && dx <= 2.0));
		if (!controls && y >= 5.0) { mark = dx >= y - 4.0 && dx <= 2.0; }
		if (mark) { ink = accent; }
	}
	COLOR = vec4(ink, 1.0);
}
