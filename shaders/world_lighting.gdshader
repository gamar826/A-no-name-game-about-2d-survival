shader_type canvas_item;
render_mode unshaded, blend_mul;

uniform sampler2D lightmap_data : filter_linear, repeat_disable;
uniform sampler2D terrain_data : filter_nearest, repeat_disable;
uniform float ambient_level = 0.0;
uniform vec2 map_size = vec2(1.0);
uniform vec4 lights[32]; // x, y in tiles, radius, strength
uniform int light_count = 0;

void fragment() {
	if (texture(terrain_data, UV).g < 0.5) {
		COLOR = vec4(1.0); // unloaded area, leave untouched
	} else {
		float light = max(texture(lightmap_data, UV).r, ambient_level);
		for (int i = 0; i < light_count; i++) {
			float d = distance(UV * map_size, lights[i].xy);
			light = max(light, lights[i].w * (1.0 - smoothstep(0.0, lights[i].z, d)));
		}
		COLOR = vec4(vec3(light), 1.0);
	}
}
