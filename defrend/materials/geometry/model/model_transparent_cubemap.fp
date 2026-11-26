#version 420 core

in vec3 var_frag_pos;
in vec2 var_texcoord0;
flat in vec2 var_offset;

uniform sampler2D albedo_map;

uniform model_transparent_fp {
	vec4 tint;
	vec4 radius;
};

layout(location = 0) out float frag_out;

highp float ign(highp vec2 pos) {
    // http://www.iryoku.com/next-generation-post-processing-in-call-of-duty-advanced-warfare
    const highp vec3 magic = vec3(0.06711056, 0.00583715, 52.9829189);
    return fract(magic.z * fract(dot(pos, magic.xy)));
}

void main() {
	float threshold	= ign(gl_FragCoord.xy + var_offset);
	float alpha = texture(albedo_map, var_texcoord0).a * tint.a;
	if (alpha < threshold) discard;
	frag_out = length(var_frag_pos) / radius.x;
}
