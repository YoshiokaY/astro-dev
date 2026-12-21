import fs from "fs";
import path from "path";
import { fileURLToPath } from "url";

// 書き換え対象の属性
const LINK_ATTRS = ["href", "src", "srcset", "poster", "component-url", "renderer-url"];

// 開始タグ（属性値に「>」を含む media="(width >= 48em)" などにも対応）
const TAG_PATTERN = /<[a-z](?:[^"'>]|"[^"]*"|'[^']*')*>/gi;
const LINK_ATTR_PATTERN = new RegExp(`(\\s(${LINK_ATTRS.join("|")})=)("[^"]*"|'[^']*'|[^\\s"'>]+)`, "gi");
const STYLE_ATTR_PATTERN = /(\sstyle=)("[^"]*"|'[^']*')/gi;
const STYLE_TAG_PATTERN = /(<style\b[^>]*>)([\s\S]*?)(<\/style>)/gi;

/**
 * 相対パス変換 - ビルド後のHTMLとCSS内のルート相対パスを相対パスに書き換える
 * 他の統合が書き換えたパスも対象にするため、integrationsの最後に置くこと
 */
function relativeLinksIntegration() {
  let base = "/";

  return {
    name: "relative-links",
    hooks: {
      "astro:config:done": ({ config }) => {
        base = normalizeBase(config.base);
      },
      "astro:build:done": async ({ dir }) => {
        const outputDir = fileURLToPath(dir);
        const files = await fs.promises.readdir(outputDir, { recursive: true });

        for (const file of files) {
          if (!/\.(html|css)$/.test(file)) continue;

          const filePath = path.join(outputDir, file);
          const content = await fs.promises.readFile(filePath, "utf-8");
          const prefix = getRelativePrefix(filePath, outputDir);
          const result = file.endsWith(".html") ? replaceHtml(content, base, prefix) : replaceCssUrls(content, base, prefix);

          if (result !== content) await fs.promises.writeFile(filePath, result, "utf-8");
        }
      },
    },
  };
}

/**
 * ベースパスの前後を「/」に揃える
 */
function normalizeBase(base = "/") {
  const trimmed = base.replace(/^\/+|\/+$/g, "");
  return trimmed ? `/${trimmed}/` : "/";
}

/**
 * ファイルから出力ルートまでの相対パスを取得（例: ./、../）
 */
function getRelativePrefix(filePath, outputDir) {
  const relativePath = path.relative(path.dirname(filePath), outputDir).split(path.sep).join("/");
  return `${relativePath || "."}/`;
}

/**
 * ベースパスで始まるパスを相対パスに変換（「//」で始まる外部URLは対象外）
 */
function toRelative(url, base, prefix) {
  if (!url.startsWith(base) || url[base.length] === "/") return url;
  return prefix + url.slice(base.length);
}

/**
 * HTML内のリンク属性・style属性・styleタグを処理
 */
function replaceHtml(html, base, prefix) {
  return html
    .replace(STYLE_TAG_PATTERN, (match, open, css, close) => open + replaceCssUrls(css, base, prefix) + close)
    .replace(TAG_PATTERN, (tag) =>
      tag
        .replace(LINK_ATTR_PATTERN, (match, before, name, value) => {
          const quote = /^["']/.test(value) ? value[0] : "";
          const url = quote ? value.slice(1, -1) : value;
          return before + quote + replaceAttrValue(name, url, base, prefix) + quote;
        })
        .replace(STYLE_ATTR_PATTERN, (match, before, value) => before + replaceCssUrls(value, base, prefix))
    );
}

/**
 * 属性値を処理（srcsetはカンマ区切りの各候補を変換）
 */
function replaceAttrValue(name, value, base, prefix) {
  if (name.toLowerCase() !== "srcset") return toRelative(value, base, prefix);
  return value.replace(/(^\s*|,\s*)([^\s,]+)/g, (match, separator, url) => separator + toRelative(url, base, prefix));
}

/**
 * CSS内のurl()を処理
 */
function replaceCssUrls(css, base, prefix) {
  return css.replace(/(url\(\s*["']?)([^"')]+)/gi, (match, before, url) => before + toRelative(url, base, prefix));
}

export default relativeLinksIntegration;
