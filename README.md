# astro-dev
コンポーネント指向のAstro開発環境

## 🎯 概要

企業サイトや静的サイト制作に最適化されたAstro.js開発環境です。再利用可能なコンポーネント設計を中心とした高速な開発体験と本格的な画像最適化機能を備えています。

静的HTML制作（デザイン反映）から、同じソースを元にWordPressテーマを生成する開発フローに対応しています。

- **静的ビルド** → `htdocs/` にHTML出力（デザイン確認・静的納品用）
- **WPテーマビルド** → `htdocs_wp/` にPHPテンプレート出力（Docker上のWordPressに直接マウント）

## ✨ 主要機能

### 🖼️ 画像最適化
- **自動WebP変換** - .jpg/.jpeg/.png/.gif → .webp に置換（HTML/CSS/PHPの参照パスも自動書き換え）
- **画像圧縮** - JPEG（85%品質）、PNG（80%品質）最適化（WebP変換OFF時に動作）
- **ビルドキャッシュ** - 最適化済み画像を内容ハッシュでキャッシュし、2回目以降のビルドを高速化
- **並列処理** - CPUコア数ぶん並列でエンコードし、ビルド時間を短縮
- **SVG最適化** - 不要な要素を自動削除
- **除外設定** - OGP画像、ファビコンなどを自動除外

### 🛠️ 開発環境
- **Astro 7 / Vite 8** - 最新の静的サイトジェネレーター（Rustコンパイラ・Rolldownバンドラー標準）
- **TypeScript** - 型安全な開発（strict mode）
- **TailwindCSS v4** - 最新のユーティリティファーストCSS
- **SCSS** - グローバル変数・mixin・function対応
- **パスエイリアス** - `@/` で src/ 配下にアクセス

### 🎨 コンポーネント設計
- **再利用可能なコンポーネント** - モジュール化された編集可能なUIパーツ
- **レイアウトコンポーネント** - 共通レイアウトの統一管理
- **パーツコンポーネント** - ページ固有の部品管理
- **レスポンシブ対応** - モバイルファースト設計
- **jQuery** - レガシーライブラリサポート
- **アクセシビリティ** - JSX-a11y対応

### 📋 コード品質
- **ESLint** - JavaScript/TypeScript/Astro対応
- **Stylelint** - SCSS品質管理
- **MarkupLint** - HTML/PHP検証
- **Prettier** - コード自動整形
- **TypeScript Check** - 型検証

### ✅ テスト・計測
- **Playwright + axe-core** - アクセシビリティ自動テスト
- **Lighthouse CI** - パフォーマンス・SEO計測

### 🐘 WordPressテーマ開発
- **PHPテンプレート自動生成** - AstroページからWordPressテーマを生成（header/footer自動分割）
- **手作りテンプレート優先** - `src/public/wp/` 配下のPHPファイルは自動生成より優先
- **Docker開発環境** - WordPress + MySQL + phpMyAdmin + MailHogをワンコマンド構築
- **固定ページ自動作成** - テーマ内の `page-*.php` から固定ページを自動登録
- **ウォッチビルド** - ソース変更を検知して自動再ビルド + Browser Syncリロード

## 📁 プロジェクト構造

