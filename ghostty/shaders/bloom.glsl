// Apple Liquid Glass Bloom.
// The pass only lifts bright pixels above the active terminal background.
// Dark text on the light appearance is never blurred into a white halo.

float luminance(vec3 color) {
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    vec3 blur = base.rgb * 0.36;
    blur += texture(iChannel0, uv + vec2(texel.x, 0.0)).rgb * 0.12;
    blur += texture(iChannel0, uv - vec2(texel.x, 0.0)).rgb * 0.12;
    blur += texture(iChannel0, uv + vec2(0.0, texel.y)).rgb * 0.12;
    blur += texture(iChannel0, uv - vec2(0.0, texel.y)).rgb * 0.12;
    blur += texture(iChannel0, uv + texel).rgb * 0.04;
    blur += texture(iChannel0, uv - texel).rgb * 0.04;
    blur += texture(iChannel0, uv + vec2(texel.x, -texel.y)).rgb * 0.04;
    blur += texture(iChannel0, uv + vec2(-texel.x, texel.y)).rgb * 0.04;

    float backgroundLuma = luminance(iBackgroundColor);
    float bright = smoothstep(backgroundLuma + 0.10, backgroundLuma + 0.34, luminance(blur));
    vec3 aboveBackground = max(blur - iBackgroundColor, vec3(0.0));
    float focus = iFocus > 0 ? 1.0 : 0.55;
    vec3 result = base.rgb + aboveBackground * bright * (0.055 * focus);

    fragColor = vec4(clamp(result, 0.0, 1.0), base.a);
}
