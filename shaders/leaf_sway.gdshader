shader_type canvas_item;

uniform float strength = 0.6;
uniform float speed = 1.8;
uniform float gust_strength = 0.6;

void vertex() {
	// Based on world position, so neighbouring tiles stay joined
	vec2 world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	float wave = sin(TIME * speed + world.x * 0.07 + world.y * 0.13) * 0.7
			+ sin(TIME * speed * 2.1 + world.y * 0.09) * 0.3;
	float gust = max(0.0, sin(TIME * speed * 0.35 - world.x * 0.012)) * gust_strength;
	VERTEX.x += (wave * (1.0 + gust) + gust * 0.5) * strength;
	VERTEX.y += cos(TIME * speed * 0.8 + world.x * 0.11) * strength * 0.25;
}