```
src/
├── components/             # 再利用可能なコンポーネント
│   ├── Breadcrumbs.astro   # パンくずリスト
│   ├── Gnavi.astro         # グローバルナビゲーション
│   ├── LowerTitle.astro    # 下層ページタイトル
│   ├── NewsCard.astro      # ニュースカード
│   ├── Picture.astro       # 画像コンポーネント（WebP対応）
│   ├── ServiceCard.astro   # サービスカード
│   └── SetTime.astro       # 日時表示コンポーネント
├── layouts/                # レイアウトコンポーネント
│   ├── Layout.astro        # 🔧 メインレイアウト（編集の起点）
│   ├── Common.astro        # サイト共通設定・変数
│   ├── Head.astro          # head要素の管理
│   ├── Header.astro        # 🎨 ヘッダー（編集可能）
│   ├── Footer.astro        # 🎨 フッター（編集可能）
│   ├── BeginHead.astro     # headタグ開始直後の挿入エリア
│   ├── BeginBody.astro     # bodyタグ開始直後の挿入エリア
│   └── JsonLd.astro        # 構造化データ
├── pages/                  # ページとコンポーネントパーツ
│   ├── index.astro         # 🏠 トップページ
│   ├── about/              # 📄 Aboutページ
│   │   └── index.astro
│   ├── sample/             # 📄 サンプルページ
│   │   └── index.astro
│   └── _parts/             # 📦 ページ固有コンポーネント
│       ├── _top/           # トップページ専用パーツ
│       ├── _about/         # Aboutページ専用パーツ
│       └── _sample/        # サンプルページ専用パーツ
├── scss/                   # スタイルシート（コンポーネント対応）
│   ├── abstracts/          # 設計トークン
│   │   ├── _variables.scss # 🎨 デザイントークン（編集推奨）
│   │   ├── _mixins.scss    # 共通mixin
│   │   ├── _functions.scss # SCSS関数
│   │   └── _config.scss    # 設定値
│   ├── base/               # ベーススタイル
│   ├── components/         # 🧩 コンポーネント専用スタイル
│   │   ├── _c_ttl.scss     # タイトルコンポーネント
│   │   ├── _c_bread.scss   # パンくずコンポーネント
│   │   ├── _c_navi.scss    # ナビゲーションコンポーネント
│   │   └── ...             # アコーディオン・モーダル・タブ等
│   ├── layouts/            # レイアウト専用スタイル
│   │   ├── _l_header.scss  # ヘッダーレイアウト
│   │   ├── _l_footer.scss  # フッターレイアウト
│   │   └── _l_main.scss    # メインレイアウト
│   ├── pages/              # ページ固有スタイル
│   │   ├── _top.scss       # トップページ
│   │   ├── _about.scss     # Aboutページ
│   │   └── _sample.scss    # サンプルページ
│   └── vendors/            # 外部ライブラリ
├── js/                     # JavaScript（コンポーネント対応）
│   ├── app.js              # 🔧 メインJS（編集の起点）
│   └── class/              # クラス定義・モジュール
└── public/                 # 静的ファイル
    ├── _assets/img/        # 🖼️ 画像アセット
    ├── favicon.ico         # ファビコン
    └── wp/                 # 🐘 WordPressテーマの手作りテンプレート
        └── wp-content/themes/my-theme/
            ├── functions.php   # テーマ機能（style.css読み込み等）
            ├── style.css       # テーマ宣言
            ├── 404.php / index.php
            └── fn/             # 機能別PHPモジュール

plugins/                    # ビルド用カスタムプラグイン
├── phpOutput.js            # HTML→PHPテンプレート変換
├── themeFiles.js           # 手作りテンプレートの配置制御
├── watchTask.js            # ウォッチビルド + Browser Sync
├── convertWebp.js          # WebP変換
├── imageOptimizer.js       # 画像最適化
└── imageCache.js           # 画像最適化キャッシュ

docker/                     # Docker環境設定（WordPress開発用）
```

### ビルド出力先

```
htdocs/                     # 静的ビルド出力（pnpm run build）
└── index.html, _assets/ など

htdocs_wp/                  # WPテーマビルド出力（pnpm run build:wp）
└── wp/wp-content/themes/{テーマ名}/
    ├── header.php / footer.php   # 自動分割生成
    ├── front-page.php             # index.html から変換
    ├── page-{slug}.php            # サブページから変換
    └── functions.php など         # src/public/wp から配置
```

静的ビルドとWPテーマビルドは出力先が完全に分離されており、互いに影響しません。

## 🚀 開発開始

### 必要な環境
- Node.js >= 24.15.0
- pnpm 11系（ビルドスクリプトの許可設定は `pnpm-workspace.yaml` の `allowBuilds` で管理）
- Docker Desktop（WordPressテーマ開発時のみ）

> パッケージ管理はpnpmに統一しています。lockファイルは `pnpm-lock.yaml` のみをコミットしてください。

### セットアップ
```bash
# 依存関係をインストール
pnpm install

# 環境変数ファイルを作成（初回のみ）
cp .env.example .env

# 開発サーバー起動
pnpm start
# → http://localhost:3000 でアクセス
```

## 📝 開発コマンド

### 基本コマンド
```bash
pnpm start                # 開発サーバー起動
pnpm run build            # 静的ビルド（htdocs/に出力）
pnpm run build:wp         # WPテーマビルド（htdocs_wp/に出力）
pnpm run preview          # ビルド結果をプレビュー
pnpm run watch            # ウォッチビルド + 開発サーバー（WPテーマ開発用）
```

### 画像最適化キャッシュ
ビルドのたびに最適化済み画像をキャッシュ（`node_modules/.cache/image-optimizer/`）し、変更のない画像はエンコードをスキップします。画像を差し替えれば内容ハッシュが変わり自動で再生成されるため、通常は手動操作は不要です。

