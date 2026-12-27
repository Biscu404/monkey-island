shader_type canvas_item;
// The ground of sector 1: every area's colour, and soft borders between them in seven stages with a few loose
// patches. All land is marked in the vertex alpha (island_map.gd); water, wood and rock keep their own colour.
// A border never gets darker than both sides: the new colour comes first and its darkness last.

uniform sampler2D ids : filter_nearest, repeat_disable;      // R the ground, G its light x 200, B that light softened
uniform sampler2D around : filter_nearest, repeat_disable;   // the (up to four) grounds near that pixel, lowest first
uniform sampler2D noise : filter_linear, repeat_enable;
uniform sampler2D shapes : filter_nearest, repeat_enable;
uniform sampler2D marks : filter_nearest, repeat_enable;      // R tufts, G chips, B loose patches
uniform vec2 origin;                                         // world place of the first ids pixel
uniform float texel;                                         // world size of one ids pixel

const float STAGES = 8.0;                                    // seven between "nothing" and "all of it"
// sand, then the areas in Areas.NAMES order, then ash
const vec3 PAL[13] = {vec3(224, 200, 146), vec3(122, 124, 86), vec3(93, 117, 86), vec3(194, 180, 104), vec3(134, 168, 80),
	vec3(76, 102, 64), vec3(163, 178, 114), vec3(111, 154, 92), vec3(143, 152, 146), vec3(214, 190, 138), vec3(234, 223, 180),
	vec3(187, 167, 114), vec3(160, 150, 134)};
// the same colours as the eye sees them (OKLab); a light of k scales them by k^0.7333
const vec3 LAB[13] = {vec3(0.8438, 0.0038, 0.0750), vec3(0.5772, -0.0200, 0.0533), vec3(0.5356, -0.0431, 0.0379), vec3(0.7694, -0.0162, 0.0983),
	vec3(0.6907, -0.0747, 0.1003), vec3(0.4778, -0.0506, 0.0487), vec3(0.7409, -0.0434, 0.0775), vec3(0.6429, -0.0744, 0.0707),
	vec3(0.6750, -0.0126, 0.0054), vec3(0.8135, 0.0047, 0.0734), vec3(0.9043, -0.0054, 0.0565), vec3(0.7377, -0.0001, 0.0752),
	vec3(0.6817, 0.0046, 0.0257)};
// Which ground grows over which: sands lowest, then ash and stone, dry grass, meadow, forest. 5 and up is leafy.
const float RANK[13] = {0.0, 5.0, 9.0, 6.0, 8.0, 10.0, 7.0, 8.5, 3.0, 1.0, 0.5, 2.0, 4.0};

varying vec2 world;
varying float mark;

vec3 nz(vec2 p) {
	return textureLod(noise, p / 2048.0, 0.0).rgb - 0.5;
}

// Colours are mixed as the eye sees them, so nothing in between turns muddy.
vec3 rgb(vec3 l) {
	vec3 m = vec3(l.x + 0.3963 * l.y + 0.2158 * l.z, l.x - 0.1056 * l.y - 0.0639 * l.z, l.x - 0.0895 * l.y - 1.2915 * l.z);
	m = m * m * m;
	vec3 c = vec3(dot(m, vec3(4.0767, -3.3077, 0.231)), dot(m, vec3(-1.2685, 2.6097, -0.3413)), dot(m, vec3(-0.0042, -0.7034, 1.7076)));
	return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2));
}

// Light inside one area moves in small clean steps.
float steps(int id, float light, float n) {
	if (id == 0 || id == 9 || id == 10) {
		light = max(light, 0.9);
	}
	return max(floor((light + n * 0.03) / 0.015 + 0.5) * 0.015, 0.0);
}

