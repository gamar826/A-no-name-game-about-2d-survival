shader_type canvas_item;
render_mode blend_add, unshaded;

uniform vec4 glow_color : source_color = vec4(1.0, 0.8, 0.4, 1.0);
uniform float intensity = 0.6;
uniform float softness = 2.0;
uniform float pulse_speed = 2.0;
uniform float pulse_amount = 0.15;

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float a = pow(clamp(1.0 - d, 0.0, 1.0), softness) * intensity;
	a *= 1.0 + sin(TIME * pulse_speed) * pulse_amount;
	COLOR = vec4(glow_color.rgb, a * glow_color.a);
}