```bash
pnpm run image:clear      # キャッシュを削除するだけ
pnpm run build:fresh      # キャッシュ削除 → 静的ビルドを一から最適化（緊急用）
pnpm run build:wp:fresh   # キャッシュ削除 → WPテーマビルドを一から最適化（緊急用）
```

### WordPress開発コマンド
```bash
pnpm run setup:new        # 新規WordPress環境を構築（起動 + 初期設定）
pnpm run setup:restore    # ダンプファイルから環境を復元
pnpm run wp:up            # Dockerコンテナ起動
pnpm run wp:down          # Dockerコンテナ停止
pnpm run wp:init          # WordPress初期設定（インストール・テーマ有効化・固定ページ作成）
pnpm run destroy          # 全データ削除（コンテナ・ボリューム・ビルド成果物）
```

### コード品質管理
```bash
# 全リンター実行
pnpm run lint:all         # JavaScript + CSS + HTML

# 個別実行
pnpm run lint            # JavaScript/TypeScript/Astro
pnpm run lint:css        # SCSS
pnpm run lint:markup     # HTML/PHP

# CI用（レポート出力）
pnpm run lint:ci             # 全リンターのCI用実行
```

### WordPressテーマの衛生チェック
```bash
bash .github/scripts/theme-hygiene.sh   # ローカルで実行（PR作成時はCIで自動実行）
```

含めてはいけないファイル（`.env`・DBダンプなど）、残ったデバッグコード、仮データ、画像の位置情報を検出します。画像の位置情報は、ローカルでは `exiftool` がある場合だけ検査します。

- **検査から外す**: `.github/hygiene/allowlist.txt`（すべての検査）または `content-allowlist.txt`（内容の検査だけ）にパスを追加します。`public/wp/wp-content/plugins/` は除外済みです。自作プラグインを置く場合は、除外を外部のプラグインだけに絞ってください
- **社内ドメインなどを禁止する**（任意）: GitHubの Settings → Secrets and variables → Actions → **Secrets** に `HYGIENE_INTERNAL_PATTERNS` を登録します（1行1正規表現。例: `example\.co\.jp`）
- **報告だけにする**: 同じ画面の **Variables** に `HYGIENE_FAIL_ON` を `never` で登録します

### 秘密情報の検査（gitleaks）
PR作成時と `main`・`feature/update-wp` へのpush時に、CIがパスワードやAPIキーの混入を検査します（PRはそのPRのコミット、pushは全履歴）。設定は `.gitleaks.toml` です。

検出されたときは、次の順で対応します。

1. **本物の秘密情報なら、まず無効化します**（パスワードの変更・キーの再発行）。ファイルから消しても、Gitの履歴には残ります
2. ファイルから削除し、環境変数などに移します
3. ジョブのサマリーに出る `Fingerprint` を、ルートの `.gitleaksignore` に1行ずつ追加します（誤検知の場合は、この手順だけ行います）

### PHPのセキュリティ検査（PHPCS / Semgrep）
同じタイミングで、ビルド後のテーマ（`htdocs_wp/wp/wp-content/themes`）を検査します。`src/` を変更したら、`pnpm run build:wp` の結果も一緒にコミットしてください。テーマの場所を変えた場合は、`.github/workflows/wp-theme-security.yml` の `THEME_DIR` も変更します。

- **PHPCS**: エスケープ漏れや入力値の未検証などを検出します（PRは変更したPHPファイルだけ）。最初は報告だけの設定です（構文エラーは常に失敗）。既存の指摘を直し終えたら、GitHubの Variables に `PHPCS_FAIL_ON` を `error` で登録すると、CIが失敗するようになります
- **Semgrep**: SQLインジェクションなど、危険な値の流れを検出します。検出が1件でもあれば失敗します

```bash
# PHPCSをローカルで実行（PHPとComposerが必要。composer install は初回のみ）
(cd .github/tools && composer install)
.github/tools/vendor/bin/phpcs --standard=phpcs.xml.dist htdocs_wp/wp/wp-content/themes

# 検査ツールの更新（Dependabotの対象外なので、ときどき実行して composer.lock をコミット）
(cd .github/tools && composer update)
```

誤検知は、該当行に理由を付けて除外します（PHPCS: `// phpcs:ignore ルール名 -- 理由`、Semgrep: `// nosemgrep: ルールID`）。

