#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;

out vec4 fragColor;

// Pseudo-random hash
float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

// 2D Value Noise
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Fractal Brownian Motion (3 octaves for high 60fps performance)
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.55;
    mat2 rot = mat2(0.877, 0.479, -0.479, 0.877);
    for (int i = 0; i < 3; i++) {
        v += a * noise(p);
        p = rot * p * 2.0 + vec2(8.5);
        a *= 0.5;
    }
    return v;
}

void main() {
    vec2 uv = FlutterFragCoord().xy / uSize;

    // 1. Soft feathered horizontal edge falloff (Gaussian curve: seamless blend into island rock)
    float horizDist = abs(uv.x - 0.5) * 2.0;
    float horizFalloff = exp(-horizDist * horizDist * 3.8);

    // 2. Vertical entrance & exit softness
    float topIn = smoothstep(0.0, 0.18, uv.y);
    float bottomOut = smoothstep(1.0, 0.72, uv.y);
    float streamMask = horizFalloff * topIn;

    // 3. Dual-layer organic downward water streams
    float speed1 = uTime * 2.4;
    float speed2 = uTime * 3.8;
    vec2 streamUV1 = vec2(uv.x * 3.2, uv.y * 6.5 - speed1);
    vec2 streamUV2 = vec2(uv.x * 5.0, uv.y * 11.0 - speed2);

    float n1 = fbm(streamUV1);
    float n2 = fbm(streamUV2);
    float combinedNoise = (n1 * 0.6) + (n2 * 0.4);

    // 4. Foam ripples and sparkling highlights
    float foam = smoothstep(0.48, 0.82, combinedNoise);

    // 5. Rich aquatic palette
    vec3 deepCyan = vec3(0.05, 0.65, 0.62);
    vec3 shallowAqua = vec3(0.35, 0.98, 0.88);
    vec3 pureFoam = vec3(1.0, 1.0, 1.0);

    vec3 waterColor = mix(deepCyan, shallowAqua, n1);
    waterColor = mix(waterColor, pureFoam, foam * 0.9);

    // 6. Volumetric splash mist at the bottom plunge pool
    float bottomZone = smoothstep(0.60, 1.0, uv.y);
    vec2 mistCoord = vec2(uv.x * 3.5, uv.y * 2.5 - uTime * 0.7);
    float mistNoise = fbm(mistCoord);
    float mistAlpha = bottomZone * mistNoise * 0.75;

    // 7. Overall alpha with gentle feathering
    float waterAlpha = streamMask * (0.35 + foam * 0.45) * bottomOut;
    float finalAlpha = clamp(waterAlpha + mistAlpha * horizFalloff, 0.0, 0.78);

    // Premultiplied alpha output
    fragColor = vec4(waterColor * finalAlpha, finalAlpha);
}
