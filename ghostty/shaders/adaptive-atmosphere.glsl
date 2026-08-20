// Adaptive Atmosphere — a restrained, theme-aware terminal finish.
// It derives the glow from the pixels already rendered by Ghostty, so the
// Catppuccin Latte/Mocha pair remains visually synchronized with macOS.

float luminance(vec3 color) {
    return dot(color, vec3(0.2126, 0.7152, 0.0722));
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;
    vec4 base = texture(iChannel0, uv);

    // A small neighborhood sample creates a soft halo around bright glyphs,
    // while the luminance gate prevents dark backgrounds from turning gray.
    vec3 north = texture(iChannel0, uv + vec2(0.0, texel.y * 2.0)).rgb;
    vec3 south = texture(iChannel0, uv - vec2(0.0, texel.y * 2.0)).rgb;
    vec3 east  = texture(iChannel0, uv + vec2(texel.x * 2.0, 0.0)).rgb;
    vec3 west  = texture(iChannel0, uv - vec2(texel.x * 2.0, 0.0)).rgb;
    vec3 neighborhood = (north + south + east + west) * 0.25;

    float edge = max(luminance(neighborhood) - 0.34, 0.0);
    float localContrast = max(luminance(base.rgb) - luminance(neighborhood), 0.0);
    vec3 halo = max(neighborhood - vec3(0.08), vec3(0.0)) * edge * 0.16;
    vec3 lifted = base.rgb + halo + base.rgb * localContrast * 0.035;

    // Gentle edge vignette keeps the center crisp and gives the glass window
    // a quieter frame without changing the active theme's hue.
    vec2 centered = uv * 2.0 - 1.0;
    float vignette = 1.0 - smoothstep(0.58, 1.18, length(centered)) * 0.055;

    fragColor = vec4(clamp(lifted * vignette, 0.0, 1.0), base.a);
}
