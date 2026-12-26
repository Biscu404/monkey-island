shader_type canvas_item;
// Sector 1's grass and forest floor take their area's colour from a small picture of the island. The lines between
// colours wander and break into art pixels. Which ground is which is in the vertex alpha (island_map.gd).

uniform sampler2D zones : filter_nearest, repeat_disable;
uniform vec2 origin;
uniform vec2 size;

varying vec2 world;
varying float mark;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	world = VERTEX;
	mark = COLOR.a;
	COLOR.a = 1.0;
}

void fragment() {
	if (mark < 0.999) {
		vec2 px = mod(floor(world / 4.0), 512.0);
		vec2 w = world + 90.0 * vec2(sin(world.y / 310.0) + 0.5 * sin(world.y / 97.0), sin(world.x / 290.0) + 0.5 * sin(world.x / 113.0));
		w += (vec2(hash(px), hash(px + 17.0)) - 0.5) * 380.0;
		COLOR.rgb = texture(TEXTURE, UV).rgb * texture(zones, (w - origin) / size).rgb * (mark < 0.992 ? 0.8 : 1.0);
	}
}
