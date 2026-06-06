AnimationShaderMixer
============

概要
----

AnimationShaderMixerは、PNG連番のキャラクター素材とGodotの2D/3Dエフェクトを
合成し、透過アニメーションとして書き出すためのGodotエディター
プラグインです。

透過PNG連番を書き出した後、ffmpegを利用して透過WebM、透過MOV、
GIFを生成できます。

注意:
このプロジェクトはLive2D Cubismモデルを直接読み込むツールでは
ありません。Live2Dなどから書き出したPNG連番またはGIFを素材として
使用します。


対応環境
--------

開発環境: macOS（Mac向けビルド）
Godot: 4.6
レンダラー: GL Compatibility
スクリプト: GDScript
Python: Python 3
動画変換: Homebrewからインストールしたffmpeg

この公開版はmacOS上で開発・動作確認したMac向けビルドです。

Windowsで同様の読み込み、合成、PNG書き出し、ffmpeg変換を行えるか
どうかは未検証です。他のGodot 4.xも未検証です。


主な機能
--------

・PNG連番の読み込み、ループ再生、エディター上でのプレビュー
・GIFからPNG連番への展開
・キャラクター素材とSprite2D、パーティクル、シェーダーの合成
・2D炎、火花パーティクル、グレースケールノイズなどのエフェクト
・3Dエフェクトを透明なSubViewportへ描画して2D素材として合成
・指定サイズ、FPS、再生時間による透過PNG連番の書き出し
・PNG連番から透過WebM（VP9）、透過MOV（ProRes 4444）、GIFを生成
・GIFの最大容量を目標に、色数、解像度、FPSの順で自動調整
・既存のPNG連番だけを再エンコード


必要なもの
----------

・Godot Engine 4.6
  https://godotengine.org/

・Python 3

・Homebrew
  https://brew.sh/

・Homebrewからインストールしたffmpeg


ffmpegのインストール
--------------------

このツールはMacのローカル環境にインストールされたffmpegを実行します。

ターミナルで次のコマンドを実行してください。

brew install ffmpeg

Homebrewをまだ導入していない場合は、Homebrew公式サイトの手順に従って
先にインストールしてください。

インストール確認:

ffmpeg -version

ffmpegとpython3にPATHが通っていない場合は、CompositionExporterの
Inspectorからffmpeg_pathとpython_pathに実行ファイルの絶対パスを
設定してください。

Homebrewの標準的なffmpegパス:

Apple Silicon Mac: /opt/homebrew/bin/ffmpeg
Intel Mac:         /usr/local/bin/ffmpeg


インストール
------------

単体プロジェクトとして使う:

1. 配布されたフォルダを任意の場所へ展開します。

2. Godot 4.6のプロジェクトマネージャーで、フォルダ直下の
   project.godotをインポートします。

3. プロジェクトを開きます。

4. Project > Project Settings > PluginsでAnimation Shader Mixerが
   有効になっていることを確認します。

5. エディター右側のAnimation Shader Mixerドックを使用します。


既存のGodotプロジェクトへ導入する:

1. 配布物のaddons/animation_shader_mixerを、使用するGodotプロジェクトの
   addonsディレクトリへコピーします。

2. tools/encode_outputs.pyを、使用するプロジェクトのtoolsディレクトリへ
   コピーします。

3. Project > Project Settings > PluginsからAnimation Shader Mixerを
   有効にします。


頒布方法
--------

open_sourceフォルダは、その中身だけで動く公開用Godotプロジェクトです。
親フォルダにある制作中のプロジェクト全体は公開しないでください。

GitHubで公開する場合:

1. 新しい空のGitHubリポジトリを作成します。

2. open_sourceの中身をリポジトリ直下へ配置します。

3. README.md、LICENSE、project.godot、addons、toolsがリポジトリ直下に
   ある状態で公開します。

知人へZIPで渡す場合:

1. open_sourceフォルダをAnimationShaderMixerへコピーまたは改名します。

2. そのフォルダをZIP圧縮します。

3. 受け取った人はZIPを展開し、Godot 4.6からproject.godotを開きます。

公開版にはキャラクター画像、ゲーム素材、入力素材、過去の出力ファイルを
含めていません。利用者が自分のPNG連番やGIFを追加して使用します。


