shader_type canvas_item;

uniform float tile_px = 16.0; // sprite size
uniform float block_size = 16.0; // cell size in the world
uniform float strength = 1.5; // wind, in art pixels
uniform float speed = 1.8;
uniform float bend_strength = 4.0; // push from the player, in art pixels
uniform float bend_radius = 10.0; // world pixels
uniform vec2 player_world = vec2(-100000.0);

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 tex_size = vec2(textureSize(TEXTURE, 0));
	vec2 pixel = UV * tex_size;
	vec2 local = mod(pixel, tile_px) / tile_px; // position inside the tile
	vec2 center = world - (local - 0.5) * block_size;
	float wind = sin(TIME * speed + center.x * 0.09 + center.y * 0.05) * strength;
	vec2 away = center - player_world;
	float push = (1.0 - smoothstep(0.0, bend_radius, length(away))) * bend_strength;
	float side = away.x < 0.0 ? -1.0 : 1.0;
	float top = 1.0 - local.y; // roots stay still, tips move
	float shift = floor((wind + push * side) * top + 0.5);
	float x = local.x * tile_px - shift;
	if (x < 0.0 || x >= tile_px) {
		discard;
	}
	COLOR = texture(TEXTURE, vec2(pixel.x - shift, pixel.y) / tex_size);
}
