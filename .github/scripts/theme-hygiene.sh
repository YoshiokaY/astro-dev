#!/usr/bin/env bash
# WordPressテーマ リポジトリの衛生チェック
#
# 検査するのは「gitで管理されているファイル」だけです（.gitignore済みのものは対象外）。
#   1. 含めてはいけないファイル        … .github/hygiene/forbidden-files.txt
#   2. 内容の禁止パターン              … .github/hygiene/content-patterns.txt
#   3. 社内ドメイン等の非公開パターン  … 環境変数 HYGIENE_INTERNAL_PATTERNS（1行1正規表現）
#   4. 画像のEXIFに残った位置情報      … exiftool がある場合のみ
#   5. 同梱ライブラリの棚卸し          … Dependabotが見えないライブラリを一覧化（失敗にはしない）
#
# 環境変数:
#   HYGIENE_CONF_DIR            設定ディレクトリ（既定: .github/hygiene）
#   HYGIENE_FAIL_ON             error（既定）/ warning / never
#   HYGIENE_INTERNAL_PATTERNS   非公開の禁止パターン（改行区切り）。リポジトリのSecretsから渡す
#
# 正規表現の書き間違いは「検出0件」と区別できないため、HYGIENE_FAIL_ON に関係なく失敗（終了コード2）にします。
#
# ローカル実行（Macの標準のbashでも動きます）: bash .github/scripts/theme-hygiene.sh

set -uo pipefail
export LC_ALL=C.UTF-8 2>/dev/null || true

CONF_DIR="${HYGIENE_CONF_DIR:-.github/hygiene}"
FAIL_ON="${HYGIENE_FAIL_ON:-error}"
IN_GHA="${GITHUB_ACTIONS:-false}"
SUMMARY="${GITHUB_STEP_SUMMARY:-/dev/null}"

errors=0; warnings=0; notices=0; config_errors=0
declare -a REPORT_ROWS=()

cd "$(git rev-parse --show-toplevel)" || { echo "gitリポジトリ内で実行してください" >&2; exit 2; }

# 日本語などのファイル名がエスケープされないようにする
git() { command git -c core.quotepath=off "$@"; }

# ---------- 共通 ----------
gha_escape() { local s="$1"; s="${s//'%'/'%25'}"; s="${s//$'\r'/'%0D'}"; s="${s//$'\n'/'%0A'}"; printf '%s' "$s"; }
gha_prop()   { local s; s="$(gha_escape "$1")"; s="${s//':'/'%3A'}"; s="${s//','/'%2C'}"; printf '%s' "$s"; }

report() { # level file line title message
  local level="$1" file="$2" line="$3" title="$4" msg="$5"
  case "$level" in
    error) errors=$((errors+1));; warning) warnings=$((warnings+1));; *) notices=$((notices+1)); level=notice;;
  esac
  if [[ "$IN_GHA" == "true" ]]; then
    local loc
    loc="file=$(gha_prop "$file")"
    [[ -n "$line" ]] && loc+=",line=$line"
    echo "::${level} ${loc},title=$(gha_prop "$title")::$(gha_escape "$msg")"
  else
    printf '[%s] %s%s  %s — %s\n' "$level" "$file" "${line:+:$line}" "$title" "$msg"
  fi
  REPORT_ROWS+=("| ${level} | \`${file}${line:+:$line}\` | ${title} |")
}

read_conf() { # 空行と # コメント行を除いて出力
  [[ -f "$1" ]] || return 0
  grep -v -E '^[[:space:]]*(#|$)' "$1" || true
}

declare -a EXCLUDES=() CONTENT_EXCLUDES=()
while IFS= read -r p; do EXCLUDES+=(":(exclude,glob)$p"); done < <(read_conf "$CONF_DIR/allowlist.txt")
CONTENT_EXCLUDES=(${EXCLUDES[@]+"${EXCLUDES[@]}"})
while IFS= read -r p; do CONTENT_EXCLUDES+=(":(exclude,glob)$p"); done < <(read_conf "$CONF_DIR/content-allowlist.txt")

