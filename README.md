# Shadertoy

シェーダー作品  
制作期間：長期  
GLSL を使ったシェーダーの学習・実験集です。数式や座標変換を少しずつ変えながら、模様、発光、水面、音楽に反応する映像などを試しています。

## 主なテーマ

| テーマ | 内容 | コード |
| --- | --- | --- |
| ノイズと模様 | Voronoi ノイズによるセル状の模様や水面風の表現 | [VoronoiNoise.glsl](VoronoiNoise/VoronoiNoise.glsl) |
| 水面と波紋 | Buffer に状態を保存し、マウス入力と周囲の値から波を更新する | [BufferA.glsl](WaveEquation4/BufferA.glsl)、[描画処理](WaveEquation4/WaveEquation4.glsl) |
| 音楽の可視化 | 音声テクスチャを読み取り、周波数ごとの強さをバーで表示する | [musicShader.glsl](musicShader.glsl) |
| 光の表現 | 法線、光の方向、視線から拡散反射と鏡面反射を計算する | [BlinnPhong.glsl](BlinnPhong/BlinnPhong.glsl) |
| 座標変換と投影 | 立方体の頂点を回転・拡大縮小し、透視投影して輪郭線を描く | [3DbyRasterize.glsl](3DbyRasterize.glsl) |
| レイと形状の交差 | 視線と箱の交差を求め、立体を表示する | [3DbyRayTrace.glsl](3DbyRayTrace.glsl) |

このほか、グリッド、トンネル、パーティクル、渦、カードの回転などをテーマにした試作を収録しています。

## 工夫した点

### 数式と見た目を結び付ける

距離、角度、時間、乱数などを使って、画像素材だけでは作りにくい動きや模様を描いています。関数ごとに処理を分け、座標変換や色の計算を調整しながら、画面への影響を確かめています。

### 前のフレームを使った表現

波の実験では、Buffer の結果を次のフレームへ渡しています。周囲の高さと減衰、マウス入力を組み合わせ、時間とともに変化する水面を表現しています。

### 外部入力への反応

音声テクスチャやマウス入力を使い、一定の動きを繰り返すアニメーションに加えて、入力によって変化する表現を試しています。

## 実行方法

### ローカルで確認する

VS Code の **ShaderStudio** 拡張機能を使用します。`.glsl` ファイルを開き、プレビューで表示を確認します。

`.sha.json` がある試作は、複数の描画パスや入力テクスチャを設定しています。対応する GLSL、Buffer、設定ファイル、素材の位置関係を保って開いてください。音声を使う試作では、`iChannel0` などに音声入力を設定する必要があります。

### ブラウザーで確認する

公開している試作は [Shadertoy のプロフィール](https://www.shadertoy.com/user/NeroSaika) から確認できます。

## 参考にしたコード

一部の試作は、次の公開コードや資料を参考にしています。

- `3DbyRayTrace.glsl` の箱との交差判定：Inigo Quilez の [Intersectors](https://iquilezles.org/articles/intersectors/)。
- `VoronoiNoise.glsl`：Unity Shader Graph の [Voronoi ノードの実装](https://docs.unity3d.com/ja/Packages/com.unity.shadergraph@10.0/manual/Voronoi-Node.html)。
- `WaveEquation4/WaveEquation4.glsl`：ファイル冒頭に記載した [Shadertoy の公開作品](https://www.shadertoy.com/view/4fSGRc)。
- [DigitalBrain.glsl](DigitalBrain/DigitalBrain.glsl)：ファイル冒頭に `by srtuss, 2013` と記載されたコード。

`LaneAndMusic.glsl` などにも、関数ごとの作者・参照先・ライセンスの記載があります。元のコメントと各コードの利用条件を保持しています。入力に使用する画像や音声には、それぞれの利用条件が適用されます。  

シェーダーのプレイ動画：https://drive.google.com/drive/folders/1MzRhUIi6pN73qixBJIsg1F-Pj-CGPb15?usp=drive_link