### ワークフローの検査（actionlint / zizmor）
同じタイミングで、`.github/workflows/` の書き間違いと安全性の問題（SHAで固定していないAction、脆弱性が公表されたActionなど）を検査します。問題がないと判断したzizmorの指摘は、該当行の末尾に `# zizmor: ignore[ルール名]` を付け、直前の行に理由を書いて除外します。

### アクセシビリティテスト（Playwright + axe-core）
```bash
pnpm run test:a11y:setup     # 初回のみ: ブラウザのインストール
pnpm run test:a11y           # アクセシビリティテスト実行
pnpm run test:a11y:ui        # UIモードで実行
pnpm run test:a11y:report    # レポート表示
```

### Lighthouse計測
```bash
pnpm run lighthouse          # 計測してレポートを開く
pnpm run lighthouse:ci       # CI用（レポートを開かない）
```

## ⚙️ 設定・カスタマイズ

### 環境変数による機能制御

`.env` ファイルはGit管理対象外です。初回セットアップ時にテンプレートからコピーしてください。

```bash
# .env ファイルを作成
cp .env.example .env
```

```bash
# .env ファイルで設定可能
VITE_COMPRESS_OUTPUT=true      # コード圧縮（デフォルト: true）
VITE_CSS_SPLIT=false           # CSS分離（デフォルト: false = 全てのcssファイルを統合）
VITE_IMAGEMIN=true             # 画像最適化（デフォルト: true）
VITE_CONVERT_TO_WEBP=true      # WebP変換（デフォルト: true）
VITE_ASSETS_DIR=_assets        # アセットディレクトリ名
VITE_BASE_PATH=/               # ベースパス
VITE_USE_RELATIVE_PATHS=false  # 相対パス使用（デフォルト: false = ルート相対）
VITE_SELF_HOSTED_FONTS=false   # フォント配信（true: セルフホスティング / false: CDN）
```

```bash
# WordPress開発用設定（抜粋）
SITE_NAME=my_site                          # Dockerコンテナ名のプレフィックス
VITE_THEME_NAME=my-theme                   # テーマ名（ビルド出力先・マウント先に使用）
THEME_PATH=htdocs_wp/wp/wp-content/themes  # テーママウント元（ビルド出力先と一致させる）
STATIC_OUTPUT_DIR=htdocs                   # 静的HTML参照先（固定ページのタイトル取得用）
```

> **注意**: `.env` にAPIキーやパスワードなどの機密情報を追加した場合でも、Git管理外のため安全です。設定項目を追加する際は `.env.example` にもテンプレートとして反映してください。

### フォント配信の切り替え

`VITE_SELF_HOSTED_FONTS` でGoogle Fontsの配信方法を切り替えられます。

| 設定値 | 配信方法 | 仕組み |
|---|---|---|
| `false`（デフォルト） | CDN | `src/layouts/Common.astro` の `webfont` に設定したGoogle Fonts URLを `<link>` で読み込み |
| `true` | セルフホスティング | Astro標準のFonts API（`fontProviders.google()`）がビルド時にフォントを取得し、`_assets/fonts/` に同梱 |

セルフホスティング時はCSS変数（`--font-noto-sans-jp`）でフォントを参照します。対象フォントを変更する場合は以下をセットで修正してください。

- **CDNの場合**: `src/layouts/Common.astro` の `webfont` URL
- **セルフホスティングの場合**: `astro.config.mjs` の `fonts` 設定（`name` / `cssVariable`）と `src/layouts/Head.astro` の `<Font cssVariable>` 

### サイト設定
- **共通設定**: `src/layouts/Common.astro` でサイト名、ドメイン、メニューを設定
- **レイアウト**: `src/layouts/Layout.astro` でページ共通レイアウト
- **スタイル**: `src/scss/abstracts/_variables.scss` でグローバル変数

## 📦 出力・デプロイ

### 静的サイト
- **出力先**: `htdocs/` ディレクトリ
- **アセット**: `htdocs/_assets/` 以下に整理
- **最適化**: 画像圧縮・WebP変換・コード最適化済み
- **静的ファイル**: そのままWebサーバーにアップロード可能

### WordPressテーマ
- **出力先**: `htdocs_wp/wp/wp-content/themes/{テーマ名}/` ディレクトリ
- **デプロイ**: テーマディレクトリごと本番のWordPressへアップロード

## 🐘 WordPressテーマ開発

### 開発フロー

