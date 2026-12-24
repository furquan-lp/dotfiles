#version 330
#ifndef RESIZE_MARGIN
#define RESIZE_MARGIN 5.0
#endif

in vec2 texcoord;
uniform sampler2D tex;
vec4 default_post_processing(vec4 color);

// Hide the paint while keeping the resize target for IceWM or GTK.
vec4 window_shader() {
    vec2 size = textureSize(tex, 0);
    vec2 edge = min(texcoord, size - texcoord);
    if (min(edge.x, edge.y) < RESIZE_MARGIN)
        return vec4(0.0);
    return default_post_processing(texture(tex, texcoord / size));
}
