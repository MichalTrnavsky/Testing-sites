shader_type canvas_item;
// Pozadie ako rozvaľkaná plastelína: jemné nerovnosti a stopy po valčeku.

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void fragment() {
	vec2 p = FRAGCOORD.xy;
	float n = vnoise(p / 90.0) * 0.6 + vnoise(p / 23.0) * 0.3 + vnoise(p / 5.0) * 0.1;
	float roll = sin(p.y / 140.0 + vnoise(p / 300.0) * 3.0) * 0.5 + 0.5;
	float shade = 0.94 + n * 0.08 + roll * 0.025;
	vec2 uv = SCREEN_UV - 0.5;
	shade *= 1.0 - dot(uv, uv) * 0.25; // jemná vineta
	COLOR = vec4(COLOR.rgb * shade, COLOR.a);
}
