# RubyMine と Docker で開発する手順

RubyMine の起動から、Rails の起動・デバッグ・終了までの手順です。
RubyMine のネイティブモード（Dev Container）で、開発用コンテナ（`app`）の中の Ruby を直接使います。

- 対象：Windows ＋ WSL2（Ubuntu）＋ Docker Desktop、RubyMine 2026.3 以降（Windows 側に入れたもの）
- 設定ファイル：`.devcontainer/devcontainer.json`、`docker-compose.local.yml`
- Dev Container のネイティブモードはベータ版の機能です。画面の表示は、版によって変わることがあります。

この手順では、コンテナの中のプロジェクトを開いた RubyMine のウィンドウ（左上のプロジェクト名が `app`）を「コンテナの画面」と呼ぶ。
WSL のフォルダを開いたウィンドウ（左上がリポジトリのフォルダ名）は「WSL の画面」と呼ぶ。見分け方は「2つの画面の見分け方」を参照。

`.env` の作成や DB の準備など、最初の環境づくりは [README](../README.md) の「動かし方（開発環境）」を見てください。

## 最初の1回だけ行う設定

### ネイティブモードを有効にする

1. RubyMine で `Ctrl + Alt + S` を押し、設定画面を開く。
2. 左上の検索欄に `devcontainer` と入れる。
3. `Advanced Settings` の `Open devcontainer projects natively` にチェックを入れ、`OK` を押す。

### コンテナの Ruby を選ぶ

コンテナの画面（開き方は「起動」を参照）で行う。
Gemfile を開いたときに「プロジェクトの Ruby インタープリターが構成されていません」と出るときも、この設定で直る。

1. `Ctrl + Alt + S` で設定画面を開き、`言語 & フレームワーク` → `Ruby` を開く。
2. 一覧から `/usr/local/bin/ruby`（3.3.14）を選び、`OK` を押す。一覧に無いときは、`+` から `/usr/local/bin/ruby` を追加する。
3. gem の読み込みが終わるまで待つ。

`rbenv: ...` や `Remote: ...` は WSL 側の Ruby なので選ばない。
`.idea` は WSL の画面とコンテナの画面で同じファイルを使うため、コンテナの Ruby を選ぶと、WSL の画面に同じメッセージが出ることがある。
WSL の画面は「コンテナーで開き直す」の入口としてだけ使うので、そのままでよい。

### デバッグ用の実行設定を直す

コンテナの画面（開き方は「起動」を参照）で行う。

右上の実行設定の名前 → `構成の編集` → `Rails` の下の実行設定（なければ `+` → `Rails` で追加）。以下、これを「Rails の実行設定」と呼ぶ。

| 項目 | 値 | 理由 |
|---|---|---|
| IP アドレス | `0.0.0.0` | `127.0.0.1` だと、コンテナの外のブラウザから届かない |
| ポート | `3000` | `docker-compose.local.yml` で公開しているポート |
| 環境 | `development` | |
| Ruby SDK | コンテナの Ruby 3.3.14 | WSL 側の Ruby（`rbenv: ...`）には gem が入っていない |

## 起動

1. Docker Desktop を起動する。
2. RubyMine（Windows 側）を起動する。
3. `ファイル` → `開く` で、WSL の中のこのリポジトリを開く。

   ```text
   \\wsl.localhost\Ubuntu\home\<ユーザー名>\<リポジトリの場所>
   ```

4. 通知の `コンテナーで開き直す` を押す。左上のプロジェクト名が `app` の画面（コンテナの画面）が開けば、接続完了。
   - 通知が出ないときは、`.devcontainer/devcontainer.json` を開き、左端のアイコンから開く。
5. Rails を起動する。次の **どちらか一方だけ** を使う（両方ともポート 3000 を使うため）。

   | | 普段の開発 | デバッグ |
   |---|---|---|
   | 起動 | コンテナの画面のターミナルで `bin/dev` | 右上で Rails の実行設定を選び、虫のマーク（デバッグ） |
   | 停止 | `Ctrl + C` | 赤い四角（停止ボタン）または `Ctrl + F2` |
   | Tailwind の自動更新 | 動く | 動かない（別のターミナルで `bin/rails tailwindcss:watch`） |
   | コードの途中で止める | できない | できる |

6. ブラウザで開く。
   - アプリ：http://localhost:3000
   - 開発用のメール：http://localhost:3000/letter_opener

## デバッグ

1. `bin/dev` が動いていれば、`Ctrl + C` で止める。
2. 止めたい行の行番号の横をクリックし、赤い丸（ブレークポイント）を付ける。
   - 練習用の例：`app/controllers/static_pages_controller.rb` の `home` の `if user_signed_in?`
