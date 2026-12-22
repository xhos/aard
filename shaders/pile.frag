#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float lift;
  float radius;
  float seed;
  float depth;
  float hole;
  float holeX;
  float time;
  vec4 light;
  vec4 shade;
  vec2 size;
};

float mass(float x) {
  float gap = exp(-pow(abs(x - holeX) / (34.0 + 10.0 * noise(vec2(x / 6.0, seed))), 4.0));
  return depth * (1.0 - hole * gap);
}

vec3 drift(float x) {
  float inset = clamp(min(x, size.x - x), 0.0, radius);
  float edge = radius - sqrt(radius * radius - (radius - inset) * (radius - inset));
  float taper = sqrt(smoothstep(2.5, radius * 1.3, min(x, size.x - x)));
  float u = x + seed;
  float load = mass(x);
  float mound = smoothstep(0.25, 0.75, noise(vec2(u / 52.0, 1.5)));
  float drape = smoothstep(0.35, 0.95, noise(vec2(u / 34.0, 9.5)));
  float heap = 2.4 + 8.0 * mound + 1.8 * noise(vec2(u / 15.0, 5.5));
  float hang = 1.2 + 10.0 * drape * drape + 1.6 * noise(vec2(u / 10.0, 13.5));
  return vec3(edge - heap * taper * pow(load, 0.8), edge + hang * taper * smoothstep(0.1, 1.0, load), edge);
}

void main() {
  vec2 p = qt_TexCoord0 * size - vec2(0.0, lift);
  vec3 here = drift(p.x);
  float slope = (drift(p.x + 2.0).x - drift(p.x - 2.0).x) / 4.0;

  float fuzz = (noise(p * 1.7 + seed) - 0.5) * 1.1;
  float snow = smoothstep(here.x - 0.6, here.x + 0.6, p.y + fuzz) * (1.0 - smoothstep(here.y - 0.6, here.y + 0.6, p.y + fuzz * 0.5));
  snow *= smoothstep(0.0, 0.1, mass(p.x));
  float body = clamp((p.y - here.x) / max(here.y - here.x, 0.001), 0.0, 1.0);

  vec3 color = mix(light.rgb, shade.rgb, smoothstep(0.3, 1.05, body));
  color -= clamp(slope, -0.4, 0.6) * vec3(0.20, 0.15, 0.09);
  color -= (noise(p / vec2(9.0, 3.5) + seed) - 0.5) * vec3(0.10, 0.08, 0.05);
  color += (hash(floor(p * 1.5) + seed) - 0.5) * 0.045;
  color = clamp(color, 0.0, 1.0);

  float shadow = 0.5 * exp(-max(p.y - here.y, 0.0) / 3.5) * step(here.z, p.y) * step(2.5, min(p.x, size.x - p.x)) * smoothstep(0.0, 0.3, mass(p.x));

  vec2 facet = floor(p / 5.0);
  float pick = hash(facet + seed);
  float twinkle = pow(max(0.0, sin(time * (0.5 + pick) + pick * 900.0)), 30.0) * step(0.8, hash(facet * 1.7 + seed));
  vec2 ray = abs(p - (facet + 0.5) * 5.0);
  float glint = twinkle * snow * (exp(-dot(ray, ray) * 1.6) + 0.5 * exp(-ray.x * 3.5 - ray.y * 0.7) + 0.5 * exp(-ray.y * 3.5 - ray.x * 0.7));
  color = min(color + glint, 1.0);
  float alpha = snow + shadow * (1.0 - snow);
  fragColor = vec4(color * snow, alpha) * qt_Opacity;
}
