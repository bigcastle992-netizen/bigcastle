// Renders the real React components to static HTML and wraps it into one self-contained page.
// Needs (dev): react react-dom class-variance-authority clsx tailwind-merge esbuild
// Usage: node build-preview.mjs [out.html] [--css compiled.css]
//   default output loads Tailwind from the CDN; --css inlines a compiled stylesheet instead (offline check).
import { build } from "esbuild"
import { createRequire } from "node:module"
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs"
import { tmpdir } from "node:os"
import path from "node:path"
import { fileURLToPath } from "node:url"

const here = path.dirname(fileURLToPath(import.meta.url))
const args = process.argv.slice(2)
const cssIdx = args.indexOf("--css")
const compiledCss = cssIdx >= 0 ? readFileSync(args[cssIdx + 1], "utf8") : null
const out = path.resolve(args.find((a, i) => !a.startsWith("--") && (cssIdx < 0 || i !== cssIdx + 1)) ?? path.join(here, "preview.html"))

const tmp = mkdtempSync(path.join(tmpdir(), "preview-"))
const bundle = path.join(tmp, "entry.cjs")
await build({
  entryPoints: [path.join(here, "preview-entry.tsx")], outfile: bundle, bundle: true, platform: "node",
  format: "cjs", jsx: "automatic", logLevel: "error", nodePaths: [process.env.NODE_MODULES || path.join(process.cwd(), "node_modules")],
})
const { markup } = createRequire(import.meta.url)(bundle)
const tokens = readFileSync(path.join(here, "../tokens/tokens.css"), "utf8")
const preset = createRequire(import.meta.url)(path.join(here, "tailwind-preset.cjs"))

const tailwind = compiledCss
  ? `<style>${compiledCss}</style>`
  : `<script src="https://cdn.tailwindcss.com/3.4.17"></script>\n<script>tailwind.config = ${JSON.stringify({ theme: preset.theme })}</script>`

const html = `<!doctype html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>컴포넌트 미리보기 (샘플)</title>
<link href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans+KR:wght@400;500;600;700&display=swap" rel="stylesheet">
<style>/* inlined from tokens/tokens.css */
${tokens}</style>
${tailwind}
<style>body{margin:0;background:var(--color-background);color:var(--color-foreground);font:400 16px/1.5 var(--font-body);word-break:keep-all;font-variant-numeric:tabular-nums}</style>
</head>
<body>
${markup()}
<script>
document.getElementById('theme-switch').addEventListener('click', function (e) {
  var b = e.target.closest('button'); if (!b) return;
  var v = b.dataset.themeValue, root = document.documentElement;
  if (v === 'system') root.removeAttribute('data-theme'); else root.setAttribute('data-theme', v);
  this.querySelectorAll('button').forEach(function (x) { x.setAttribute('aria-pressed', String(x === b)); });
});
</script>
</body>
</html>
`
writeFileSync(out, html)
console.log("wrote", out, `(${html.length} bytes, ${compiledCss ? "compiled css" : "tailwind CDN"})`)
