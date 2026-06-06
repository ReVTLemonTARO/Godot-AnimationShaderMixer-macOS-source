# AnimationShaderMixer

AnimationShaderMixerは、PNG連番のキャラクター素材とGodotの2D/3Dエフェクトを合成し、透過アニメーションとして書き出すためのGodotエディタープラグインです。

透過PNG連番を書き出した後、ffmpegを利用して透過WebM、透過MOV、GIFを生成できます。

> [!IMPORTANT]
> このプロジェクトはLive2D Cubismモデルを直接読み込むツールではありません。Live2Dなどから書き出したPNG連番またはGIFを素材として使用します。

## 対応環境

| 項目 | 対応状況 |
| --- | --- |
| 開発環境 | **macOS（Mac向けビルド）** |
| Godot | **4.6** |
| レンダラー | GL Compatibility |
| スクリプト | GDScript |
| Python | Python 3 |
| 動画変換 | Homebrewからインストールしたffmpeg |

この公開版はmacOS上で開発・動作確認したMac向けビルドです。Godot 4.6を使用しています。

Windowsで同様の読み込み、合成、PNG書き出し、ffmpeg変換を行えるかどうかは未検証です。他のGodot 4.xも未検証です。

## 主な機能

- PNG連番の読み込み、ループ再生、エディター上でのプレビュー
- GIFからPNG連番への展開
- キャラクター素材とSprite2D、パーティクル、シェーダーの合成
- 2D炎、火花パーティクル、グレースケールノイズなどのエフェクト
- 3Dエフェクトを透明なSubViewportへ描画し、2D素材として合成
- 指定サイズ、FPS、再生時間による透過PNG連番の書き出し
- PNG連番から透過WebM（VP9）、透過MOV（ProRes 4444）、GIFを生成
- GIFの最大容量を目標に、色数、解像度、FPSの順で自動調整
- 既存のPNG連番だけを再エンコード

## 必要なもの

