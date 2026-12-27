shader_type canvas_item;
render_mode unshaded;
// The sea, its waves and the wet sand, drawn as one rectangle over the ground (island_map.gd). One art pixel is
// 2 units. Four texture reads: the shore picture, two noises and the ripple tile.

uniform sampler2D field : filter_linear, repeat_disable;   // r: from the coast, g: sand width, b: r smoothed
uniform sampler2D noise : filter_linear, repeat_enable;
uniform sampler2D tile : filter_nearest, repeat_enable;
uniform vec2 field_from;
uniform vec2 field_size;
uniform float t = 0.0;
uniform float wade = 350.0;
uniform float deep = 1750.0;
uniform float period = 5.0;
uniform float noise_size = 1500.0;
uniform float sand_part = 0.45;
uniform float run_up = 46.0;
uniform vec3 sand : source_color;
uniform sampler2D near_mask : filter_linear, repeat_disable;   // white: the new water (sector 1 and one screen past it)
uniform vec2 mask_span;
uniform vec4 sw[24];   // the swirls on the screen: x, y, size, strength (its sign: which way it turns)
uniform vec4 si[24];
uniform int swn = 0;

varying vec2 wp;

void vertex() {
	wp = VERTEX;
}

float bayer(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int m[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[i.x + i.y * 4]) + 0.5) / 16.0;
}

