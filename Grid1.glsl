void mainImage( out vec4 fragColor, in vec2 fragCoord )
{
    vec2 uv = fragCoord/iResolution.xy;

    vec2 glid=fract(uv*10.0);
    // 補足：2 つのベクトルの積から得られるスカラー値で、線幅を表現できる仕組みを考える
    float line =smoothstep(0.02, 0.03, glid.x) * smoothstep(0.02, 0.03, glid.y);
    fragColor = mix(vec4(1.0), vec4(1.0, 0.0, 0.0, 1.0), clamp(line, 0.0, 1.0));
    // floor で点が属するセルを求める。整数座標はセルの左下頂点を表す
    vec2 myPoint=vec2(5.0,5.0);
    vec2 myTile1=vec2(5.0,5.0);
    vec2 myTile2=myTile1-vec2(1.0,0.0);
    vec2 myTile3=myTile1-vec2(0.0,1.0);
    vec2 myTile4=myTile1-vec2(1.0,1.0);

    // 点の周囲にある 4 つのセルを描画する
        if(floor(uv.x*10.0)==myTile1.x && floor(uv.y*10.0)==myTile1.y)
    {
        fragColor=vec4(0.0, 0.0, 255.0, 1.0);
    }
            if(floor(uv.x*10.0)==myTile2.x && floor(uv.y*10.0)==myTile2.y)
    {
        fragColor=vec4(0.0, 0.0, 255.0, 1.0);
    }
            if(floor(uv.x*10.0)==myTile3.x && floor(uv.y*10.0)==myTile3.y)
    {
        fragColor=vec4(0.0, 0.0, 255.0, 1.0);
    }
            if(floor(uv.x*10.0)==myTile4.x && floor(uv.y*10.0)==myTile4.y)
    {
        fragColor=vec4(0.0, 0.0, 255.0, 1.0);
    }
    // myPoint を描画する
        if(abs(uv.x*10.0-myPoint.x)<0.2 && abs(uv.y*10.0-myPoint.y)<0.2)
    {
        fragColor=vec4(0.0, 1.0, 0.0, 1.0);
    }
}