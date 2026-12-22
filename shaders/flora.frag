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
  float autumn;
  vec4 light;
  vec2 size;
};

const int LAYERS = 5;

vec4 petal(vec2 q, float soft, vec4 h) {
  float tip = 1.0 - 0.28 * exp(-q.x * q.x / 0.03);
  float width = 0.66 * sqrt(max(0.0, 1.0 - q.y * q.y)) * mix(0.35, 1.0, smoothstep(-1.0, 0.45, q.y));
  float shape = (1.0 - smoothstep(-soft, soft, abs(q.x) - width)) * (1.0 - smoothstep(-soft, soft, q.y - tip)) * smoothstep(-1.0 - soft, -1.0 + soft, q.y);
  vec3 color = mix(vec3(0.91, 0.50, 0.63), vec3(1.0, 0.89, 0.92), smoothstep(-1.0, 0.5, q.y + 0.4 * (h.x - 0.5)));
  color -= 0.07 * smoothstep(0.75, 1.0, cos(q.x * 26.0)) * smoothstep(0.7, -0.6, q.y);
  return vec4(color, shape);
}

vec4 leaf(vec2 q, float soft, vec4 h) {
  float teeth = 0.035 * abs(fract(q.y * 7.0) - 0.5);
  float width = 0.56 * pow(max(0.0, 1.0 - q.y * q.y), 0.85) * (1.0 - 0.3 * q.y) - teeth;
  float blade = (1.0 - smoothstep(-soft, soft, abs(q.x) - width)) * (1.0 - smoothstep(1.0 - soft, 1.0 + soft, abs(q.y)));
  float stem = (1.0 - smoothstep(0.03, 0.03 + soft, abs(q.x + 0.1 * (q.y + 1.0)))) * step(-1.45, q.y) * step(q.y, -0.9);
  vec3 gold = vec3(0.93, 0.68, 0.20), rust = vec3(0.70, 0.24, 0.10), ember = vec3(0.87, 0.42, 0.11), bark = vec3(0.46, 0.29, 0.15);
  vec3 color = h.x < 0.3 ? gold : h.x < 0.6 ? ember : h.x < 0.85 ? rust : bark;
  color = mix(color, gold, 0.35 * smoothstep(0.1, 0.5, abs(q.x)) * h.y);
  float rib = 1.0 - smoothstep(0.02, 0.05 + soft * 0.5, abs(q.x));
  float veins = smoothstep(0.82, 1.0, cos((q.y - abs(q.x) * 0.9) * 22.0));
  color *= 1.0 - 0.35 * rib - 0.16 * veins;
  return vec4(mix(bark, color, blade), max(blade, stem));
}

vec4 layer(vec2 p, int index) {
  float near = float(index) / float(LAYERS - 1);
  float cell = mix(130.0, 380.0, near);
  float gust = 160.0 * sin(time * 0.05) + 60.0 * sin(time * 0.13 + 2.0) + time * 14.0;
  p.x -= gust * (0.4 + near) - float(index) * 137.0;

  float column = floor(p.x / cell);
  vec4 lane = hash4(vec3(column, 791.0, index));
  p.y -= time * mix(20.0, 62.0, near) * (0.8 + 0.4 * lane.x) + lane.y * cell;

  vec3 id = vec3(column, floor(p.y / cell), index);
  vec4 h = hash4(id);
  vec4 k = hash4(id.yxz + 101.0);

  float swing = time * (0.7 + 0.6 * k.x) + h.z * TAU;
  vec2 center = (0.32 + 0.36 * h.xy) * cell;
  center += vec2(sin(swing) * 0.13, -abs(cos(swing)) * 0.05) * cell;
  vec2 d = p - id.xy * cell - center;

  float radius = mix(6.0, 21.0, near * near) * (0.75 + 0.5 * h.w) * (1.0 + 0.2 * beat);
  float flip = cos(time * (0.6 + 0.9 * k.y) + k.z * TAU);
  vec2 q = d * turn(h.w * TAU + 0.9 * cos(swing) + time * 0.25 * (k.y - 0.5)) / radius;
  q.x /= mix(0.28, 1.0, abs(flip));

  float soft = (0.7 + radius * 0.22 * smoothstep(0.6, 1.0, near)) / radius;
  vec4 sprite = autumn > 0.5 ? leaf(q, soft, k) : petal(q, soft, k);
  sprite.rgb *= mix(0.72, 1.0, smoothstep(-0.4, 0.6, flip)) * light.rgb;
  sprite.a *= mix(0.65, 0.95, sin(near * 2.6)) * step(k.w, amount * 1.6);
  return sprite;
}

void main() {
  vec4 sum = vec4(0.0);
  for (int i = LAYERS - 1; i >= 0; i--) {
    vec4 s = layer(qt_TexCoord0 * size, i);
    sum += vec4(s.rgb * s.a, s.a) * (1.0 - sum.a);
  }
  fragColor = sum * qt_Opacity;
}
