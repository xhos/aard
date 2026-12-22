#version 440
#extension GL_GOOGLE_include_directive : enable
#include "common.glsl"

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
  mat4 qt_Matrix;
  float qt_Opacity;
  float time;
  float beat;
  float amount;
  vec4 light;
  vec2 size;
};

const int LAYERS = 7;

float layer(vec2 p, int index) {
  float near = float(index) / float(LAYERS - 1);
  float cell = mix(64.0, 330.0, near * near) * mix(1.3, 0.7, amount);
  float gust = 90.0 * sin(time * 0.05) + 35.0 * sin(time * 0.13 + 2.0);
  p.x -= gust * (0.3 + near) - float(index) * 137.0;

  float column = floor(p.x / cell);
  vec4 lane = hash4(vec3(column, 791.0, index));
  p.y -= time * mix(16.0, 85.0, near) * (0.8 + 0.4 * lane.x) + lane.y * cell;

  vec3 id = vec3(column, floor(p.y / cell), index);
  vec4 h = hash4(id);
  vec4 k = hash4(id.yxz + 101.0);

  vec2 center = (0.28 + 0.44 * h.xy) * cell;
  center.x += sin(time * (0.5 + k.x) + h.z * TAU) * cell * 0.1;
  vec2 d = p - id.xy * cell - center;

  float radius = mix(0.9, 7.0, near * near) * (0.65 + 0.7 * h.w) * (1.0 + 0.4 * beat);
  float spin = time * (k.y - 0.5) + h.z * TAU;
  d *= turn(spin);
  d.x *= 1.0 + 0.35 * k.x;

  float blur = 0.7 + radius * mix(0.5, 1.2, smoothstep(0.55, 1.0, near));
  float shape = 1.0 - smoothstep(radius - blur * 0.5, radius + blur, length(d));
  return shape * mix(0.55, 0.9, sin(near * 3.14159)) * (0.6 + 0.4 * k.z) * step(k.w, amount * 1.6);
}

void main() {
  float clear = 1.0;
  for (int i = 0; i < LAYERS; i++)
    clear *= 1.0 - layer(qt_TexCoord0 * size, i);
  float alpha = (1.0 - clear) * qt_Opacity;
  fragColor = vec4(light.rgb * alpha, alpha);
}
