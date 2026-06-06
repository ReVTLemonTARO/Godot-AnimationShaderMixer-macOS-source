# 公開内容と頒布チェック

`open_source`フォルダは、AnimationShaderMixerの公開用Godotプロジェクトです。このフォルダの中身をそのままGitHubまたはZIPで頒布できます。

## 含まれるもの

```text
README.md
README.txt
LICENSE
project.godot
icon.svg
addons/animation_shader_mixer/
tools/encode_outputs.py
inputs/generated/
exports/png/
exports/encoded/
```

`addons/animation_shader_mixer/`には、プラグイン本体、ドックUI、GDScript、シェーダー、素材を含まない書き出し用シーンが入っています。

## 含まれないもの

- キャラクターのPNG連番
- ゲーム画面、立ち絵、Live2Dから書き出した画像
- 購入素材、配布素材、第三者が制作した画像や音声
- 制作中プロジェクトの個別シーン
- 書き出し済みのPNG、WebM、MOV、GIF
- `.godot/`、`.idea/`、`.DS_Store`

## GitHubで公開する

1. 新しい空のリポジトリを作成します。
2. `open_source`の中身をリポジトリ直下へ配置します。
3. `README.md`と`LICENSE`がGitHubのトップに表示される状態で公開します。

## ZIPで渡す

1. `open_source`フォルダを`AnimationShaderMixer`へコピーまたは改名します。
2. フォルダをZIP圧縮します。
3. 受け取った人は展開後、Godot 4.6から`project.godot`を開きます。

## 公開前チェック

- [ ] 公開対象が`open_source`フォルダ内だけになっている
- [ ] `project.godot`が含まれている
- [ ] `addons/animation_shader_mixer/`が含まれている
- [ ] `tools/encode_outputs.py`が含まれている
- [ ] キャラクター画像やゲーム素材が含まれていない
- [ ] `exports/`に生成物が入っていない
- [ ] Godot 4.6でプロジェクトを開ける
- [ ] プラグインを有効化できる
- [ ] READMEとLICENSEが含まれている

製作者: 逆噴射檸檬太郎  
連絡先: X [@RevTLemonTARO](https://x.com/RevTLemonTARO)
