shader_type canvas_item;

uniform float density : hint_range(0.0, 1.0) = 0.5;
uniform float speed : hint_range(0.0, 5.0) = 2.2;
uniform vec4 tint : source_color = vec4(0.55, 0.75, 1.0, 0.35);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV * vec2(18.0, 11.0);
	vec2 cell = floor(uv);
	float r = hash(cell);
	float active = step(1.0 - density, r);
	float phase = fract(cell.x * 0.37 + cell.y * 0.71 - TIME * speed * (0.6 + r));
	float streak = smoothstep(0.86, 1.0, phase);
	float across = smoothstep(0.42, 0.0, abs(fract(uv.x + uv.y * 0.18) - 0.5));
	COLOR = vec4(tint.rgb, streak * across * active * tint.a);
}
