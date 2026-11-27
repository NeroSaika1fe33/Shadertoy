// 点から線分までの距離を求める（線の描画に使用）
float dfLine(vec2 p, vec2 a, vec2 b) {
    vec2 pa = p - a, ba = b - a;
    float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
    return length(pa - ba * h);
}

// 回転行列
mat3 rotateY(float theta) {
    float c = cos(theta), s = sin(theta);
    return mat3(c, 0, -s, 0, 1, 0, s, 0, c);
}
mat3 rotateX(float theta) {
    float c = cos(theta), s = sin(theta);
    return mat3(1, 0, 0, 0, c, -s, 0, s, c);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord)
{
    // 1. 座標を正規化し、アスペクト比を補正する
    vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    vec3 col = vec3(0.0); // 黒い背景

    // 2. 原点を中心とする一辺 1 の立方体の 8 頂点を定義する
    vec3 vertex[8];
    int idx = 0;
    for(int i = 0; i < 2; i++) {
        for(int j = 0; j < 2; j++) {
            for(int k = 0; k < 2; k++) {
                // 0,1 を -0.5,0.5 に変換し、立方体が中心の周りを回転するようにする
                vertex[idx] = vec3(float(i)-0.5, float(j)-0.5, float(k)-0.5);
                idx++;
            }
        }
    }

    // 3. カメラと透視投影を設定する
    float camDist = 2.5; // 原点からカメラまでの距離
    float fov = 1.2;     // 焦点距離（Focal Length）。遠近感の強さを調整する
    
    // 時間に応じて立方体を回転させる
    mat3 rot = rotateY(iTime * 0.6) * rotateX(iTime * 0.4);

    // 4. 頂点処理：3D 変換を行い、2D 画面に投影する
    vec2 p2d[8];
    for(int i = 0; i < 8; i++) {
        // ワールド変換（回転）
        vec3 v = rot * vertex[i];
        
        // ビュー変換：物体をカメラ前方の Z = -camDist に移動する
        float z = v.z - camDist; 
        
        // 透視除算：投影座標 = v.xy / (-z) * fov
        // Z が負方向に遠ざかるほど投影座標が小さくなり、遠近感が生まれる
        p2d[i] = (v.xy / (-z)) * fov; 
    }

    // 5. ラスタライズ：立方体の 12 本の稜線を定義して描画する
    // 各数値は vertex 配列の頂点インデックスを表す
    int lines[24] = int[](
        0,1, 1,3, 3,2, 2,0, // 前面と背面
        4,5, 5,7, 7,6, 6,4, 
        0,4, 1,5, 2,6, 3,7  // 前面と背面を結ぶ稜線
    );

    float minD = 1e5;
    for(int i = 0; i < 24; i += 2) {
        int i1 = lines[i];
        int i2 = lines[i+1];
        // 現在のピクセルから、投影された稜線の線分までの距離を求める
        float d = dfLine(p, p2d[i1], p2d[i2]);
        minD = min(minD, d);
    }

    vec3 normal = normalize(cross(vertex[0] - vertex[1], vertex[0] - vertex[2])); 
    if(normal.z < 0.0) {
        col += vec3(0.0, 0.5, 1.0) * smoothstep(0.004, 0.0, (1.0 - normal.z)); 
    } else {
        col += vec3(1.0, 0.5, 0.0) * smoothstep(0.004, 0.0, (1.0 + normal.z)); 
    }

    // 6. 稜線にアンチエイリアスを適用して出力する
    float edge = smoothstep(0.004, 0.0, minD);
    col += vec3(0.0, 1.0, 0.6) * edge; // 青緑色のワイヤーフレーム
    col += vec3(0.0, 0.5, 0.3) * edge * normal.z; 
    fragColor = vec4(col, 1.0);
}