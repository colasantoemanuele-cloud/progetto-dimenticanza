shader_type canvas_item;

// Slow drifting cathedral miasma / mycopathy fog overlay for Sector 1 corridors (ADR-016).
uniform float opacity : hint_range(0.0, 0.6) = 0.16;
uniform vec2 drift_speed = vec2(0.018, -0.007);
uniform vec4 fog_color : source_color = vec4(0.18, 0.34, 0.28, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	vec2 p = floor(UV * vec2(320.0, 180.0)) / vec2(320.0, 180.0);
	float n1 = value_noise(p * 4.5 + TIME * drift_speed * 6.0);
	float n2 = value_noise(p * 9.0 - TIME * drift_speed * 4.0);
	float cloud = smoothstep(0.35, 0.82, n1 * 0.65 + n2 * 0.35);
	COLOR = vec4(fog_color.rgb, cloud * opacity);
}
