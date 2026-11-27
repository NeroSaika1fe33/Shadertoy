//Generate by gemini
// 単一の Gerstner 波を計算する
// p: 元の位置、amplitude: 振幅、dir: 方向、steepness: 急峻度、freq: 周波数
vec3 gerstner(vec2 p, float amplitude, vec2 dir, float steepness, float freq, float speed) {
    float phase = dot(dir, p) * freq + iTime * speed;
    float cosP = cos(phase);
    float sinP = sin(phase);
    
    // Q は急峻度を正規化する係数
    float Q = steepness / (amplitude * freq);
    
    return vec3(
        Q * amplitude * dir.x * cosP, // X 軸方向の変位
        Q * amplitude * dir.y * cosP, // Y 軸方向の変位
        amplitude * sinP              // Z 軸方向の高さ
    );
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    
    // 方向の異なる 3 つの波を重ね合わせる
    vec3 waveRes = vec3(0.0);
    waveRes += gerstner(uv, 0.08, vec2(1.0, 0.0), 0.5, 10.0, 2.5);
    waveRes += gerstner(uv, 0.05, vec2(0.7, 0.7), 0.3, 15.0, 3.0);
    waveRes += gerstner(uv, 0.03, vec2(0.0, 1.0), 0.2, 20.0, 1.5);
    
    // 2D の俯瞰表示では、X/Y の変位で UV をずらして屈折を表現する
    vec2 distortedUV = uv + waveRes.xy * 0.5;
    
    // 高さ Z を使ってライティングを計算する
    float h = waveRes.z;
    vec3 col = mix(vec3(0.01, 0.1, 0.2), vec3(0.1, 0.6, 0.8), h * 5.0 + 0.5);
    
    // ハイライトを表現する
    float spec = pow(max(h * 5.0 + 0.5, 0.0), 15.0);
    col += spec * 0.4;

    fragColor = vec4(col, 1.0);
}