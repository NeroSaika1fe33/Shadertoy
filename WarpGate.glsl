// sounds from @JennySchub, ty :D !!

// sphere warp... sphwarp
// p.z is modulated

void mainImage(out vec4 o, vec2 u) {
    float i,a,d,s;
    vec3  p,r = iResolution;
    for(o*=i; i++<1e2;
        d += s = .001+abs(s) * .3,
        o += 1./s)
        for (p = vec3((u+u-r.xy)/r.y * d, (d - 60.) * abs(tanh((0.1+mod(iTime/4.0,0.1)))*.2)*.4),
            s = length(p) - 4.,
            a = 4.; a < 16.; a += a)
            s += abs(dot(sin(p * a*a), .1+p-p)) / a;
    o = tanh(vec4(9,2,5,0)*o/4e4);
}
