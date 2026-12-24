shader_type canvas_item;
// The leaf roof. Around your own survivor (only on your screen) the leaves fade
// to almost nothing in a circle, with a pixel-dither edge so it stays pixel art.
// Positions are in world units; one art pixel is 2 of them.

uniform vec2 player_pos = vec2(-100000.0);
uniform float radius = 0.0;                // 0 = no see-through circle
uniform float edge = 0.5;                  // width of the dithered edge
uniform float inside_alpha = 0.06;         // how much of the leaves stays inside the circle
uniform vec2 holes[48];                    // where felled giants have opened the roof
uniform int hole_count = 0;
uniform float hole_radius = 110.0;

varying vec2 world;

const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = floor(world / 2.0);
	vec2 d = px * 2.0 + 1.0 - player_pos;
	d.y *= 1.15;
	float t = clamp((length(d) - radius) / edge, 0.0, 1.0);   // 0 inside .. 1 outside
	ivec2 ip = ivec2(px);
	float b = (BAYER[(ip.y & 3) * 4 + (ip.x & 3)] + 0.5) / 16.0;
	float a = b < t ? 1.0 : inside_alpha;
	for (int i = 0; i < hole_count; i++) {
		vec2 h = px * 2.0 + 1.0 - holes[i];
		if (abs(h.x) > hole_radius + 24.0 || abs(h.y) > hole_radius + 24.0) continue;
		// a ragged rim, different for every hole, with a dithered edge
		float ang = atan(h.y, h.x);
		float rim = hole_radius + sin(ang * 5.0 + holes[i].x) * 9.0 + sin(ang * 13.0 + holes[i].y) * 6.0;
		if (length(h) < rim + (b - 0.5) * 18.0) a = 0.0;
	}
	COLOR = vec4(c.rgb, c.a * a) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
