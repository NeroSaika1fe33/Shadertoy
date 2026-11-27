// --- 形状を定義する関数 ---
// 円の SDF
float sdCircle(vec2 p, vec2 center, float r) {
    return length(p - center) - r;
}

// 三角形の SDF
float sdTriangle(vec2 p, vec2 p0, vec2 p1, vec2 p2) {
    vec2 e0 = p1 - p0, e1 = p2 - p1, e2 = p0 - p2;
    vec2 v0 = p - p0, v1 = p - p1, v2 = p - p2;
    vec2 pq0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0.0, 1.0);
    vec2 pq1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0.0, 1.0);
    vec2 pq2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0.0, 1.0);
    float s = sign(e0.x * e2.y - e0.y * e2.x);
    vec2 d = min(min(vec2(dot(pq0, pq0), s * (v0.x * e0.y - v0.y * e0.x)),
                     vec2(dot(pq1, pq1), s * (v1.x * e1.y - v1.y * e1.x))),
                 vec2(dot(pq2, pq2), s * (v2.x * e2.y - v2.y * e2.x)));
    return -sqrt(d.x) * sign(d.y);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord.xy / iResolution.xy;
    vec2 texel = 1.0 / iResolution.xy;

    // 1. 前フレームをサンプリングする
    vec4 data = texture(iChannel0, uv);
    float h_last = data.r; 
    float h_prev = data.g; 
    
    float h_up    = texture(iChannel0, uv + vec2(0, texel.y)).r;
    float h_down  = texture(iChannel0, uv - vec2(0, texel.y)).r;
    float h_left  = texture(iChannel0, uv - vec2(texel.x, 0)).r;
    float h_right = texture(iChannel0, uv + vec2(texel.x, 0)).r;

    // 2. 波動方程式を計算する
    float h_now = (h_up + h_down + h_left + h_right) * 0.5 - h_prev;
    h_now *= 0.995; // わずかに減衰させ、自然な見た目にする

    // 3. ピクセル座標で障害物の位置を定義する
    vec2 circlePos = iResolution.xy * 0.3;
    vec2 triPos = iResolution.xy * 0.7;
    
    float dCircle = sdCircle(fragCoord.xy, circlePos, 50.0);
    // 三角形の頂点を定義する
    float dTri = sdTriangle(fragCoord.xy, triPos + vec2(0, 60), triPos + vec2(-60, -40), triPos + vec2(60, -40));

    // 4. 衝突処理：障害物の内部では高さを 0 に固定する
    bool isObstacle = (dCircle < 0.0 || dTri < 0.0);
    if (isObstacle) {
        h_now = 0.0;
    }

    // 5. マウス操作
    if (iMouse.z > 0.0) {
        float d = length(fragCoord.xy - iMouse.xy);
        if (d < 10.0 && !isObstacle) h_now = 1.0; 
    }

    if(h_now<0.005)h_now=0.0;

    fragColor = vec4(h_now, h_last, 0.0, 1.0);
}

