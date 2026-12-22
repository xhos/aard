#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float time;
  float rain;
  float snow;
  float fog;
  float cover;
  float storm;
  float day;
  vec4 light;
  vec2 size;
};

float drops(vec2 p, float cell, float speed, float index) {
  p.x += p.y * -0.16 + index * 31.0;
  float column = floor(p.x / cell);
  vec4 lane = hash4(vec3(column, 17.0, index));
  p.y -= time * speed * (0.85 + 0.3 * lane.x) + lane.y * 190.0;
  vec4 h = hash4(vec3(column, floor(p.y / 190.0), index));
  float along = (mod(p.y, 190.0) - h.y * 140.0) / (12.0 + 20.0 * h.z);
  float across = abs(mod(p.x, cell) - (0.2 + 0.6 * h.x) * cell);
  return smoothstep(0.0, 1.0, along) * step(along, 1.0) * (1.0 - smoothstep(0.3, 1.0, across)) * step(h.w, rain);
}

float flakes(vec2 p, float cell, float speed, float index) {
  p.x += 10.0 * sin(time * 0.3 + index) + index * 31.0;
  float column = floor(p.x / cell);
  p.y -= time * speed * (0.8 + 0.4 * hash(vec2(column, index))) + column * 37.0;
  vec4 h = hash4(vec3(column, floor(p.y / cell), index));
  vec2 center = (0.25 + 0.5 * h.xy) * cell + vec2(sin(time * (0.6 + h.z) + h.w * TAU) * cell * 0.12, 0.0);
  float radius = (0.5 + 1.1 * h.z) * (1.0 + 0.4 * index);
  return (1.0 - smoothstep(radius * 0.5, radius + 0.8, length(mod(p, cell) - center))) * step(h.w, snow);
}

void main() {
  vec2 p = qt_TexCoord0 * size;
  float fall = qt_TexCoord0.y;

  vec3 clear = mix(vec3(0.05, 0.09, 0.24), vec3(0.16, 0.42, 0.74), day);
  vec3 dull = mix(vec3(0.10, 0.12, 0.17), vec3(0.34, 0.39, 0.46), day);
  vec3 color = mix(clear, dull, cover) * light.rgb;
  float alpha = mix(0.75, 0.1, smoothstep(0.0, 0.95, fall));

  vec2 grid = floor(p / 15.0);
  vec4 h = hash4(vec3(grid, 3.0));
  float star = 1.0 - smoothstep(0.2, 0.5 + 0.8 * h.z, length(p - (grid + 0.2 + 0.6 * h.xy) * 15.0));
  star *= step(h.w, 0.3) * (0.55 + 0.45 * sin(time * (0.6 + 1.6 * h.z) + h.x * TAU));
  star *= (1.0 - day) * (1.0 - cover) * (1.0 - smoothstep(0.3, 0.9, fall));

  float sun = exp(-length((p - vec2(size.x - 40.0, 78.0)) / 74.0)) * day * (1.0 - cover);

  float bank = fbm(p / vec2(95.0, 42.0) + vec2(time * 0.03, 0.0));
  float cloud = smoothstep(0.38, 0.8, bank) * cover * (1.0 - smoothstep(0.25, 0.85, fall)) * 0.34;
  float haze = smoothstep(0.25, 0.8, fbm(p / vec2(150.0, 34.0) + vec2(time * 0.05, bank))) * fog * mix(0.2, 0.42, fall);

  float wet = drops(p, 11.0, 330.0, 0.0) * 0.28 + drops(p, 19.0, 470.0, 1.0) * 0.4;
  float white = flakes(p, 17.0, 16.0, 0.0) * 0.5 + flakes(p, 29.0, 25.0, 1.0) * 0.75;

  float beat = floor(time / 5.0), since = mod(time, 5.0) - 2.0 * hash(vec2(beat, 4.0));
  float flash = step(0.0, since) * exp(-since * 9.0) + step(0.22, since) * 0.7 * exp(-(since - 0.22) * 6.0);
  flash *= storm * step(0.35, hash(vec2(beat, 8.0))) * mix(0.75, 0.15, fall);

  float glow = clamp(star + cloud + haze + wet + white + flash, 0.0, 1.0);
  vec4 sky = vec4(color * alpha, alpha);
  sky += vec4(vec3(1.0, 0.78, 0.42), 0.6) * sun * 0.55 * (1.0 - sky * 0.5);
  sky = mix(sky, vec4(mix(vec3(0.86, 0.91, 1.0), light.rgb, 0.5), 1.0), glow);
  fragColor = clamp(sky, 0.0, 1.0) * qt_Opacity;
}
