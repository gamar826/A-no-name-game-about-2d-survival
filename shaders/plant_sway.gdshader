shader_type canvas_item;

uniform float tile_px = 16.0; // sprite size
uniform float block_size = 16.0; // cell size in the world
uniform float strength = 1.5; // wind, in art pixels
uniform float speed = 1.8;
uniform float gust_strength = 0.6;
uniform float bend_strength = 4.0; // push from the player, in art pixels
uniform float bend_radius = 20.0; // world pixels
uniform vec2 player_world = vec2(-100000.0);
uniform vec4 steps[8]; // x, y, age, active

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 pixel = UV * tex_size;
	vec2 local = mod(pixel, tile_px) / tile_px;
	vec2 center = world - (local - 0.5) * block_size;

	float wind = sin(TIME * speed + center.x * 0.05) * 0.7 + sin(TIME * speed * 2.3 + center.x * 0.13) * 0.3;
	float gust = max(0.0, sin(TIME * speed * 0.35 - center.x * 0.012)) * gust_strength;
	float shift = wind * strength * (1.0 + gust) + gust * strength * 0.5;

	float radius = max(bend_radius, block_size * 1.25);
	vec2 away = center - player_world;
	float push = 1.0 - smoothstep(0.0, radius, length(away));
	shift += push * bend_strength * (away.x < 0.0 ? -1.0 : 1.0);

	for (int i = 0; i < 8; i++) {
		float closeness = 1.0 - smoothstep(0.0, radius, distance(center, steps[i].xy));
		shift += sin(steps[i].z * 14.0) * exp(-steps[i].z * 3.0) * closeness * steps[i].w * bend_strength * 0.6;
	}

	float height = 1.0 - local.y; // roots stay still, tips move
	float x = local.x * tile_px - shift * height * height;
	if (x < 0.0 || x >= tile_px) {
		discard;
	}
	// not rounded, so the motion is smooth
	COLOR = texture(TEXTURE, vec2(pixel.x - local.x * tile_px + x, pixel.y) / tex_size);
}
