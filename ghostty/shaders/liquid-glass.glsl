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

    // Keep glyph edges stable while making the material legible at a glance.
    float curve = sin(uv.y * 10.0 + iTime * 0.16) * 0.70;
    vec2 refractOffset = vec2(texel.x * curve, texel.y * curve * 0.18);
    vec3 refracted = texture(iChannel0, uv + refractOffset).rgb;

    float backgroundLuma = luminance(iBackgroundColor);
    float darkMode = 1.0 - smoothstep(0.18, 0.42, backgroundLuma);
    vec3 glassHighlight = mix(vec3(0.10, 0.30, 0.58), vec3(1.0), darkMode);
    float backgroundDelta = abs(luminance(base.rgb) - backgroundLuma);
    float surfaceMask = 1.0 - smoothstep(0.08, 0.34, backgroundDelta);
    float focus = iFocus > 0 ? 1.0 : 0.55;

    // A slow, broad specular pass creates the Liquid Glass sweep.
    float sweep = smoothstep(0.0, 0.18, sin(uv.x * 2.4 - iTime * 0.10) * 0.5 + 0.5);
    sweep *= smoothstep(0.16, 0.52, uv.y) * (1.0 - smoothstep(0.72, 0.96, uv.y));

    // Rounded-window edge reflection, kept below text contrast.
    vec2 edgeDistance = min(uv, 1.0 - uv);
    float edge = 1.0 - smoothstep(0.0, 0.035, min(edgeDistance.x, edgeDistance.y));
    vec3 edgeLight = glassHighlight * edge * 0.070 * focus;

    vec3 material = mix(base.rgb, refracted, 0.065);
    material += glassHighlight * sweep * surfaceMask * 0.035 * focus + edgeLight;
    fragColor = vec4(clamp(material, 0.0, 1.0), base.a);
}
