float myHash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 437108.104103);
}

void mainImage(out vec4 fragColor,in vec2 fragCoord)
{
    vec2 uv = fragCoord/iResolution.xy;

    //Back baseColor
    vec2 uv1 = uv * 80.0;
    vec2 uv2 = abs(fract(uv1)-0.2);

    //Wave Information
    float wave = texture(iChannel0,vec2(uv.x,0.75)).r;
    float line = smoothstep(0.04,0.01,abs(uv.y*sin(iTime)*0.5));

    float flash = myHash(floor(uv1)*iTime);

    vec4 bgColor = (uv2.x > 0.4 || uv2.y > 0.4 || uv2.y > flash ) ? 
    vec4(0.95,0.95,0.9,1.0) : vec4(1.0,1.0-uv.x-0.2,1.0-uv.x,1.0);
    fragColor = bgColor;

    //fragColor *= finalColor; 
}