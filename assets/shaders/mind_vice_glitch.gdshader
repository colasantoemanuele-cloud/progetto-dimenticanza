shader_type canvas_item;

// Screen-space Mind Vice distortion: gothic vignette, film grain, pixel-snapped chromatic aberration & micro-tearing (ADR-013, ADR-016).
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float intensity : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.42;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = vec2(1.0 / 640.0, 1.0 / 360.0);

	// Subtle horizontal micro-tear when intensity > 0.25 (Cracked/Fractured/Collapse)
	float tick = floor(TIME * 10.0);
	float band = floor(uv.y * 45.0);
	float band_rand = hash12(vec2(band, tick));
	float tear = step(0.92 - intensity * 0.18, band_rand) * (band_rand - 0.5) * 6.0 * intensity * px.x;
	vec2 sample_uv = vec2(clamp(uv.x + tear, 0.0, 1.0), uv.y);

	// Pixel-snapped chromatic aberration
	float ca_px = floor(intensity * 3.0 + 0.5) * px.x;
	float r = texture(screen_texture, vec2(clamp(sample_uv.x + ca_px, 0.0, 1.0), sample_uv.y)).r;
	float g = texture(screen_texture, sample_uv).g;
	float b = texture(screen_texture, vec2(clamp(sample_uv.x - ca_px, 0.0, 1.0), sample_uv.y)).b;
	vec3 col = vec3(r, g, b);

	// Subtle organic film grain
	float grain = (hash12(floor(uv * vec2(640.0, 360.0)) + vec2(tick, tick * 1.3)) - 0.5) * (0.04 + 0.08 * intensity);
	col += vec3(grain);

	// Pulsing gothic obsidian/crimson vignette
	vec2 centered = (uv - vec2(0.5)) * vec2(1.2, 1.0);
	float pulse = 0.5 + 0.5 * sin(TIME * (2.0 + intensity * 4.0));
	float vig = smoothstep(0.32, 0.88, length(centered));
	vec3 vig_tint = mix(vec3(0.03, 0.02, 0.05), vec3(0.24, 0.03, 0.07), intensity * (0.5 + 0.5 * pulse));
	col = mix(col, vig_tint, vig * (vignette_strength + intensity * 0.35));

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}
