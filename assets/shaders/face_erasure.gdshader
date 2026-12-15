shader_type canvas_item;

// Organic obsidian ink & synaptic static facial erasure for forgotten Beloved/NPC portraits (ADR-001, ADR-009).
uniform float erasure_amount : hint_range(0.0, 1.0) = 0.0;
uniform float pixel_grid : hint_range(16.0, 128.0) = 48.0;
uniform vec4 void_color : source_color = vec4(0.043, 0.039, 0.063, 1.0);
uniform vec4 static_color : source_color = vec4(0.64, 0.15, 0.18, 1.0);

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 snapped_uv = floor(UV * pixel_grid) / pixel_grid;
	vec4 tex_col = texture(TEXTURE, UV);

	if (erasure_amount <= 0.001 || tex_col.a <= 0.01) {
		COLOR = tex_col;
	} else {
		// Face ellipse centered on head/eyes region while preserving hair silhouette & shoulders
		vec2 face_center = vec2(0.50, 0.42);
		vec2 d = (snapped_uv - face_center) * vec2(1.25, 1.05);
		float dist = length(d);

		float tick = floor(TIME * 6.0);
		float n_static = hash21(snapped_uv * pixel_grid + vec2(tick * 1.7, tick * 0.9));
		float n_edge = hash21(snapped_uv * 24.0 + vec2(3.1, 7.4));

		// Scratch/swirl distortion increases with erasure_amount
		float radius = mix(0.02, 0.30, erasure_amount) + (n_edge - 0.5) * 0.08 * erasure_amount;
		float mask = 1.0 - smoothstep(radius - 0.05, radius + 0.04, dist);

		// Horizontal pixel-locked scratch marks across eyes
		float eye_band = step(abs(snapped_uv.y - 0.39), 0.07 * erasure_amount);
		float scratch = step(0.62, n_static) * eye_band * step(dist, 0.34);

		vec2 jitter_uv = UV + vec2((n_static - 0.5) * 0.04 * erasure_amount * mask, 0.0);
		vec4 distorted_col = texture(TEXTURE, jitter_uv);

		// Blend portrait toward obsidian void ink with crimson synaptic static flecks
		vec4 ink = mix(void_color, static_color, step(0.87, n_static) * 0.65);
		float final_mask = clamp(max(mask, scratch), 0.0, 1.0) * erasure_amount;
		vec3 out_rgb = mix(distorted_col.rgb, ink.rgb, final_mask);
		// Slightly desaturate remaining portrait as memory fades
		float gray = dot(out_rgb, vec3(0.299, 0.587, 0.114));
		out_rgb = mix(out_rgb, vec3(gray), erasure_amount * 0.35);

		COLOR = vec4(out_rgb, tex_col.a);
	}
}