基本的な使い方
--------------

1. Open Export Sceneを押して、書き出し用シーンを開きます。

2. シーンツリーのViewport/Stageを選択します。

3. Add PngSequencePlayer2D to Selected Nodeを押します。

4. 追加されたPngSequencePlayer2Dのsequence_dirにPNG連番の
   ディレクトリを指定します。

5. 必要に応じてStageへSprite2D、パーティクル、シェーダー
   エフェクトを追加します。

6. CompositionExporterで出力サイズ、FPS、再生時間、GIFの最大容量を
   設定します。

7. Run Current Scene Exportを押します。


出力範囲
--------

赤い枠で表示されるCompositionExporterの内側が、そのまま出力範囲に
なります。Exporterの左上が出力座標(0, 0)、右下がoutput_sizeです。

・出力範囲を変える場合はCompositionExporter.output_sizeを変更します。

・素材の表示位置を変える場合は、Viewport/Stage配下の各素材を
  移動します。

・Stage自体を移動すると、配下の素材がまとめて枠内で移動します。

・CompositionExporterをエディター上で移動しても、枠と出力内容の
  対応関係は変わりません。

・旧バージョンのcapture_center値は互換性のため残っていますが、
  現在の出力範囲には使用されません。


標準の出力先
------------

exports/
  png/
    frame_00000.png
    frame_00001.png
    ...
  encoded/
    mixed.webm
    mixed.mov
    mixed.gif


GIFを入力に使う
---------------

1. PngSequencePlayer2Dのgif_pathにGIFを指定します。

2. シーンツリーで対象のPngSequencePlayer2Dを選択します。

3. Extract Selected Player GIFを押します。

展開されたPNGはinputs/generated/<GIF名>/へ保存され、sequence_dirへ
自動設定されます。


エフェクトを追加する
--------------------

Viewport/Stageを選択し、ドックのボタンから追加します。

Add 2D Fire Effects to Selected Stage
  2D炎エフェクトを追加します。

Add Spa Particle Effect to Selected Stage
  火花パーティクルを追加します。

Add Grayscale Noise Image to Selected Stage
  グレースケールノイズを追加します。

公開版には画像素材を同梱していません。

2D炎にはfire_textureとdistortion_texture、火花にはparticle_texture、
グレースケールノイズには通常のSprite2Dと同様にtextureをInspectorから
指定してください。

追加後はInspectorで位置、サイズ、色、速度、明るさなどを調整して
ください。通常のGodotノードと同じように、position、scale、rotation、
z_indexも変更できます。


PNG連番だけを再エンコードする
-----------------------------

GodotのドックからEncode Existing PNG Sequenceを押すか、ターミナルで
次のコマンドを実行します。

python3 tools/encode_outputs.py --input-dir exports/png --prefix frame_ --fps 30 --output-dir exports/encoded --max-gif-mb 8


主なノード
----------

PngSequencePlayer2D
  PNG連番の読み込みと再生

CompositionExporter
  透過PNG連番のレンダリングとエンコード

Effect3DViewport2D
  3Dエフェクトを2Dテクスチャとして合成

Fire2DEffect
  2D炎シェーダーエフェクト

SpaParticleEffect2D
  2D火花パーティクル

GrayscaleNoiseImage2D
  ループ可能なノイズ表現


注意事項
--------

・入力画像、キャラクター、ゲーム素材は本リポジトリのライセンス
  対象外です。

・公開版には、再配布する権利を持つ素材だけを含めてください。

・現在の公開版はMac向けです。Windowsでの動作は未検証です。

・GIFは最大容量以下になることを目標に調整しますが、素材によっては
  指定容量を超える場合があります。

・WebMやMOVのアルファ対応状況は、再生ソフトや編集ソフトによって
  異なります。

・大きな解像度や長い連番は、書き出し時間とディスク使用量が
  増加します。


ライセンス
----------

ソースコードはMIT Licenseで公開します。詳細は同じフォルダにある
LICENSEファイルを参照してください。

Godot Engine、Python、ffmpeg、および利用者が追加する素材には、
それぞれのライセンスが適用されます。


クレジット・連絡先
------------------

製作者: 逆噴射檸檬太郎
連絡先: X @RevTLemonTARO
         https://x.com/RevTLemonTARO
