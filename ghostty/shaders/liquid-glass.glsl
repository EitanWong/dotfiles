// Subtle glass edge lighting. Native blur supplies the actual glass material.
// Single texture sample: glyph position, sharpness and alpha remain unchanged.
void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 base = texture(iChannel0, uv);
    float delta = length(base.rgb - iBackgroundColor);
    float surface = 1.0 - smoothstep(0.01, 0.06, delta);
    float dark = 1.0 - smoothstep(0.2, 0.7,
        dot(iBackgroundColor, vec3(0.2126, 0.7152, 0.0722)));
    vec2 edge = min(uv, 1.0 - uv);
    float rim = 1.0 - smoothstep(0.0, 0.018, min(edge.x, edge.y));
    vec3 tint = mix(vec3(0.10, 0.30, 0.58), vec3(1.0), dark);
    fragColor = vec4(mix(base.rgb, tint, rim * surface * 0.025), base.a);
}
