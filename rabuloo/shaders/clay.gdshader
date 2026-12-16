shader_type canvas_item;
// Plastelínový vzhľad: tvar je definovaný SDF funkciou, okraje sú nepravidelné
// (ručne modelované), povrch je vypuklý s jemnými hrbolčekmi a odtlačkami prstov.

uniform int kind = 0; // 0 elipsa, 1 zaoblený obdĺžnik, 2 trojuholník, 3 hviezda, 4 srdce, 5 zámok, 6 domček, 7 šípka, 8 nota
uniform vec4 base_color : source_color = vec4(0.91, 0.34, 0.29, 1.0);
uniform vec2 half_size = vec2(70.0, 70.0);
uniform float corner = 20.0;
uniform bool hole = false;      // vtlačená jamka namiesto vypuklého tvaru
uniform float seed = 0.0;
uniform float shadow_strength = 1.0;
uniform float wobble = 1.0;     // nepravidelnosť okraja
uniform vec2 light_dir = vec2(-0.55, -0.75);

varying vec2 p_local;

void vertex() {
	p_local = VERTEX;
}

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) { v += a * vnoise(p); p *= 2.03; a *= 0.5; }
	return v;
}
float dot2(vec2 v) { return dot(v, v); }

float sd_ellipse(vec2 p, vec2 ab) {
	float k0 = length(p / ab);
	float k1 = length(p / (ab * ab));
	return k0 * (k0 - 1.0) / max(k1, 1e-4);
}
float sd_box(vec2 p, vec2 b, float r) {
	vec2 q = abs(p) - b + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
float sd_tri(vec2 p, float r) { // rovnostranný, špička hore
	p.y = -p.y;
	const float k = 1.7320508;
	p.x = abs(p.x) - r;
	p.y = p.y + r / k;
	if (p.x + k * p.y > 0.0) p = vec2(p.x - k * p.y, -k * p.x - p.y) / 2.0;
	p.x -= clamp(p.x, -2.0 * r, 0.0);
	return -length(p) * sign(p.y);
}
float sd_star5(vec2 p, float r, float rf) {
	p.y = -p.y;
	const vec2 k1 = vec2(0.809016994375, -0.587785252292);
	const vec2 k2 = vec2(-0.809016994375, -0.587785252292);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(k1, p), 0.0) * k1;
	p -= 2.0 * max(dot(k2, p), 0.0) * k2;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = rf * vec2(-k1.y, k1.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}
float sd_heart(vec2 p, float s) {
	vec2 q = vec2(abs(p.x), -p.y) / s + vec2(0.0, 0.55);
	float d;
	if (q.y + q.x > 1.0) d = sqrt(dot2(q - vec2(0.25, 0.75))) - sqrt(2.0) / 4.0;
	else d = sqrt(min(dot2(q - vec2(0.0, 1.0)), dot2(q - 0.5 * max(q.x + q.y, 0.0)))) * sign(q.x - q.y);
	return d * s;
}

float sdf(vec2 p) {
	vec2 hs = half_size;
	float r = min(hs.x, hs.y);
	if (kind == 0) return sd_ellipse(p, hs);
	if (kind == 1) return sd_box(p, hs, min(corner, r));
	if (kind == 2) return sd_tri(p + vec2(0.0, -r * 0.15), r * 0.95) - r * 0.18;
	if (kind == 3) return sd_star5(p, r * 0.92, 0.45) - r * 0.1;
	if (kind == 4) return sd_heart(p, r * 1.45) - r * 0.04;
	if (kind == 5) { // zámok
		float body = sd_box(p - vec2(0.0, r * 0.3), vec2(r * 0.62, r * 0.48), r * 0.16);
		vec2 c = p - vec2(0.0, -r * 0.18);
		float ring = abs(length(c) - r * 0.4) - r * 0.13;
		ring = max(ring, c.y - r * 0.1);
		return min(body, ring);
	}
	if (kind == 6) { // domček
		float b = sd_box(p - vec2(0.0, r * 0.38), vec2(r * 0.62, r * 0.42), r * 0.1);
		vec2 q = p - vec2(0.0, -r * 0.22);
		q.y *= 1.8;
		float roof = sd_tri(q, r * 0.88) / 1.5 - r * 0.06;
		float door = sd_box(p - vec2(0.0, r * 0.55), vec2(r * 0.17, r * 0.27), r * 0.08);
		return max(min(b, roof), -door);
	}
	if (kind == 7) { // šípka doprava
		float shaft = sd_box(p + vec2(r * 0.25, 0.0), vec2(r * 0.5, r * 0.2), r * 0.15);
		vec2 q = vec2(p.y, -(p.x - r * 0.3));
		float head = sd_tri(q, r * 0.5) - r * 0.1;
		return min(shaft, head);
	}
	if (kind == 8) { // nota
		float head = sd_ellipse(p - vec2(-r * 0.28, r * 0.5), vec2(r * 0.34, r * 0.26));
		float stem = sd_box(p - vec2(r * 0.02, -r * 0.05), vec2(r * 0.08, r * 0.56), r * 0.05);
		vec2 q = p - vec2(r * 0.3, -r * 0.45);
		float flag = sd_ellipse(vec2(q.x * 0.8 + q.y * 0.6, -q.x * 0.6 + q.y * 0.8), vec2(r * 0.3, r * 0.13));
		return min(min(head, stem), flag);
	}
	return length(p) - r;
}

vec3 shade(float H, vec3 base, vec2 p, float R) {
	vec3 n = normalize(vec3(-dFdx(H), -dFdy(H), 1.0));
	vec3 L = normalize(vec3(light_dir, 0.85));
	float diff = clamp(dot(n, L), 0.0, 1.0);
	vec3 hv = normalize(L + vec3(0.0, 0.0, 1.0));
	float spec = pow(clamp(dot(n, hv), 0.0, 1.0), 18.0) * 0.16;
	vec3 col = base * (0.5 + 0.62 * diff) + vec3(spec);
	return col * (0.95 + 0.1 * fbm(p / R * 1.7 + seed * 7.0));
}

void fragment() {
	vec2 p = p_local;
	float R = min(min(half_size.x, half_size.y), 110.0); // veľké plochy = placka, nie vankúš
	float wob = (fbm(p / R * 1.4 + seed) - 0.5) * R * 0.12 * wobble;
	float d = sdf(p) + wob;
	float aa = max(fwidth(d), 0.75);
	float bumps = (fbm(p / R * 4.5 + seed * 3.1) - 0.5) * 0.10 + (vnoise(p / R * 22.0 + seed) - 0.5) * 0.025;
	float k = clamp(R / 70.0, 0.25, 1.6);

	if (hole) {
		// Jamka: vyvýšený okraj z béžovej plastelíny, tmavšie dno s vnútorným tieňom.
		float rim_w = R * 0.16;
		float ring_d = abs(d - rim_w * 0.35) - rim_w * 0.65;
		float ring_in = 1.0 - smoothstep(-aa, aa, ring_d);
		float rt = clamp(-ring_d / (rim_w * 0.65), 0.0, 1.0);
		float rh = sqrt(1.0 - (1.0 - rt) * (1.0 - rt));
		vec3 ring_col = shade((rh * 0.8 + bumps) * rim_w, vec3(0.93, 0.85, 0.72), p, R);

		float floor_in = 1.0 - smoothstep(-aa, aa, d);
		float inner = smoothstep(-R * 0.25, R * 0.05, sdf(p + vec2(-8.0, -13.0) * k) + wob);
		vec3 floor_base = mix(base_color.rgb, vec3(0.55, 0.47, 0.4), 0.3);
		vec3 floor_col = shade(bumps * R * 0.3, floor_base, p, R) * (0.85 - 0.35 * inner);

		float sh = (1.0 - smoothstep(-R * 0.05, R * 0.25, ring_d - 6.0 * k)) * 0.22 * (1.0 - floor_in);
		vec4 c = vec4(0.3, 0.18, 0.1, sh);
		c = mix(c, vec4(floor_col, base_color.a), floor_in);
		COLOR = mix(c, vec4(ring_col, base_color.a), ring_in);
	} else {
		float inside = 1.0 - smoothstep(-aa, aa, d);
		// vypuklý profil (ako guľka plastelíny pritlačená na podložku) + odtlačok prsta
		float depth = clamp(R * 0.6, 6.0, 48.0);
		float t = clamp(-d / depth, 0.0, 1.0);
		float h = sqrt(1.0 - (1.0 - t) * (1.0 - t));
		vec2 fc = (vec2(hash(vec2(seed, 1.3)), hash(vec2(seed, 2.7))) - 0.5) * R;
		float fd = length(p - fc);
		float fp = sin(fd / R * 70.0) * 0.010 * (1.0 - smoothstep(0.0, R * 0.8, fd));
		vec3 col = shade((h * 0.75 + bumps + fp) * depth, base_color.rgb, p, R);
		col *= mix(0.82, 1.0, smoothstep(0.0, 0.2, t));

		// mäkký tieň pod tvarom
		float ds = sdf(p - vec2(5.0, 9.0) * k) + wob;
		float sh = (1.0 - smoothstep(-R * 0.1, R * 0.22, ds)) * 0.30 * shadow_strength;
		COLOR = mix(vec4(0.3, 0.18, 0.1, sh), vec4(col, base_color.a), inside);
	}
}
