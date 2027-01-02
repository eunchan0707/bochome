shader_type canvas_item;
render_mode unshaded;

// 11) Lightweight directional + radial screen-space motion blur.
// strength = 0.0 when the player is still, so the standing view and HUD stay razor sharp.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear, repeat_disable;
uniform float strength : hint_range(0.0, 1.0) = 0.0;
uniform vec2 dir = vec2(0.0, 0.0);
uniform float radial = 0.0;
uniform float aspect = 1.777778;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 cam_shift = vec2(dir.x / max(aspect, 0.001), dir.y);
	vec2 shift = (cam_shift * 0.85 + (uv - vec2(0.5)) * radial * 1.6) * strength * 0.028;
	vec3 col = vec3(0.0);
	float wsum = 0.0;
	for (int i = 0; i < 11; i++) {
		float t = (float(i) / 10.0) * 2.0 - 1.0;
		float w = 1.0 - abs(t) * 0.72;
		vec2 suv = clamp(uv + shift * t, vec2(0.0005), vec2(0.9995));
		col += texture(screen_tex, suv).rgb * w;
		wsum += w;
	}
	COLOR = vec4(col / wsum, 1.0);
}
