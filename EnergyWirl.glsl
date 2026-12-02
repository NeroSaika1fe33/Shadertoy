#define PI 3.1415926535
#define TAU 2.0*PI
#define u_speed .8
#define u_swirl .8
#define u_energy .75

//back
vec3 nightBackground(vec2 uv)
{
   vec3 col = vec3(0.0,0.4-abs(length(uv)),0.7-abs(length(uv)));
   return col;
}

//rotate matrix
mat2 PolarRotate(float theta)
{
    return mat2(cos(theta),-sin(theta),
                sin(theta),cos(theta)
                );
}
// hash 3d
float random3(vec3 p)
{
    p = fract(p * 0.1031);
    p += dot(p, p.zyx + 31.32);
    return fract((p.x + p.y) * p.z);
}

//3dnoise
float noise3(vec3 p)
{
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);

    float n0 = mix(
        mix(random3(i + vec3(0.0, 0.0, 0.0)), random3(i + vec3(1.0, 0.0, 0.0)), u.x),
        mix(random3(i + vec3(0.0, 1.0, 0.0)), random3(i + vec3(1.0, 1.0, 0.0)), u.x),
        u.y
    );

    float n1 = mix(
        mix(random3(i + vec3(0.0, 0.0, 1.0)), random3(i + vec3(1.0, 0.0, 1.0)), u.x),
        mix(random3(i + vec3(0.0, 1.0, 1.0)), random3(i + vec3(1.0, 1.0, 1.0)), u.x),
        u.y
    );

    return mix(n0, n1, u.z);
}

// fbm
float field3(vec3 p, int octaves)
{
    float value = 0.0;
    float amplitude = 0.5; 
    float frequency = 1.0; 

    for (int i = 0; i < octaves; i++)
    {
        value += amplitude * noise3(p * frequency);
        frequency *= 2.0;  
        amplitude *= 0.5;  
    }

    return value;
}

float vortexTwist(float r,float t)
{
    float dir = u_speed < 0.0 ? -1.0 : 1.0;
    return u_speed * t * 0.32 - u_swirl * log(max(r,0.035)) * 3.0;
}

vec3 energyVortex(vec2 p,float t)
{
    float r = length(p);
    float twist = vortexTwist(r,t);
    vec2 q = PolarRotate(-twist) * p;
    
    float flowZ = t * abs(u_speed) * 0.18;
    float n = field3(vec3(q*4.5,flowZ),4);
    float detail = noise3(vec3(q*13.0,flowZ + 8.0));
    float envelope = 1.0 - smoothstep(0.62,1.18,r);
    
    float f = clamp(n * 1.25 - r * 0.44, 0.0,1.0);
    float filaments = pow(f,3.0)*envelope;
    
    float radial = 
    pow(clamp(1.0-r/1.12,0.0,1.0),2.4);
    float streak = smoothstep(0.44,0.72,n)
    * (0.5+0.5*detail)*radial;
    
    float core = exp(-r*r/0.008);
    
    vec3 emission = vec3(0.96,0.055,0.40) 
    * (filaments * 5.0 + streak * 0.8) 
    *u_energy;
    
    emission +=vec3(1.0,0.82,0.94)*core * 2.2*u_energy;
    
    vec3 c = nightBackground(p);
    
    c+=1.0-exp(-emission);
    return c + vec3(0.28,0.025,0.13)*exp(-r*3.5)*u_energy;
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec2 uv = (fragCoord-0.5*iResolution.xy)/iResolution.y;
    
    vec3 col = energyVortex(uv,iTime);
  
    // Output to screen
    fragColor = vec4(col,1.0);
}