- [Godot Engine](https://godotengine.org/) 4.6
- Python 3
- Homebrew
- Homebrewからインストールしたffmpeg

このツールはローカル環境のffmpegを実行します。Macのターミナルで次のコマンドを実行し、Homebrewからffmpegをインストールしてください。

```bash
brew install ffmpeg
```

Homebrewをまだ導入していない場合は、[Homebrew公式サイト](https://brew.sh/)の手順に従ってインストールしてください。

インストール確認:

```bash
ffmpeg -version
```

`ffmpeg`と`python3`にPATHが通っていない場合は、`CompositionExporter`のInspectorから`ffmpeg_path`と`python_path`に実行ファイルの絶対パスを設定してください。Homebrewの標準的なffmpegパスは、Apple Silicon Macでは`/opt/homebrew/bin/ffmpeg`、Intel Macでは`/usr/local/bin/ffmpeg`です。

## インストール

### 単体プロジェクトとして使う

1. 配布されたフォルダを任意の場所へ展開します。
2. Godot 4.6のプロジェクトマネージャーで、フォルダ直下の`project.godot`をインポートします。
3. プロジェクトを開きます。
4. `Project > Project Settings > Plugins`で`Animation Shader Mixer`が有効になっていることを確認します。
5. エディター右側の`Animation Shader Mixer`ドックを使用します。

### 既存のGodotプロジェクトへ導入する

1. 配布物の`addons/animation_shader_mixer`を、使用するGodotプロジェクトの`addons`ディレクトリへコピーします。
2. `tools/encode_outputs.py`を、使用するプロジェクトの`tools`ディレクトリへコピーします。
3. `Project > Project Settings > Plugins`から`Animation Shader Mixer`を有効にします。

## 頒布方法

`open_source`フォルダは、その中身だけで動く公開用Godotプロジェクトです。親フォルダにある制作中のプロジェクト全体は公開しないでください。

GitHubで公開する場合:

1. 新しい空のGitHubリポジトリを作成します。
2. `open_source`の**中身**をリポジトリ直下へ配置します。
3. `README.md`、`LICENSE`、`project.godot`、`addons/`、`tools/`がリポジトリ直下にある状態で公開します。

知人へZIPで渡す場合:

1. `open_source`フォルダを`AnimationShaderMixer`へコピーまたは改名します。
2. そのフォルダをZIP圧縮します。
3. 受け取った人はZIPを展開し、Godot 4.6から`project.godot`を開きます。

公開版にはキャラクター画像、ゲーム素材、入力素材、過去の出力ファイルを含めていません。利用者が自分のPNG連番やGIFを追加して使用します。

## 基本的な使い方

1. `Open Export Scene`を押して、書き出し用シーンを開きます。
2. シーンツリーの`Viewport/Stage`を選択します。
3. `Add PngSequencePlayer2D to Selected Node`を押します。
4. 追加された`PngSequencePlayer2D`の`sequence_dir`にPNG連番のディレクトリを指定します。
5. 必要に応じて`Stage`へSprite2D、パーティクル、シェーダーエフェクトを追加します。
6. `CompositionExporter`で出力サイズ、FPS、再生時間、GIFの最大容量を設定します。
7. `Run Current Scene Export`を押します。

### 出力範囲

赤い枠で表示される`CompositionExporter`の内側が、そのまま出力範囲になります。Exporterの左上が出力座標`(0, 0)`、右下が`output_size`です。

- 出力範囲を変える場合は`CompositionExporter.output_size`を変更します。
- 素材の表示位置を変える場合は、`Viewport/Stage`配下の各素材を移動します。
- `Stage`自体を移動すると、配下の素材がまとめて枠内で移動します。
- `CompositionExporter`をエディター上で移動しても、枠と出力内容の対応関係は変わりません。
- 旧バージョンの`capture_center`値は互換性のため残っていますが、現在の出力範囲には使用されません。

標準設定では、次のファイルが生成されます。

```text
exports/
├── png/
│   ├── frame_00000.png
│   ├── frame_00001.png
│   └── ...
└── encoded/
    ├── mixed.webm
    ├── mixed.mov
    └── mixed.gif
```

### GIFを入力に使う

1. `PngSequencePlayer2D`の`gif_path`にGIFを指定します。
2. シーンツリーで対象の`PngSequencePlayer2D`を選択します。
3. `Extract Selected Player GIF`を押します。

展開されたPNGは`inputs/generated/<GIF名>/`へ保存され、`sequence_dir`へ自動設定されます。

### エフェクトを追加する

`Viewport/Stage`を選択し、ドックのボタンから追加します。

- `Add 2D Fire Effects to Selected Stage`: 2D炎エフェクト
- `Add Spa Particle Effect to Selected Stage`: 火花パーティクル
- `Add Grayscale Noise Image to Selected Stage`: グレースケールノイズ

公開版には画像素材を同梱していません。2D炎には`fire_texture`と`distortion_texture`、火花には`particle_texture`、グレースケールノイズには通常のSprite2Dと同様に`texture`をInspectorから指定してください。

追加後はInspectorで位置、サイズ、色、速度、明るさなどを調整してください。通常のGodotノードと同じように、`position`、`scale`、`rotation`、`z_index`も変更できます。

### PNG連番だけを再エンコードする

Godotのドックから`Encode Existing PNG Sequence`を押すか、次のコマンドを実行します。

```bash
python3 tools/encode_outputs.py \
  --input-dir exports/png \
  --prefix frame_ \
  --fps 30 \
  --output-dir exports/encoded \
  --max-gif-mb 8
```

## 主なノード

| ノード | 用途 |
| --- | --- |
| `PngSequencePlayer2D` | PNG連番の読み込みと再生 |
| `CompositionExporter` | 透過PNG連番のレンダリングとエンコード |
| `Effect3DViewport2D` | 3Dエフェクトを2Dテクスチャとして合成 |
| `Fire2DEffect` | 2D炎シェーダーエフェクト |
| `SpaParticleEffect2D` | 2D火花パーティクル |
| `GrayscaleNoiseImage2D` | ループ可能なノイズ表現 |

## 注意事項

- 入力画像、キャラクター、ゲーム素材は本リポジトリのライセンス対象外です。
- 現在の公開版はMac向けです。Windowsでの動作は未検証です。
- GIFは最大容量以下になることを目標に調整しますが、素材によっては指定容量を超える場合があります。
- WebMやMOVのアルファ対応状況は、再生ソフトや編集ソフトによって異なります。
- 大きな解像度や長い連番は、書き出し時間とディスク使用量が増加します。

## ライセンス

ソースコードはMIT Licenseで公開します。詳細は[LICENSE](LICENSE)を参照してください。

Godot Engine、Python、ffmpeg、および利用者が追加する素材には、それぞれのライセンスが適用されます。

## クレジット・連絡先

製作者: 逆噴射檸檬太郎  
連絡先: X [@RevTLemonTARO](https://x.com/RevTLemonTARO)
