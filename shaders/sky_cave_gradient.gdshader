shader_type canvas_item;

// Camera & viewport tracking
uniform float camera_y = 0.0;
uniform float camera_zoom_y = 1.0;
uniform float viewport_height = 648.0;

// World Y thresholds in pixels (+Y goes downward in Godot 2D)
uniform float high_sky_y = -600.0;
uniform float mid_sky_y = -250.0;
uniform float surface_y = 0.0;
uniform float upper_cave_y = 320.0;   // e.g. 40 tiles * 8px
uniform float deep_cave_y = 1600.0;   // e.g. 200 tiles * 8px

// 5-stop color ramp (matched to your reference sky image + cave transition)
uniform vec4 high_sky_color : source_color = vec4(0.259, 0.580, 0.890, 1.0); // #4294e3
uniform vec4 mid_sky_color : source_color = vec4(0.592, 0.831, 0.969, 1.0);  // #97d4f7
uniform vec4 horizon_color : source_color = vec4(0.937, 0.969, 0.988, 1.0);  // #eff7fc
uniform vec4 upper_cave_color : source_color = vec4(0.14, 0.12, 0.20, 1.0);
uniform vec4 deep_cave_color : source_color = vec4(0.03, 0.03, 0.06, 1.0);

// Optional pixel-art color banding (0 = smooth, >0 = stepped bands)
uniform float color_bands = 0.0;

void fragment() {
	float half_h = (viewport_height * 0.5) / max(camera_zoom_y, 0.001);
	float world_y = mix(camera_y - half_h, camera_y + half_h, UV.y);

	// Blend across the 3 sky stops from the reference image
	float t_mid_sky = smoothstep(high_sky_y, mid_sky_y, world_y);
	float t_horizon = smoothstep(mid_sky_y, surface_y, world_y);

	// Blend down into the cave layers below surface_y
	float t_upper_cave = smoothstep(surface_y, upper_cave_y, world_y);
	float t_deep_cave = smoothstep(upper_cave_y, deep_cave_y, world_y);

	vec4 col = mix(high_sky_color, mid_sky_color, t_mid_sky);
	col = mix(col, horizon_color, t_horizon);
	col = mix(col, upper_cave_color, t_upper_cave);
	col = mix(col, deep_cave_color, t_deep_cave);

	if (color_bands > 1.0) {
		col.rgb = floor(col.rgb * color_bands + 0.5) / color_bands;
	}

	COLOR = col;
}