3. 右上で Rails の実行設定を選び、虫のマークを押す。
   - 初回は「デバッグ gem を検出しませんでした」と出る。`インストール` を押す。
     RubyMine に同梱の `ruby-debug-ide`・`debase` がコンテナの gem の置き場（ボリューム）に入る。Gemfile は変わらない。
   - コンソールに `Fast Debugger (ruby-debug-ide ...` と `Listening on http://0.0.0.0:3000` が出れば起動できている。
4. ブラウザでその画面を開くと、赤い丸の行で止まる。
5. 変数の中身を見ながら進める。

| キー | 動き |
|---|---|
| `F8` | 次の行へ進む |
| `F7` | メソッドの中に入る |
| `F9` | 次の赤い丸まで進む |
| `Ctrl + F2` | 終了する（赤い四角の停止ボタンでもよい） |

デバッグの画面で `Ctrl + C` を押すと文字のコピーとして扱われ、Rails は止まらないことがある。止めるときは停止ボタンか `Ctrl + F2` を使う。
起動時の `Warning: ... on_worker_boot ...` は、`config/puma.rb` の本番用の設定が開発では使われないというお知らせで、気にしなくてよい。

## テスト

コンテナの画面のターミナルで実行する。

```bash
# bin/dev を動かしていないときは、先に CSS を作る
bin/rails tailwindcss:build

bundle exec rspec
```

## 終了

1. Rails を止める（`bin/dev` は `Ctrl + C`、デバッグは停止ボタンか `Ctrl + F2`）。
2. RubyMine を閉じる。
3. WSL のターミナルで、リポジトリのフォルダに移動してコンテナを止める。

   ```bash
   docker compose stop
   ```

## 2つの画面の見分け方

| | WSL 側 | コンテナの中 |
|---|---|---|
| RubyMine のプロジェクト名 | リポジトリのフォルダ名 | `app` |
| ターミナルの行の先頭 | `ユーザー名@PC名` | `$` |
| `pwd` の結果 | `/home/...` | `/app` |
| 実行するもの | `docker compose ...` | `bin/dev`、`bin/rails ...`、`bundle exec ...` |

## `docker compose up -d` を実行しない理由

Dev Container を使っている間は、`docker compose up -d` を実行しない。

- `docker-compose.local.yml` だけで起動すると、`app` は最初に `bin/dev` を動かす。
- Dev Container では、`devcontainer.json` の `overrideCommand` により、`app` は何もせず待機する。
- `up -d` は、この違いを「設定が変わった」と判断して `app` を作り直す。そのため RubyMine の接続が切れる。

ソースは WSL のフォルダに、DB のデータと gem はボリュームにあるので、作り直しても消えない。
止めたコンテナをそのまま再開するときは、`docker compose start` を使う。
Dev Container をやめて以前の方式に戻すときは、`docker compose up -d` を実行する。

## Ruby の版を上げたとき

`Dockerfile.local` の Ruby の版を変えたら、コンテナを作り直す。
RubyMine は `docker compose build` のイメージとは別に、自分用のイメージ（名前が `jb-` で始まる）を作って使い回す。
そのため `docker compose build` だけでは、古い Ruby のままになる。

1. RubyMine を閉じる。
2. WSL のターミナルで、リポジトリのフォルダに移動して実行する。

   ```bash
   # app が使っているイメージの名前（jb-...-uid）を確かめる
   docker compose ps -a app --format '{{.Image}}'

   # app コンテナだけを消す（DB のデータと gem は残る）
   docker compose rm -sf app

   # 上で確かめた名前のイメージを消す
   docker image rm <jb-...-uid>
   ```

3. RubyMine で `コンテナーで開き直す` を押す。
4. コンテナの画面のターミナルで `ruby -v` を実行し、新しい版になったことを確かめる。

## 困ったとき

| 症状 | 対処 |
|---|---|
| 「Ruby インタープリターが構成されていません」 | 「コンテナの Ruby を選ぶ」の設定をする |
| `GemNotFound` | WSL 側で動いている。コンテナの画面で実行する。デバッグのときは Ruby SDK も確かめる |
| `A server is already running` | もう一方の起動方法を止める。Rails が動いていなければ `rm -f tmp/pids/server.pid` |
| 「デバッグ gem を検出しませんでした」 | `インストール` を押す（初回だけ） |
| デバッグ起動でブラウザが開けない | 実行設定の IP アドレスを `0.0.0.0` にする |
| ブラウザが読み込み中のまま | 赤い丸の行で止まっている。`F9` で進める |
| Ruby の版を上げたのに `ruby -v` が古いまま | 「Ruby の版を上げたとき」の手順で、RubyMine 用のイメージを作り直す |
| `docker compose up -d` を実行してしまった | `docker compose stop` の後、WSL 側の画面で「コンテナーで開き直す」 |

**注意：** `docker compose down -v` は DB のデータまで消えるので、使わない。
