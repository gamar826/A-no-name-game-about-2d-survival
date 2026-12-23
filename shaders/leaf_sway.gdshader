shader_type canvas_item;

uniform float strength = 0.6; // pixels
uniform float speed = 1.8;

void vertex() {
	// Based on world position, so neighbouring tiles stay joined
	vec2 world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	float wave = sin(TIME * speed + world.x * 0.07 + world.y * 0.13);
	float gust = sin(TIME * speed * 0.37 + world.x * 0.021);
	VERTEX.x += (wave * 0.7 + gust * 0.3) * strength;
	VERTEX.y += cos(TIME * speed * 0.8 + world.x * 0.11) * strength * 0.25;
}
