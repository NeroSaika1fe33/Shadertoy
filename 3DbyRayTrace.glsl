// boxFunction from IQ: https://iquilezles.org/articles/intersectors/
vec2 boxIntersection( in vec3 ro, in vec3 rd, vec3 boxSize, out vec3 oNormal ) 
{
    vec3 m = 1.0/rd;
    vec3 n = m*ro;
    vec3 k = abs(m)*boxSize;
    vec3 t1 = -n - k;
    vec3 t2 = -n + k;
    float tN = max( max( t1.x, t1.y ), t1.z );
    float tF = min( min( t2.x, t2.y ), t2.z );
    if( tN>tF || tF<0.0) return vec2(-1.0);
    oNormal = (tN>0.0) ? step(vec3(tN),t1) : step(t2,vec3(tF));
    oNormal *= -sign(rd);
    return vec2( tN, tF );
}

mat3 rotY(float angle)
{
     return mat3(
        cos(angle),0.,sin(angle),
        0.,1., 0.,
       -sin(angle),0.,cos(angle)
    );
}

mat3 rotZ(float angle)
{
    return mat3(
        cos(angle),-sin(angle),0.,
        sin(angle),cos(angle),0.,
        0.,0.,1.
    );
}

mat3 move(vec3 d)
{
    return mat3(
        1.,0.,0.,
        0.,1.,0.,
        d.x,d.y,d.z
    );
}

void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    // 1. ピクセル座標を画面中心基準で正規化し、アスペクト比を補正する
    vec2 p = (fragCoord - 0.5 * iResolution.xy) / iResolution.y;
    vec3 col = vec3(1.); 

    // 2. レイキャスティング用のカメラを設定する
    vec3 ro = vec3(0.0, 0.0, 3.0);            // カメラの初期位置を Z = 3 に設定する
    vec3 rd = normalize(vec3(p, -1.0));       // 画面の奥（-Z 方向）へレイを飛ばす

    vec2 t= vec2(0.);
    vec3 normal;

    vec3 Rotmat = vec3(0.,iTime * 0.8,1.);
    vec3 Movmat = vec3(cos(iTime),-sin(iTime),0.);
    ro += Movmat;
    ro = rotY(Rotmat.y) * ro * rotZ(Rotmat.z) ;
    rd = rotY(Rotmat.y) * rd * rotZ(Rotmat.z);
    vec3 boxSize = vec3(0.4, 0.4, 0.4); 

    t += boxIntersection(ro, rd, boxSize, normal);

if(t.x > 0.0) 
    {
        // 1. レイと立方体表面の交点を 3D 座標で求める
        vec3 hitPos = ro + rd * t.x;
        
        // 2. 交点からボックス境界までの相対距離を求める
        // boxSize は vec3(0.4)
        vec3 dToEdge = abs(vec3(0.4, 0.4, 0.4) - abs(hitPos));
        
        // 3. 2 軸の境界に同時に近い点を稜線として扱う
        // 各軸の境界までの距離を組み合わせ、稜線を検出する
        float min1 = min(dToEdge.x, dToEdge.y);
        float min2 = min(dToEdge.y, dToEdge.z);
        float min3 = min(dToEdge.z, dToEdge.x);
        
        // エッジ検出値：2 軸の境界に近い領域の共通部分を求める
        float edgeDist = max(min1, max(min2, min3));
        
        // 4. 発光するワイヤーフレームを描画する
        // 0.1 は稜線をぼかす距離の範囲
        float borderLine = smoothstep(0.1, 0.0, edgeDist);
        
        // 基本のライティング色
        vec3 lightDir = normalize(vec3(0.5, 1.0, 0.5));
        float diff = max(dot(normal, lightDir), 0.0);
        vec3 cubeColor = vec3(0.05, 0.1, 0.9) * (diff + 0.2);
        
        // 合成：稜線を青色で着色する
        vec3 edgeColor = vec3(0.0, 0.0, 0.8);
        col = mix(cubeColor, edgeColor, borderLine);
    }
    fragColor = vec4(col, 1.0);
}