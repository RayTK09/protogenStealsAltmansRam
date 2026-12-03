shader_type canvas_item;

const vec2 getCenter = vec2(0.5, 0.5);

uniform vec3 hitColor = vec3(1, 0, 0);
uniform float alpha = 0.0;

void fragment() {
	//used this for the radial effect
	//https://www.youtube.com/watch?v=jaofX_eL-uE&t=360s
	float dist = distance(UV, getCenter);
	COLOR.rgb = mix(vec3(0), hitColor, dist * 2.0);
	COLOR.a = alpha;
}
