vec2 getSequenceUV(vec2 uv, float linearVal, vec2 gridRes) {
    // 1. 最初の Wrap 36.0 と Snap/Floor の処理に対応する
    float totalFrames = gridRes.x * gridRes.y;
    float frameIndex = mod(floor(linearVal), totalFrames);
    
    // 2. 現在のフレームの行 (y) と列 (x) を求める
    // 上段のノードによる X の計算に対応する
    float col = mod(frameIndex, gridRes.x);
    // 下段のノードによる Y の計算に対応する（Multiply -1.0 に注意）
    float row = floor(frameIndex / gridRes.x);
    
    // 3. 元の UV を 1 セル分に縮小する（ここでは倍率を 1.0/gridRes とする）
    // Blender 側の Scale が 2 なら、ここでは uv * 0.5 に相当する
    vec2 scaledUV = uv / gridRes;
    
    // 4. オフセットを求める（1 セルの大きさは 1.0 / gridRes）
    // Y を負にすることで、上から下へ改行する一般的なフレーム配列に合わせる
    vec2 offset = vec2(col, -row) / gridRes;
    
    // 5. 最初のフレームの位置に応じて補正する。通常 Y に (gridRes.y-1)/gridRes を加える
    offset.y += (gridRes.y - 1.0) / gridRes.y;
    
    return scaledUV + offset;
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // --- 座標の初期化 ---
    vec2 uv = fragCoord/iResolution.xy;
    
    // --- 0 ～ 255 の線形増加入力を再現する（左端の紫色ノードに対応）---
    // ここでは iTime で駆動する。速度は任意に調整できる
    float speed = 15.0; 
    float linearInput = mod(iTime * speed, 256.0);
    
    // --- ベクトル計算：連番フレームの UV マッピング ---
    vec2 gridRes = vec2(6.0, 6.0); // 6x6 のグリッド
    vec2 finalUV = getSequenceUV(uv, linearInput, gridRes);
    
    // --- テクスチャのサンプリング（画像テクスチャノードに対応）---
    // Shadertoy の iChannel0 に連番フレームのテクスチャを設定する
    vec4 texColor = texture(iChannel0, finalUV);
    
    // --- マテリアル処理 ---
    
    // 1. 発光強度（グループ入力ノードに対応）
    float emissionStrength = 1.0; 
    
    // 2. 自己発光の計算（Emission = Color * Strength）
    vec3 emission = texColor.rgb * emissionStrength;
    
    // 3. シェーダーの混合（Mix Shader）
    // 処理：mix（透過 BSDF, 自己発光, アルファ係数）
    // シェーダーでは透過を黒 (0,0,0) または背景の透過として表現する
    vec3 finalRGB = mix(vec3(0.05), emission, texColor.a);
    
    // --- 最終出力（マテリアル出力ノードに対応）---
    // 背景を透過させる場合はアルファチャンネルを使用する
    fragColor = vec4(finalRGB, texColor.a);
}