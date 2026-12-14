shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 1.0;
uniform vec4 mask_color : source_color = vec4(0.04, 0.04, 0.06, 0.94);
uniform vec2 left_eye_uv = vec2(0.36, 0.48);
uniform vec2 right_eye_uv = vec2(0.64, 0.48);
uniform vec2 eye_radius = vec2(1.0, 1.0);



void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	if (progress <= 0.001){
		discard;
	}
	
	vec2 uv = UV + vec2(0.0, (1.0 - progress) * 1.1);
	
	vec2 d_left = (uv - left_eye_uv)/ eye_radius;
	vec2 d_right = (uv - right_eye_uv)/eye_radius;
	
	float hole_left = smoothstep(0.85, 1.05, length(d_left));
	float hole_right = smoothstep(0.85, 1.05, length(d_right));
	
	float mask_alpha = min(hole_left, hole_right) * mask_color.a;
	COLOR = vec4(mask_color.rgb, mask_alpha);
}

//void light() {
//	// Called for every pixel for every light affecting the CanvasItem.
//	// Uncomment to replace the default light processing function with this one.
//}
