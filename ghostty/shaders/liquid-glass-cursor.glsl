// Liquid Glass Cursor — tactile material, not a neon indicator.
// Inspired by the open-source Liquid Ghost / Ghostty shader approach:
// refraction and edge light come from the existing terminal pixels, so the
// cursor feels like a small glass object sitting above the text.

#define CURSOR_RADIUS_FACTOR 0.28
#define CURSOR_REFRACTION 0.60
#define CURSOR_EDGE_OPACITY 0.46

float luminance(vec3 color) {
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

float sdRoundedRectCenter(vec2 p, vec2 halfSize, float radius) {
    vec2 q = abs(p) - (halfSize - vec2(radius));
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

float sdRoundedCursor(vec2 uv, vec2 topLeft, vec2 size) {
    vec2 center = topLeft + vec2(size.x, -size.y) * 0.5;
    vec2 local = uv - center;
    vec2 halfSize = size * 0.5;
    float radius = min(size.x, size.y) * CURSOR_RADIUS_FACTOR;
    return sdRoundedRectCenter(local, halfSize, radius);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    if (iCursorVisible.x <= 0.0) {
        fragColor = base;
        return;
    }

    vec2 currPos = iCurrentCursor.xy / iResolution.xy;
    vec2 currSize = iCurrentCursor.zw / iResolution.xy;
    vec2 center = currPos + currSize * vec2(0.5, -0.5);
    vec2 local = uv - center;

    float sdf = sdRoundedCursor(uv, currPos, currSize);
    float mask = 1.0 - smoothstep(0.0, max(texel.x, texel.y) * 1.6, sdf);
    float edge = 1.0 - smoothstep(0.0, max(texel.x, texel.y) * 3.0, abs(sdf));

    // A contrast-aware rim keeps the rounded glass cursor visible in both modes.
    vec3 cursorColor = iCurrentCursorColor.rgb;
    float backgroundLuma = luminance(iBackgroundColor);
    vec3 rimBase = backgroundLuma > 0.5 ? vec3(0.08) : vec3(1.0);
    vec3 rimColor = mix(cursorColor, rimBase, 0.34);

    // Refraction is strongest near the edge and stays inside the cursor body.
    vec2 direction = normalize(local + vec2(1e-5));
    vec2 offset = direction * texel * 2.0 * CURSOR_REFRACTION;
    vec3 refracted = texture(iChannel0, uv - offset).rgb;
    vec3 glassBody = mix(base.rgb, refracted, mask * 0.68);
    glassBody = mix(glassBody, cursorColor, mask * 0.13);

    // A quiet top-left reflection gives the rounded bar its glass volume.
    float highlight = smoothstep(-0.9, 0.15, -local.y / max(currSize.y, texel.y));
    highlight *= smoothstep(0.82, 0.08, abs(local.x) / max(currSize.x, texel.x));
    float focus = iFocus > 0 ? 1.0 : 0.55;
    glassBody += rimColor * highlight * mask * 0.10 * focus;
    glassBody = mix(glassBody, rimColor, edge * CURSOR_EDGE_OPACITY * focus);

    fragColor = vec4(clamp(glassBody, 0.0, 1.0), base.a);
}