void fragment() {
	vec2 a = floor(wp / 2.0);
	vec2 p = a * 2.0 + 1.0;
	vec3 f = texture(field, (p - field_from) / field_size).rgb;
	// far enough inland there is nothing, and waves never wash over grass
	bool afloat = f.r > -3.0;   // over the sea itself there is always sand under the water
	if (!afloat && (f.b < -110.0 || f.b < -max(f.g - 8.0, 6.0))) {
		discard;
	}
	vec2 n1 = texture(noise, p / noise_size).rg;
	vec2 n2 = texture(noise, p / 420.0 + vec2(0.37, 0.11)).rg;
	float d = f.b + (n1.r - 0.5) * 70.0 + (n2.r - 0.5) * 30.0 - 26.0;
	float dith = bayer(a);
	float reach = clamp(f.g * sand_part, 0.0, run_up);
	float ph = fract(t / period + n1.g * 0.9);
	float up = ph < 0.38 ? smoothstep(0.0, 0.38, ph) : 1.0 - smoothstep(0.38, 1.0, ph);
	float front = 4.0 - (reach + 4.0) * up + (n2.g - 0.5) * 16.0;
	// the swirls of the deep water: they bend the sea's own ripples and draw their arms
	vec2 w0 = p;
	float arm = 0.0;
	float deepen = 0.0;
	float rim = 0.0;
	float calm = 0.0;
	for (int i = 0; i < swn; i++) {
		vec2 q = (p - sw[i].xy) / vec2(1.0, 0.75);
		float R = sw[i].z;
		float l = length(q) / R;
		float S = abs(sw[i].w);
		float tn = sign(sw[i].w);
		if (l > 1.15) {
			continue;
		}
		float k = 1.0 - smoothstep(0.1, 1.15, l);
		calm = max(calm, S * (1.0 - smoothstep(0.8, 1.15, l)));
		float an = -tn * S * k * 2.4;
		float cn = cos(an);
		float sn = sin(an);
		w0 += (vec2(q.x * cn - q.y * sn, q.x * sn + q.y * cn) - q) * vec2(1.0, 0.75);
		float an2 = atan(q.y, q.x) * tn / 6.2832;
		float u = fract(an2 * 2.0 + l * 1.15 - t * 0.62 + si[i].x);
		float big = 0.12 + 0.95 * S;
		if (l > 0.10 && l < big) {
			float ed = min(u, 1.0 - u);
			float b = an2 - t * 0.31;
			float st = texture(noise, vec2(b * 1.5 + l * 0.86, l * R / 75.0 + si[i].x)).g;
			float fine = texture(noise, vec2(b * 4.0 + l * 2.3, l * R / 28.0)).r;
			float f = (1.0 - smoothstep(0.0, 0.20 - 0.08 * l, ed)) * (1.05 - 0.6 * l) * S;
			arm = max(arm, f * smoothstep(0.30, 0.62, st * 0.55 + fine * 0.45) * 1.5);
			deepen = max(deepen, (1.0 - smoothstep(0.08, 0.24, abs(u - 0.22))) * (0.75 - 0.6 * l) * S);
		}
		float h = 0.13 * S * (1.0 + 0.25 * sin(an2 * 18.85 + t * 3.0));
		if (l < h * 1.5) {
			deepen = max(deepen, l < h ? 0.8 : 0.55);
		}
		if (l < h && l > h * 0.72 && q.y > 0.0) {
			rim = 1.0;
		}
	}
	vec4 c = vec4(0.0);
	if (d < front) {
		// sand the last waves wet: darkest near the water, dry again at the top of their reach
		float w = clamp((d + reach + 12.0) / (reach + 12.0), 0.0, 1.0) * step(1.0, reach);
		float drying = ph > 0.38 ? 1.0 - 0.45 * (ph - 0.38) / 0.62 : 0.55;
		float k = floor(w * 3.0 * drying + dith) / 3.0;
		c = vec4(0.45, 0.34, 0.22, k * 0.52);
		// a line of foam left at the highest point
		if (ph > 0.38 && ph < 0.85 && abs(d + reach - (n2.g - 0.5) * 16.0) < 2.5 && n2.r > 0.35 + (ph - 0.38) * 0.7) {
			c = vec4(0.90, 0.95, 0.90, 0.8);
		}
	} else {
		vec3 shallow = vec3(0.545, 0.765, 0.690);
		vec3 wading = vec3(0.392, 0.655, 0.624);
		vec3 swim = vec3(0.247, 0.502, 0.533);
		vec3 dark = vec3(0.133, 0.282, 0.376);
		float j = dith - 0.5;
		float dd = d + (n1.r - 0.5) * 60.0;
		vec3 col = mix(shallow, wading, step(70.0, dd + j * 60.0));
		col = mix(col, mix(wading, swim, 0.5), step(wade - 60.0, dd + j * 50.0));
		col = mix(col, swim, step(wade, dd + j * 40.0));
		col = mix(col, mix(swim, dark, 0.45), step(deep - 260.0, dd + j * 120.0));
		col = mix(col, dark, step(deep, dd + j * 60.0));
		float alpha = 1.0;
		if (d < 60.0) {
			alpha = mix(0.62, 0.95, clamp(floor((d / 60.0) * 3.0 + dith) / 3.0, 0.0, 1.0));
		} else if (d < 100.0) {
			alpha = 0.95;
		}
		// the sea's own small ripples, drifting
		vec3 tl = texture(tile, (w0 + vec2(floor(t * 5.0) * 2.0, 0.0)) / 256.0).rgb;
		col += (tl - vec3(0.180, 0.310, 0.365)) * 0.55;
		// swell rolling in, nearer the shore it rises and breaks
		float sp = fract(d / 105.0 + t / period + n1.g * 0.9);
		float near = 1.0 - smoothstep(90.0, 520.0, d);
		float broken = n2.g;
		if (sp > 0.955 - 0.045 * near && broken > 0.60 - 0.20 * near && d > 30.0 && near > 0.0) {
			col = mix(col, vec3(0.86, 0.94, 0.90), step(dith, sp > 0.97 ? 1.0 : 0.35 + 0.4 * near) * (0.45 + 0.55 * near));
		} else if (sp < 0.10 && broken > 0.55 - 0.22 * near && d > 26.0 && near > 0.0) {
			col *= 0.90;
		}
		col *= 1.0 - 0.30 * deepen;
		if (arm > 0.30 + dith * 0.35) {
			col = mix(col, vec3(0.62, 0.80, 0.79), arm > 0.62 + dith * 0.3 ? 0.80 : 0.38);
		}
		if (rim > 0.0 && dith < 0.7) {
			col = mix(col, vec3(0.62, 0.80, 0.79), 0.45);
		}
		// the same waves further out, over the whole middle water: longer, calmer, and more broken
		float mid = smoothstep(330.0, 520.0, d) * (1.0 - smoothstep(1500.0, 1720.0, d)) * (1.0 - calm)
				* texture(near_mask, (p - field_from) / mask_span).r;
		if (mid > 0.0) {
			float sq = fract(d / 250.0 + t / 8.0 + texture(noise, p / 5200.0 + vec2(0.61, 0.23)).g * 1.3);
			float ln = n2.g * 0.7 + n2.r * 0.3;
			if (sq > 0.972 && ln > 0.50 + 0.10 * (1.0 - mid)) {
				col = mix(col, vec3(0.72, 0.87, 0.84), step(dith, (sq > 0.984 ? 0.95 : 0.5) * mid) * 0.62);
			} else if (sq < 0.075 && ln > 0.46 + 0.10 * (1.0 - mid)) {
				col *= 1.0 - 0.11 * mid;
			}
		}
		// foam on the front of the wash
		float edge = d - front;
		if (edge < 5.0) {
			col = vec3(0.93, 0.97, 0.93);
			alpha = 1.0;
		} else if (edge < 26.0 && n2.r > 0.50 + edge * 0.006 + (ph > 0.38 ? 0.0 : 0.05) && dith > 0.3) {
			col = vec3(0.86, 0.94, 0.90);
			alpha = 1.0;
		}
		c = vec4(col, alpha);
	}
	if (afloat) {
		c = vec4(mix(sand, c.rgb, c.a), 1.0);
	}
	COLOR = c;
}
