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
		vec3 tl = texture(tile, (p + vec2(floor(t * 5.0) * 2.0, 0.0)) / 256.0).rgb;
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