vec3 ground(vec2 at) {
	vec2 a = floor(at / 2.0);                                // whole art pixels
	vec2 w = a * 2.0 + 1.0;
	vec3 mid = nz(w + 1200.0);
	vec3 n1 = nz(w);
	vec3 n2 = nz(w.yx + vec2(731.0, 317.0));
	vec2 t0 = (w + vec2(n1.r, n2.r) * 330.0 + vec2(n1.g, n2.g) * 90.0 - origin) / texel;
	vec2 b = floor(t0);
	ivec2 last = textureSize(ids, 0) - 1;
	vec4 who = floor(texelFetch(around, clamp(ivec2(b), ivec2(0), last), 0) * 255.0 + 0.5);
	if (who.y > 200.0) {                                     // the inside of an area, most of the land: only its light changes
		vec2 c = floor(t0 - 0.5);
		vec2 q = t0 - 0.5 - c;
		ivec2 p0 = clamp(ivec2(c), ivec2(0), last);
		ivec2 p1 = clamp(ivec2(c) + 1, ivec2(0), last);
		float top = mix(texelFetch(ids, p0, 0).b, texelFetch(ids, ivec2(p1.x, p0.y), 0).b, q.x);
		float low = mix(texelFetch(ids, ivec2(p0.x, p1.y), 0).b, texelFetch(ids, p1, 0).b, q.x);
		int only = int(who.x);
		return PAL[only] / 255.0 * steps(only, mix(top, low, q.y) * 255.0 / 200.0, mid.g);
	}

	// how much of each ground lies around, smooth in every direction
	vec4 part = vec4(0.0);
	vec4 light = vec4(0.0);
	vec2 f = t0 - b - 0.5;
	for (int j = -2; j <= 2; j++) {
		float gy = exp(-0.55 * (float(j) - f.y) * (float(j) - f.y));
		for (int i = -2; i <= 2; i++) {
			float g = max(gy * exp(-0.55 * (float(i) - f.x) * (float(i) - f.x)) - 0.033, 0.0);
			vec2 c = texelFetch(ids, clamp(ivec2(b) + ivec2(i, j), ivec2(0), last), 0).rg * 255.0;
			vec4 hit = g * (1.0 - step(0.5, abs(who - c.r)));
			part += hit;
			light += hit * c.g / 200.0;
		}
	}
	light /= max(part, vec4(1e-6));
	part /= part.x + part.y + part.z + part.w;

	float wide = clamp(1.35 + nz(w * 0.55 + vec2(311.0, 97.0)).g * 2.6, 1.0, 2.7);   // wide in one place, narrow in the next
	float below = 0.0;
	vec3 col = vec3(0.0);
	for (int k = 0; k < 4; k++) {                            // from the lowest ground up
		if (who[k] > 200.0) {
			break;
		}
		int id = int(who[k]);
		float r = RANK[id];
		float mine = part[k];
		vec3 c = LAB[id] * pow(steps(id, light[k], mid.g), 0.7333);
		if (k == 0) {
			col = c;
			below = mine;
			continue;
		}
		float t = mine / max(below + mine, 1e-6);
		below += mine;
		if (t < 0.004) {
			continue;
		}
		bool leafy = r >= 5.0;
		vec2 o = vec2(r * 173.0, r * 311.0);                 // every ground has its own shapes
		vec3 e = nz(w + o);
		vec3 e2 = nz(w * 1.7 + o.yx);
		vec3 sh = textureLod(shapes, (w + o) / 1024.0, 0.0).rgb - 0.5;
		float x = (t - 0.5) * wide + 0.5 + (e.g * 0.42 + e2.g * 0.22 + e.b * 0.16) * smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(0.75, 1.0, t));
		x += (leafy ? sh.b * 0.13 : sh.r * 0.17 + sh.g * 0.03) * smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.9, 1.0, t));
		// now and then a whole patch, further out in the other ground
		float p = (textureLod(marks, (w + o * 3.7) / 4300.0, 0.0).b * 255.0 - 128.0) / 127.0 + e.b * 0.9 + sh.b * 0.25;
		x += clamp(p * 1.6, 0.0, 1.0) * 0.55 * smoothstep(0.02, 0.12, t) * (1.0 - smoothstep(0.75, 0.95, t));
		float s = clamp(floor(x * STAGES + 0.5), 0.0, STAGES);
		if (s > 0.0 && s < STAGES) {
			vec2 bit = textureLod(marks, (a + 0.5 + o) / 512.0, 0.0).rg;    // a small tuft or chip in the colour of the next stage
			s = clamp(s + floor((leafy ? bit.r : bit.g) * 2.0 + 0.5) - 1.0, 0.0, STAGES);
		}
		s /= STAGES;
		col = vec3(mix(col.x, c.x, c.x < col.x ? pow(s, 1.7) : s), mix(col.yz, c.yz, pow(s, 0.72)));
	}
	return rgb(col);
}

void vertex() {
	world = VERTEX;
	mark = COLOR.a;
	COLOR.a = 1.0;
}

void fragment() {
	if (mark < 0.999) {
		COLOR.rgb = texture(TEXTURE, UV).rgb * ground(world);
	}
}