# ---------- 1. 含めてはいけないファイル ----------
check_forbidden_files() {
  local sev glob reason f
  while IFS='|' read -r sev glob reason; do
    [[ -z "$glob" ]] && continue
    while IFS= read -r -d '' f; do
      report "$sev" "$f" "" "含めてはいけないファイル" "$reason"
    done < <(git ls-files -z -- ":(glob)$glob" ${EXCLUDES[@]+"${EXCLUDES[@]}"})
  done < <(read_conf "$CONF_DIR/forbidden-files.txt")
}

# ---------- 2/3. 内容の禁止パターン ----------
config_error() { # title message
  config_errors=$((config_errors+1))
  if [[ "$IN_GHA" == "true" ]]; then echo "::error title=$(gha_prop "$1")::$(gha_escape "$2")"; else printf '[設定エラー] %s — %s\n' "$1" "$2"; fi
  REPORT_ROWS+=("| 設定エラー | - | $1: $2 |")
}

grep_pattern() { # sev globs(csv) title regex [非公開パターンの番号]
  local sev="$1" globs="$2" title="$3" regex="$4" secret_no="${5:-}" g x hit hits rc file rest lineno content
  local -a specs=()
  IFS=',' read -r -a g <<< "$globs"
  for x in "${g[@]}"; do specs+=(":(glob)$x"); done
  # git grep の終了コード: 0=一致あり、1=一致なし、それ以外=正規表現の誤りなど
  hits="$(git grep -n -I -P -e "$regex" -- "${specs[@]}" ${CONTENT_EXCLUDES[@]+"${CONTENT_EXCLUDES[@]}"} 2>/dev/null)"; rc=$?
  if ((rc > 1)); then
    if [[ -n "$secret_no" ]]; then
      config_error "正規表現が正しくありません" "HYGIENE_INTERNAL_PATTERNS の ${secret_no} 番目のパターンを確認してください"
    else
      config_error "正規表現が正しくありません" "content-patterns.txt の「${title}」を確認してください"
    fi
    return
  fi
  [[ -z "$hits" ]] && return
  while IFS= read -r hit; do
    file="${hit%%:*}"; rest="${hit#*:}"; lineno="${rest%%:*}"; content="${rest#*:}"
    if [[ -n "$secret_no" ]]; then
      content="該当箇所はログに出しません。ファイルの該当行を確認してください"
    else
      content="$(printf '%s' "$content" | sed -E 's/^[[:space:]]+//' | cut -c1-120)"
    fi
    report "$sev" "$file" "$lineno" "$title" "$content"
  done <<< "$hits"
}

check_content_patterns() {
  local line sev globs title regex
  while IFS= read -r line; do
    sev="${line%%|*}";   line="${line#*|}"
    globs="${line%%|*}"; line="${line#*|}"
    title="${line%%|*}"; regex="${line#*|}"
    [[ -z "$regex" ]] && continue
    grep_pattern "$sev" "$globs" "$title" "$regex"
  done < <(read_conf "$CONF_DIR/content-patterns.txt")
}

