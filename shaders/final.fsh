#version 120
uniform sampler2D colortex0;
varying vec2 texcoord;

// Конфигурация стиля "старых игр"
const float COLOR_LEVELS = 6.0;         // ограниченная палитра
const float PIXEL_SCALE = 0.001;        // лёгкая пикселизация
const float RGB_SHIFT = 0.0008;         // минимальный CRT эффект
const float SCANLINE_INTENSITY = 0.03;  // слабые scanlines
const float VIGNETTE_INTENSITY = 0.15;  // виньетка по краям
const float CONTRAST = 1.2;             // чуть выше контраст

// Постеризация
vec3 posterize(vec3 color, float levels) {
    return floor(color * levels) / levels;
}

// Виньетка
float vignette(vec2 uv, float intensity) {
    vec2 center = uv - vec2(0.5);
    float len = length(center);
    return 1.0 - smoothstep(0.4, 0.5, len) * intensity;
}

// Усиление контраста
vec3 adjustContrast(vec3 color, float contrast) {
    return clamp((color - 0.5) * contrast + 0.5, 0.0, 1.0);
}

void main() {
    // Лёгкая пикселизация
    vec2 uv = floor(texcoord / PIXEL_SCALE) * PIXEL_SCALE;

    // RGB-смещение
    vec3 col;
    col.r = texture2D(colortex0, uv + vec2(RGB_SHIFT, 0.0)).r;
    col.g = texture2D(colortex0, uv).g;
    col.b = texture2D(colortex0, uv + vec2(-RGB_SHIFT, 0.0)).b;

    // Постеризация для ретро-палитры
    col = posterize(col, COLOR_LEVELS);

    // Усиление контраста
    col = adjustContrast(col, CONTRAST);

    // Сканлайны
    float scan = sin(texcoord.y * 800.0) * SCANLINE_INTENSITY;
    col -= scan;

    // Виньетка
    col *= vignette(texcoord, VIGNETTE_INTENSITY);

    gl_FragColor = vec4(col, 1.0);
}