```bash
# 1. テーマをビルド
pnpm run build:wp

# 2. WordPress環境を構築（初回のみ）
pnpm run setup:new
# → テーマ有効化・固定ページ自動作成まで完了

# 3. ウォッチビルド開始（src変更 → 自動再ビルド → ブラウザリロード）
pnpm run watch
```

| URL | 内容 |
|---|---|
| http://localhost:8080 | WordPress（テーマ開発用） |
| http://localhost:8080/wp-admin | 管理画面 |
| http://localhost:3001 | Browser Sync（ウォッチ時のプロキシ） |
| http://localhost:8082 | phpMyAdmin |
| http://localhost:8025 | MailHog（メール確認） |

### テンプレート変換ルール

`build:wp` 実行時、AstroページのHTMLは以下のルールでPHPテンプレートに変換されます。

| ソース | 出力 |
|---|---|
| `src/pages/index.astro` | `front-page.php` |
| `src/pages/{slug}/index.astro` | `page-{slug}.php` |
| `<meta slot="head" name="wp-template" content="single-news">` を含むページ | `single-news.php`（メタタグ指定が優先） |
| 最初の完全なHTML文書 | `header.php` / `footer.php` に自動分割 |

- アセットパスは `get_template_directory_uri()` ベースに自動書き換えされます
- `style.css` への `<link>` は削除されます（`functions.php` の `wp_head()` 経由で読み込み）
- 共通JS（`common.astro.js`）の `<script>` は `footer.php` から削除されます（`functions.php` の `wp_enqueue_script_module()` で読み込み）
- `src/pages/` の `.astro` に書いた `<script>`（ページ専用のJS）は、対応するテンプレートだけで読み込まれます。`functions.php` への追加は不要です

### 手作りテンプレートの優先

`src/public/wp/wp-content/themes/{テーマ名}/` に置いたPHPファイルは、ビルド時にテーマルートへ配置され、**自動生成より優先**されます（同名の自動生成はスキップ）。`functions.php` や `404.php` のほか、自動生成では難しいテンプレートを手書きしたい場合に使用してください。

> このディレクトリは静的ビルド（`pnpm run build`）では無視され、`htdocs/` には出力されません。

### 固定ページの自動作成

`pnpm run wp:init`（`setup:new` に含まれる）は、テーマ内の `page-*.php` を検出して同名スラッグの固定ページを自動作成します。ページタイトルは `htdocs/` の静的HTMLの `<h1>` から取得し、取得できない場合はスラッグ名になります。


## 🛠️ コンポーネント編集ガイド

### 編集の起点となるファイル

#### 🎨 デザイン・スタイル編集
- **グローバル変数**: `src/scss/abstracts/_variables.scss`
  - カラー、フォント、サイズなどのデザイントークン
- **メインレイアウト**: `src/layouts/Layout.astro`
  - ページ全体の構造とメタデータ
- **ヘッダー**: `src/layouts/Header.astro`
- **フッター**: `src/layouts/Footer.astro`

#### 📄 ページコンテンツ編集
- **トップページ**: `src/pages/index.astro`
- **ページ固有パーツ**: `src/pages/_parts/` 配下のコンポーネント
- **新規ページ**: `src/pages/` に `.astro` ファイルを作成

#### 🧩 再利用コンポーネント編集
- **共通コンポーネント**: `src/components/` 配下
- **対応するスタイル**: `src/scss/components/` 配下

### 開発ワークフロー

#### 1. 🚀 開発開始
```bash
# セットアップ
pnpm install

# 開発サーバー起動
pnpm start
```

#### 2. ⚙️ 環境設定
```bash
# .env ファイル作成・編集
VITE_COMPRESS_OUTPUT=true      # コード圧縮
VITE_IMAGEMIN=true             # 画像最適化
VITE_CONVERT_TO_WEBP=true      # WebP変換
VITE_ASSETS_DIR=_assets        # アセットディレクトリ名
VITE_BASE_PATH=/               # ベースパス
VITE_USE_RELATIVE_PATHS=false  # 相対パス使用
VITE_SELF_HOSTED_FONTS=false   # フォント配信（true: セルフホスティング / false: CDN）
```

#### 3. 🌐 サイト全体設定
```bash
# サイト基本情報・メニュー設定
src/layouts/Common.astro

# グローバル設定値
src/scss/abstracts/_config.scss
```

#### 4. 🎨 デザイン・レイアウト編集
```bash
# メインレイアウト編集
src/layouts/Layout.astro        # ページ構造
src/layouts/Header.astro        # ヘッダー
src/layouts/Footer.astro        # フッター

```

