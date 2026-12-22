#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float time;
  float from;
  float to;
  float mass;
  float seed;
  float lift;
  vec4 light;
  vec2 size;
};

const int CLUMPS = 90;

void main() {
  vec2 p = qt_TexCoord0 * size - vec2(0.0, lift);
  float clear = 1.0;
  for (int i = 0; i < CLUMPS; i++) {
    vec4 h = hash4(vec3(float(i) + seed));
    vec4 k = hash4(vec3(float(i) + seed + 500.0));
    float age = time - h.y * 0.3;
    if (age < 0.0 || k.w > 0.35 + mass) continue;
    float mist = step(0.72, k.z);
    float gravity = mix(380.0, 120.0, mist);
    vec2 at = vec2(mix(from, to, h.x), 6.0 * h.z - 4.0);
    at += vec2((k.x - 0.5) * mix(50.0, 70.0, mist), 12.0 * k.y) * age;
    at.y += 0.5 * gravity * age * age;
    float radius = mix(0.8 + 3.0 * h.w * h.w, 9.0 + 26.0 * age, mist);
    float fade = 1.0 - smoothstep(mix(0.45, 0.2, mist), mix(1.1, 1.7, mist), age);
    float shape = 1.0 - smoothstep(radius * mix(0.5, 0.0, mist), radius + 0.6, length(p - at));
    clear *= 1.0 - shape * fade * mix(0.95, 0.12 * smoothstep(4.0, 26.0, p.y), mist);
  }
  float alpha = (1.0 - clear) * qt_Opacity;
  fragColor = vec4(light.rgb * alpha, alpha);
}
