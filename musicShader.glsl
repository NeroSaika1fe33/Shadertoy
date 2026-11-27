void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    vec2 uv = fragCoord / iResolution.xy;
    
    // 1. 画面を水平方向に 30 本のバーへ分割する（量子化）
    float numBars = 30.0;
    float barId = floor(uv.x * numBars) / numBars;
    
    // 2. 対数的にサンプリングし、周波数の見た目の分布を調整する
    float logX = (pow(2.0, barId) - 1.0);
    float fft = texture(iChannel0, vec2(logX, 0.25)).r;
    
    // 3. バーの高さを描画する
    // 各バーの間に小さな隙間（gap）を設ける
    float barMask = step(uv.y, fft);
    float gapMask = step(0.1, fract(uv.x * numBars));
    float finalMask = barMask * gapMask;
    
    // 4. グラデーション：低周波側をシアン、高周波側を赤にする
    vec3 col = mix(vec3(0.0, 1.0, 0.6), vec3(1.0, 0.0, 0.3), uv.x);
    col *= finalMask;
    
    fragColor = vec4(col, 1.0);
}