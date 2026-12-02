vec4 checkerboard(vec2 uv) {
    vec2 q = uv * 20.0;
    if (int(q.x) % 2 == int(q.y) % 2)
        return vec4(1.0);
    else
        return vec4(0.8);
}

void mainImage( out vec4 fragColor, in vec2 fragCoord)
{
        vec2 uv = 2.0 * fragCoord.xy / iResolution.xy;
        fragColor = checkerboard(uv);
}