#### 5. 📄 ページ・コンテンツ編集
```bash
# 新規ページ作成
src/pages/new-page/index.astro

# ページ固有パーツ作成
src/pages/_parts/_new-page/_section.astro

# 対応スタイル作成
src/scss/pages/_new-page.scss
```

#### 6. 🧩 コンポーネント開発
```bash
# 再利用コンポーネント作成
src/components/NewComponent.astro

# コンポーネントスタイル
src/scss/components/_c_new.scss
```

#### 7. ✅ 品質チェック
```bash
# コード品質チェック
pnpm run lint:all

```

#### 8. 🚀 デプロイ準備
```bash
# 本番ビルド
pnpm run build

# プレビュー確認
pnpm run preview

# htdocs/ ディレクトリをサーバーにアップロード
```

### コンポーネント作成の流れ

1. **新しいコンポーネント作成**
   ```astro
   <!-- src/components/NewComponent.astro -->
   ---
   export interface Props {
     title: string;
     className?: string;
   }
   const { title, className = '' } = Astro.props;
   ---

   <div class={`new-component ${className}`}>
     <h2>{title}</h2>
   </div>
   ```

2. **専用スタイル作成**
   ```scss
   // src/scss/components/_c_new.scss
   .new-component {
     // コンポーネント専用スタイル
   }
   ```

3. **ページで使用**
   ```astro
   ---
   import NewComponent from '@/components/NewComponent.astro';
   ---
   <NewComponent title="タイトル" />
   ```

## 💡 よくある編集パターン

### トップページのセクション追加
```astro
<!-- src/pages/_parts/_top/_new-section.astro -->
---
export interface Props {
  title: string;
  description: string;
}
const { title, description } = Astro.props;
---

<section class="new-section">
  <div class="container">
    <h2>{title}</h2>
    <p>{description}</p>
  </div>
</section>
```

### グローバル色の変更
```scss
// src/scss/abstracts/_variables.scss
--color-prime: #ff0;    // プライマリーカラー
--color-second: #f00;  // セカンダリーカラー
--color-txt: #333;     // アクセントカラー
```

### 新しいページの作成
1. `src/pages/new-page/index.astro` を作成
2. 必要に応じて `src/pages/_parts/_new-page/` ディレクトリを作成
3. 専用スタイルを `src/scss/pages/_new-page.scss` に作成

## ⚠️ 注意事項

### WebP変換について
- **命名規則**: 元の拡張子を `.webp` に置換します（例: `sample.png` → `sample.webp`）。生成側（`plugins/imageOptimizer.js`）と参照パス書き換え側（`plugins/convertWebp.js`）は共通の命名関数を共有しています
- **ファイル名衝突**: 同一ディレクトリに拡張子違いの同名画像（例: `logo.png` と `logo.jpg`）があると、どちらも `logo.webp` になり後勝ちで上書きされます。検知時はビルドログに警告を出します
- **除外ファイル**: ファイル名に `noWebp` を含む画像は自動でWebP変換から除外されます
- **OGP画像**: `/ogimg/`、`/favicon/`、`/apple-touch-icon/`、`/android-chrome/` パスの画像は除外対象
- **外部画像**: `https://` で始まる外部画像URLは変換されません

### 画像最適化キャッシュについて
- **保存先**: `node_modules/.cache/image-optimizer/`（Git管理外）
- **キャッシュキー**: 元画像の内容ハッシュ + 出力形式・品質を含むため、画像の差し替えや品質設定の変更で自動的に再生成されます
- **モード別に独立**: WebP変換と画像圧縮はキャッシュを共有しないため、`.env` を切り替えても互いのキャッシュを壊しません
- **全再最適化**: キャッシュを無視して一からやり直したい場合は `pnpm run build:fresh`（静的）/ `pnpm run build:wp:fresh`（WP）を使用します

### スタイル設定
- **CSS Custom Properties**: `--color-*` 形式で定義されています（例: `--color-prime`）
- **Tailwind使用**: `text-prime`、`bg-prime`、`text-h1` 等のクラス名で使用可能
- **SCSS使用**: `color: $color-prime;`、`font-size: text-h1;` 等で使用可能
- **フォントサイズ**: PC/SP のレスポンシブ対応済み（`$h1: 64, 40` = PC:64px, SP:40px）
- **単位**: rem基準（1px = 0.1rem）の相対表記を使用

---
