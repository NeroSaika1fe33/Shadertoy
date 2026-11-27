// Unity の Properties に相当する設定
// iChannel0: Main Texture（暗部のテクスチャ）
// iChannel1: Light Texture（明部のテクスチャ）

// カスタム設定（Unity の _LightVector と _Color に対応）
#define LIGHT_VECTOR normalize(vec3(1.0, 1.0, 0.0))
#define TINT_COLOR vec4(1.0, 1.0, 1.0, 1.0)

// 球体の法線を求める（メッシュ法線の代用）
vec3 getNormal(vec2 uv) {
    float r = 0.8; // 球体の半径
    vec2 p = uv * 2.0 - 1.0; // UV を -1 ～ 1 に変換する
    float z2 = r * r - dot(p, p);
    
    if (z2 < 0.0) return vec3(0.0); // 背景領域
    return normalize(vec3(p, sqrt(z2)));
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // 座標を 0 ～ 1 に正規化する
    vec2 uv = fragCoord / iResolution.xy;
    
    // 1. 法線を求める（Unity の v.normal に相当）
    vec3 normal = getNormal(uv);
    
    // 球体の範囲外では背景色を描画する
    if (length(normal) < 0.1) {
        fragColor = vec4(0.1, 0.1, 0.1, 1.0);
        return;
    }

    // 2. 光の強度を求める（Unity の lightRate に対応）
    // lightRate = saturate(dot(normal, lightDirection))
    float lightRate = clamp(dot(normal, LIGHT_VECTOR), 0.0, 1.0);
    
    // 3. テクスチャをサンプリングする（Unity の tex2D に対応）
    vec4 mainColor = texture(iChannel0, uv);
    vec4 lightColor = vec4(1.0,0.2,0.5,1.0); // 明部には単色を使う。必要に応じて iChannel1 のサンプリングに置き換える
    
    // 4. 線形補間で色を合成する（Unity の色合成処理に対応）
    // color = mainColor * (1.0 - lightRate) + lightColor * lightRate
    vec4 finalColor = mix(mainColor, lightColor, lightRate);
    
    // 5. 色の乗算を適用する
    fragColor = finalColor * TINT_COLOR;
}