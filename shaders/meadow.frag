#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float time;
  float amount;
  float beat;
  float night;
  vec4 light;
  vec2 size;
};

vec4 firefly(vec2 p, float cell, float index) {
  p += index * vec2(171.0, 93.0);
  vec2 id = floor(p / cell);
  vec4 h = hash4(vec3(id, index));
  vec4 k = hash4(vec3(id.yx, index + 50.0));
  float t = time * (0.25 + 0.25 * h.w) + h.z * TAU;
  vec2 center = (0.42 + 0.16 * h.xy) * cell + vec2(sin(t) + 0.5 * sin(t * 2.3 + k.x * TAU), cos(t * 0.8) + 0.4 * sin(t * 1.9)) * cell * 0.13;
  float d = length(p - id * cell - center);
  float pulse = pow(0.5 + 0.5 * sin(time * (0.9 + 0.8 * k.y) + k.z * TAU), 3.0) * (1.0 + 0.8 * beat);
  float near = 0.6 + 0.8 * h.w;
  float glow = pulse * (1.2 * exp(-d * d / (9.0 * near)) + 0.5 * exp(-d * d / (90.0 * near)) + 0.12 * exp(-d * d / 420.0));
  vec3 color = mix(vec3(0.72, 1.0, 0.32), vec3(1.0, 0.84, 0.36), k.x);
  return vec4(color, 0.55) * glow * step(k.w, amount * 1.7);
}

float mote(vec2 p, float cell, float index) {
  p += vec2(-time * (6.0 + 5.0 * index), time * (3.0 + 2.0 * index) + 14.0 * sin(time * 0.2 + index)) + index * 211.0;
  vec2 id = floor(p / cell);
  vec4 h = hash4(vec3(id, index + 9.0));
  vec2 center = (0.3 + 0.4 * h.xy) * cell + sin(time * 0.6 + h.zw * TAU) * cell * 0.12;
  float radius = 0.8 + 2.2 * h.w * h.w;
  float glimmer = 0.45 + 0.55 * sin(time * (0.4 + h.x) + h.y * TAU);
  return (1.0 - smoothstep(radius * 0.4, radius + 1.2, length(p - id * cell - center))) * glimmer * step(h.z, amount * 1.6);
}

void main() {
  vec2 p = qt_TexCoord0 * size;
  vec4 bugs = firefly(p, 190.0, 0.0) * 0.7 + firefly(p, 260.0, 1.0) + firefly(p, 350.0, 2.0) + firefly(p, 230.0, 3.0) * 0.85;
  float dust = min(1.0, mote(p, 90.0, 0.0) + mote(p, 140.0, 1.0) + mote(p, 210.0, 2.0)) * 0.75;
  vec4 day = vec4(vec3(1.0, 0.93, 0.72) * light.rgb, 1.0) * dust;
  fragColor = clamp(mix(day, bugs, night), 0.0, 1.0) * qt_Opacity;
}
