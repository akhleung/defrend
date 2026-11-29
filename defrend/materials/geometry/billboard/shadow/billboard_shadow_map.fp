#version 420 core

in vec2 var_texcoord0;

uniform sampler2D albedo_map;

uniform model_transparent_fp {
	vec4 tint;
};

float ign(vec2 pos) {
    // http://www.iryoku.com/next-generation-post-processing-in-call-of-duty-advanced-warfare
    const vec3 magic = vec3(0.06711056, 0.00583715, 52.9829189);
    return fract(magic.z * fract(dot(pos, magic.xy)));
}

void main() {
	float threshold = ign(gl_FragCoord.xy);
	vec4 albedo		= texture(albedo_map, var_texcoord0) * tint;
	if (albedo.a < threshold) discard;
}
