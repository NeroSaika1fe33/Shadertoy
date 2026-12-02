int twists = 1;
float scale = 0.5;
float zoom = 4.0;

vec2 complexExp(in vec2 z){
	return vec2(exp(z.x)*cos(z.y),exp(z.x)*sin(z.y));
}
vec2 complexLog(in vec2 z){
	return vec2(log(length(z)), atan(z.y, z.x));
}
vec2 complexMult(in vec2 a,in vec2 b){
	return vec2(a.x*b.x - a.y*b.y, a.x*b.y + a.y*b.x);
}
float complexMag(in vec2 z){
	return float(pow(length(z), 2.0));
}
vec2 complexReciprocal(in vec2 z){
	return vec2(z.x / complexMag(z), -z.y / complexMag(z));
}
vec2 complexDiv(in vec2 a,in vec2 b){
	return complexMult(a, complexReciprocal(b));
}
vec2 complexPower(in vec2 a, in vec2 b){
	return complexExp( complexMult(b,complexLog(a))  );
}
const float TWO_PI = 3.141592*2.0;

float f(float x,float n){
    return pow(n,-floor(log(x)/log(n)));
}

vec2 droste(vec2 z, float zoom, float twists, float scale) {
	float ratio = 1.0 / scale;
	float angle = atan(log(ratio) * twists/(TWO_PI));
    z = complexExp(complexDiv(complexLog(z), complexExp(vec2(0,angle))*cos(angle)));
    z *= zoom;
    vec2 a_z = abs(z);
    z *= f(max(a_z.x,a_z.y)*2.,ratio);
    return z/ratio;
}

vec4 checkerboard(vec2 uv) {
    vec2 q = abs(uv * 10.0);
    if (int(q.x) % 2 == int(q.y) % 2)
        return vec4(1.0);
    else
        return vec4(0.8);
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    if (iMouse.z > 0.5) {
    	scale = iMouse.x / iResolution.x;
    	twists = int(floor(10.0 * iMouse.y / iResolution.y) + 0.5);
    } else {
        scale = 0.5;
        twists = 1;
    }
    
    vec2 uv = fragCoord.xy/iResolution.xy;
    vec2 z = uv * 2.0 - 1.0;
    // z.x *= iResolution.x/iResolution.y;
    
    // zoom:
	float FT = fract(iTime);
	FT = log((1.0/scale-1.0)*FT+1.0)/log(1.0/scale); 
    zoom = 1.0+FT*(scale-1.0);
    
    z = droste(z, zoom, float(twists), scale);

    uv = (z + 1.0) / 2.0;
    fragColor = texture(iChannel0, uv) /* * checkerboard(uv) */;
}