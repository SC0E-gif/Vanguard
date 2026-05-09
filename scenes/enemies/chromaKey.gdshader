shader_type canvas_item;
render_mode unshaded;  // Optional: good for UI/sprites

// How close a color needs to be to pure magenta to be removed
uniform float tolerance : hint_range(0.0, 1.0) = 0.01;

void fragment() {
    vec4 tex_color = texture(TEXTURE, UV);
    
    // Calculate distance from pure magenta
    vec3 magenta = vec3(1.0, 0.0, 1.0);
    float dist = distance(tex_color.rgb, magenta);
    
    // Make it transparent if close enough to magenta
    if (dist < tolerance) {
        tex_color.a = 0.0;
    }
    
    COLOR = tex_color;
}