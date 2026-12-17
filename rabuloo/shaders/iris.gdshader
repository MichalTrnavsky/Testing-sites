shader_type canvas_item;
// Prechod medzi obrazovkami: kruhová clona so zvlneným "plastelínovým" okrajom.

uniform float radius = 1.5;
uniform vec2 center = vec2(0.5, 0.5);
uniform vec4 fill : source_color = vec4(0.48, 0.30, 0.20, 1.0);

void fragment() {
	vec2 d = SCREEN_UV - center;
	d.x *= SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float a = atan(d.y, d.x);
	float r = length(d) + sin(a * 7.0) * 0.012 + sin(a * 13.0 + 1.3) * 0.006;
	float m = smoothstep(radius, radius + 0.008, r);
	// jemný tieň na okraji clony
	float rim = smoothstep(radius + 0.05, radius, r) * m;
	COLOR = vec4(fill.rgb * (1.0 - rim * 0.25), m);
}
