#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform vec2 uPointer;
uniform float uRadius;
uniform float uIntensity;
uniform float uTime;

out vec4 fragColor;

void main() {
    vec2 pos = FlutterFragCoord().xy;
    if (uIntensity <= 0.01 || uRadius <= 1.0) {
        fragColor = vec4(0.0);
        return;
    }

    vec2 delta = pos - uPointer;
    float dist = length(delta);

    // Smooth circular falloff inside lens + thin luminous refractive rim
    float inside = 1.0 - smoothstep(uRadius * 0.68, uRadius, dist);
    float rimBand = exp(-pow((dist - uRadius * 0.88) / (uRadius * 0.09), 2.0));

    // Geometric wireframe/starlight micro-grid revealed inside touched lens
    vec2 grid = abs(fract((pos + vec2(uTime * 18.0, -uTime * 12.0)) / 18.0) - 0.5);
    float lineMask = 1.0 - smoothstep(0.03, 0.10, min(grid.x, grid.y));

    // Iridescent cyan-gold-violet shimmer along lens perimeter
    float angle = atan(delta.y, delta.x) + uTime * 2.2;
    vec3 gold = vec3(1.0, 0.88, 0.30);
    vec3 cyan = vec3(0.22, 0.82, 1.0);
    vec3 violet = vec3(0.75, 0.52, 1.0);
    vec3 rimColor = mix(cyan, gold, 0.5 + 0.5 * sin(angle));
    rimColor = mix(rimColor, violet, 0.35 + 0.35 * cos(angle * 1.5));

    vec3 innerFill = mix(vec3(1.0, 0.98, 0.86), cyan, 0.35);
    vec3 combined = innerFill * (0.14 + 0.22 * lineMask) * inside + rimColor * rimBand * 0.72;
    float alpha = clamp((inside * (0.16 + 0.20 * lineMask) + rimBand * 0.58) * uIntensity, 0.0, 0.82);

    fragColor = vec4(combined * alpha, alpha);
}
