#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float depth;
  float seed;
  float time;
  vec4 light;
  vec4 shade;
  vec2 size;
};

float surface(float x) {
  float u = x + seed;
  float ends = exp(-x / 46.0) + exp(-(size.x - x) / 60.0);
  float dunes = 0.05 + 0.75 * noise(vec2(u / 190.0, 2.5)) + 0.25 * noise(vec2(u / 70.0, 6.5)) + 0.06 * noise(vec2(u / 17.0, 11.5));
  return size.y - depth * (size.y - 8.0) * min(1.0, 0.12 + 0.75 * dunes * dunes + 0.5 * ends);
}

void main() {
  vec2 p = qt_TexCoord0 * size;
  float top = surface(p.x);
  float slope = (surface(p.x + 3.0) - surface(p.x - 3.0)) / 6.0;
  float fuzz = (noise(p * 1.7 + seed) - 0.5) * 1.2;
  float snow = smoothstep(top - 0.6, top + 0.6, p.y + fuzz) * smoothstep(0.0, 0.1, depth);

  float under = clamp((p.y - top) / (size.y * 0.75), 0.0, 1.0);
  vec3 color = mix(light.rgb, shade.rgb, 0.85 * smoothstep(0.0, 1.0, under));
  color -= clamp(slope, -0.5, 0.7) * exp(-max(0.0, p.y - top) / 16.0) * vec3(0.24, 0.18, 0.10);
  color -= (noise(vec2(p.x / 60.0, (p.y - top) / 5.0) + seed) - 0.5) * vec3(0.09, 0.07, 0.04);
  color += (hash(floor(p * 1.5) + seed) - 0.5) * 0.045;

  vec2 facet = floor(p / 5.0);
  float pick = hash(facet + seed);
  float twinkle = pow(max(0.0, sin(time * (0.5 + pick) + pick * 900.0)), 30.0) * step(0.86, hash(facet * 1.7 + seed));
  vec2 ray = abs(p - (facet + 0.5) * 5.0);
  color += twinkle * (exp(-dot(ray, ray) * 1.6) + 0.5 * exp(-ray.x * 3.5 - ray.y * 0.7) + 0.5 * exp(-ray.y * 3.5 - ray.x * 0.7));

  fragColor = vec4(clamp(color, 0.0, 1.0) * snow, snow) * qt_Opacity;
}