check_internal_patterns() {
  [[ -z "${HYGIENE_INTERNAL_PATTERNS:-}" ]] && { echo "ℹ️ HYGIENE_INTERNAL_PATTERNS が未設定のため、社内ドメイン等のチェックは省略しました"; return; }
  local p n=0
  while IFS= read -r p; do
    p="${p%$'\r'}"; [[ -z "$p" || "$p" == \#* ]] && continue
    n=$((n+1))
    # パターンと一致した行の内容はログに出さない（非公開情報のため）
    grep_pattern error "**" "社内ドメイン・社内アドレス等（非公開パターン）" "$p" "$n"
  done <<< "$HYGIENE_INTERNAL_PATTERNS"
}

# ---------- 4. EXIF位置情報 ----------
check_exif_gps() {
  if ! command -v exiftool >/dev/null 2>&1; then
    echo "ℹ️ exiftool が無いため、画像の位置情報チェックは省略しました"; return
  fi
  local list f
  list="$(mktemp)"
  git ls-files -- ':(glob)**/*.jpg' ':(glob)**/*.jpeg' ':(glob)**/*.JPG' ':(glob)**/*.JPEG' \
    ':(glob)**/*.png' ':(glob)**/*.heic' ':(glob)**/*.tif' ':(glob)**/*.tiff' ':(glob)**/*.webp' \
    ${EXCLUDES[@]+"${EXCLUDES[@]}"} > "$list"
  [[ -s "$list" ]] || { rm -f "$list"; return; }
  while IFS= read -r f; do
    [[ -n "$f" ]] && report error "$f" "" "画像に位置情報（GPS）" "EXIFに撮影位置が残っています。exiftool -gps:all= で削除してください"
  done < <(exiftool -q -q -m -if '$GPSLatitude or $GPSPosition' -p '$Directory/$FileName' -@ "$list" 2>/dev/null | sed 's#^\./##')
  rm -f "$list"
}

# ---------- 5. 同梱ライブラリの棚卸し ----------
declare -a LIB_ROWS=()
inventory_vendored() {
  local f name version managed manifest=""
  [[ -f package.json ]] && manifest+="$(cat package.json)"
  [[ -f composer.json ]] && manifest+="$(cat composer.json)"
  # ファイルの先頭6000バイトから「ライブラリ名 … バージョン」を探す（grep -P はMacで使えないため perl を使用）
  while IFS=$'\t' read -r f name version; do
    if grep -qi "\"$name" <<< "$manifest"; then managed="package.json / composer.json で管理"; else managed="⚠️ 管理外（Dependabotの対象外）"; fi
    LIB_ROWS+=("| \`$f\` | $name $version | $managed |")
  done < <(git ls-files -z -- ':(glob)**/*.js' ':(glob)**/*.php' ':(exclude,glob)**/node_modules/**' ${EXCLUDES[@]+"${EXCLUDES[@]}"} \
    | perl -0 -ne 'chomp; my $f = $_; open(my $h, "<", $f) or next; read($h, my $s, 6000); close $h; $s //= "";
        if ($s =~ /\b(jquery|gsap|scrolltrigger|swiper|slick|splide|bootstrap|lodash|smarty|phpmailer|tcpdf|guzzle|lightbox|magnific|isotope|masonry|vue|react)(?:\b|_)[^\n]{0,40}?v?(\d+\.\d+(?:\.\d+)?)/i) { print "$f\t", lc($1), "\t$2\n" }')
}

# ---------- 実行 ----------
echo "🔍 WordPressテーマ衛生チェック（設定: ${CONF_DIR}）"
check_forbidden_files
check_content_patterns
check_internal_patterns
check_exif_gps
inventory_vendored

{
  echo "## 🧹 WordPressテーマ衛生チェック"
  echo
  echo "| error | warning | notice |"
  echo "|---:|---:|---:|"
  echo "| $errors | $warnings | $notices |"
  echo
  if ((${#REPORT_ROWS[@]})); then
    echo "<details><summary>検出一覧（${#REPORT_ROWS[@]}件）</summary>"
    echo
    echo "| 重大度 | 場所 | 内容 |"
    echo "|---|---|---|"
    printf '%s\n' "${REPORT_ROWS[@]}"
    echo
    echo "</details>"
  fi
  if ((${#LIB_ROWS[@]})); then
    echo
    echo "### 📦 同梱ライブラリ（ファイルに直接含まれているもの）"
    echo
    echo "| ファイル | 検出 | 管理状態 |"
    echo "|---|---|---|"
    printf '%s\n' "${LIB_ROWS[@]}"
  fi
} >> "$SUMMARY"

if [[ "$IN_GHA" != "true" && ${#LIB_ROWS[@]} -gt 0 ]]; then
  echo; echo "📦 同梱ライブラリ:"; printf '  %s\n' "${LIB_ROWS[@]}"
fi

echo
echo "結果: error=$errors warning=$warnings notice=${notices}（失敗条件: ${FAIL_ON}）"
if ((config_errors > 0)); then echo "設定エラーが ${config_errors} 件あるため、失敗にします"; exit 2; fi
case "$FAIL_ON" in
  never)   exit 0 ;;
  warning) (( errors + warnings > 0 )) && exit 1 ;;
  *)       (( errors > 0 )) && exit 1 ;;
esac
exit 0
