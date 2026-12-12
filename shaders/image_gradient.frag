#version 460 core

#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uMeshHeight;
// Anchor colors in OKLab.
uniform vec3 uTopLeft;
uniform vec3 uTopCenter;
uniform vec3 uTopRight;
uniform vec3 uCenterLeft;
uniform vec3 uCenterCenter;
uniform vec3 uCenterRight;
uniform vec3 uBottomLeft;
uniform vec3 uBottomCenter;
uniform vec3 uBottomRight;

out vec4 fragColor;

// How far each anchor moves toward the average of its column.
const float kSoften = 0.5;

// Width of the edge fade, as the sigma of a Gaussian blur.
const float kEdgeFade = 25.0;

// Smoothstep between neighboring anchors keeps the slope continuous across cell edges, so no blur is needed.
vec3 blend(vec3 start, vec3 middle, vec3 end, float t) {
  return t < 0.5
      ? mix(start, middle, smoothstep(0.0, 1.0, t * 2.0))
      : mix(middle, end, smoothstep(0.0, 1.0, t * 2.0 - 1.0));
}

vec3 srgbFromOklab(vec3 lab) {
  vec3 lms = vec3(
    lab.x + 0.3963377774 * lab.y + 0.2158037573 * lab.z,
    lab.x - 0.1055613458 * lab.y - 0.0638541728 * lab.z,
    lab.x - 0.0894841775 * lab.y - 1.2914855480 * lab.z
  );
  lms = lms * lms * lms;
  vec3 rgb = clamp(vec3(
    4.0767416621 * lms.x - 3.3077115913 * lms.y + 0.2309699292 * lms.z,
    -1.2684380046 * lms.x + 2.6097574011 * lms.y - 0.3413193965 * lms.z,
    -0.0041960863 * lms.x - 0.7034186147 * lms.y + 1.7076147010 * lms.z
  ), 0.0, 1.0);
  return mix(12.92 * rgb, 1.055 * pow(rgb, vec3(1.0 / 2.4)) - 0.055, step(0.0031308, rgb));
}

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

// Coverage of [0, extent] after a Gaussian blur of kEdgeFade, using a logistic approximation of the normal CDF.
float coverage(float t, float extent) {
  float k = 1.702 / kEdgeFade;
  return 1.0 / (1.0 + exp(-k * t)) - 1.0 / (1.0 + exp(-k * (t - extent)));
}

void main() {
  vec2 position = FlutterFragCoord().xy;
  float x = clamp(position.x / uSize.x, 0.0, 1.0);
  // The top and middle rows sit at 0 and 0.5 of uMeshHeight; the bottom row sits at the canvas bottom when the canvas
  // is taller.
  float middle = uMeshHeight * 0.5;
  float y = position.y < middle
      ? position.y / uMeshHeight
      : 0.5 + 0.5 * min((position.y - middle) / (max(uSize.y, uMeshHeight) - middle), 1.0);

  vec3 meanLeft = (uTopLeft + uCenterLeft + uBottomLeft) / 3.0;
  vec3 meanCenter = (uTopCenter + uCenterCenter + uBottomCenter) / 3.0;
  vec3 meanRight = (uTopRight + uCenterRight + uBottomRight) / 3.0;

  // The anchors arrive in OKLab, so blends between different hues stay clean instead of passing through gray or brown.
  vec3 lab = blend(
    blend(mix(uTopLeft, meanLeft, kSoften), mix(uTopCenter, meanCenter, kSoften), mix(uTopRight, meanRight, kSoften), x),
    blend(mix(uCenterLeft, meanLeft, kSoften), mix(uCenterCenter, meanCenter, kSoften), mix(uCenterRight, meanRight, kSoften), x),
    blend(mix(uBottomLeft, meanLeft, kSoften), mix(uBottomCenter, meanCenter, kSoften), mix(uBottomRight, meanRight, kSoften), x),
    y
  );
  vec3 color = srgbFromOklab(lab);

  float alpha = coverage(position.x, uSize.x) * coverage(position.y, uSize.y);

  // 40% black overlay across the whole canvas, then +/-1 level of triangular dither so the 8-bit output doesn't band.
  float dither = (hash(position) + hash(position + 17.31) - 1.0) / 255.0;
  fragColor = vec4(color * 0.6 * alpha + dither, 1.0 - 0.6 * (1.0 - alpha));
}
