shader_type canvas_item;

// Full-screen horror post: lens warp, glitch tear, chromatic shift, crushed contrast, sickly grade,
// grain, scanlines, vignette, colour crush + Bayer dither.
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
uniform float levels = 14.0;
uniform float dither = 0.9;
uniform float vignette = 0.85;
uniform float blur = 0.0;
uniform float dark = 0.0;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float redness = 0.0;
uniform float aberr = 1.0;
uniform float grain = 0.09;
uniform float contrast = 1.3;
uniform float saturation = 0.55;
uniform vec4 grade : source_color = vec4(0.86, 1.0, 0.9, 1.0);
uniform float scan = 0.09;
uniform float warp = 0.07;
uniform float glitch = 0.0;
uniform float lift = 0.72;

float bayer(vec2 p) {
	int x = int(mod(p.x, 4.0));
	int y = int(mod(p.y, 4.0));
	float m[16] = float[16](0., 8., 2., 10., 12., 4., 14., 6., 3., 11., 1., 9., 15., 7., 13., 5.);
	return m[y * 4 + x] / 16.0 - 0.5;
}

float rnd(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	// barrel warp
	vec2 cc = uv - 0.5;
	uv = 0.5 + cc * (1.0 + warp * dot(cc, cc) * 2.0) / (1.0 + warp * 0.5);
	// glitch: horizontal tearing bands
	float t = floor(TIME * 24.0);
	float band = step(1.0 - glitch * 0.35, rnd(vec2(floor(uv.y * 30.0), t)));
	uv.x += band * (rnd(vec2(t, floor(uv.y * 30.0))) - 0.5) * 0.12 * glitch;
	vec3 c = vec3(0.0);
	if (blur > 0.01) {
		for (int i = -2; i <= 2; i++)
			for (int j = -2; j <= 2; j++)
				c += texture(screen_tex, uv + vec2(float(i), float(j)) * px * blur).rgb;
		c /= 25.0;
	} else {
		c = texture(screen_tex, uv).rgb;
	}
	float ab = (aberr + glitch * 6.0) * px.x;
	c.r = mix(c.r, texture(screen_tex, uv + vec2(ab, 0.0)).r, 0.7);
	c.b = mix(c.b, texture(screen_tex, uv - vec2(ab, 0.0)).b, 0.7);
	// grade: saturation, sickly tint, crushed blacks
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(vec3(l), c, saturation) * grade.rgb;
	c = pow(c, vec3(lift));                     // shadow lift so dark scenes stay legible
	c = max((c - 0.22) * contrast + 0.22 - 0.01, 0.0);
	c = mix(c, vec3(l * 1.3, l * 0.2, l * 0.15), redness);
	c *= tint.rgb;
	c += (rnd(uv * 1000.0 + TIME) - 0.5) * grain;
	c *= 1.0 - scan * step(0.5, fract(FRAGCOORD.y * 0.5));
	float v = distance(SCREEN_UV, vec2(0.5));
	c *= 1.0 - smoothstep(0.25, 0.75, v) * vignette;
	c *= 1.0 - dark;
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) c = vec3(0.0);
	c = floor(c * levels + bayer(FRAGCOORD.xy) * dither + 0.5) / levels;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
