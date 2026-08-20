// Liquid Glass — restrained material response for Ghostty.
// The shader keeps terminal text crisp and adds only a soft, animated glass
// sheen, edge reflection, and sub-pixel refraction.

float luminance(vec3 color) {
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // The refraction is intentionally tiny: the material should be felt,
    // never noticed as distortion while reading code.
    float curve = sin(uv.y * 10.0 + iTime * 0.16) * 0.45;
    vec2 refractOffset = vec2(texel.x * curve, texel.y * curve * 0.18);
    vec3 refracted = texture(iChannel0, uv + refractOffset).rgb;

    float lightness = luminance(base.rgb);
    float darkMode = 1.0 - smoothstep(0.18, 0.42, lightness);
    vec3 glassHighlight = mix(vec3(1.0), vec3(0.72), darkMode);

    // A slow, broad specular pass creates the Liquid Glass sweep.
    float sweep = smoothstep(0.0, 0.18, sin(uv.x * 2.4 - iTime * 0.10) * 0.5 + 0.5);
    sweep *= smoothstep(0.16, 0.52, uv.y) * (1.0 - smoothstep(0.72, 0.96, uv.y));

    // Rounded-window edge reflection, kept below text contrast.
    vec2 edgeDistance = min(uv, 1.0 - uv);
    float edge = 1.0 - smoothstep(0.0, 0.035, min(edgeDistance.x, edgeDistance.y));
    vec3 edgeLight = glassHighlight * edge * 0.035;

    vec3 material = mix(base.rgb, refracted, 0.035);
    material += glassHighlight * sweep * 0.018 + edgeLight;
    fragColor = vec4(clamp(material, 0.0, 1.0), base.a);
}
