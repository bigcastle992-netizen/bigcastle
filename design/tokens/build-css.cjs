#!/usr/bin/env node
// tokens.json -> tokens.css. Keeps references as var(--x) so semantic/dark overrides reach component tokens.
// (The stock design-system generate-tokens.cjs inlines resolved values, which breaks dark mode for components.)
// Usage: node design/tokens/build-css.cjs [tokens.json] [tokens.css]
const fs = require('fs'), path = require('path');
const dir = __dirname;
const src = path.resolve(process.argv[2] || path.join(dir, 'tokens.json'));
const out = path.resolve(process.argv[3] || path.join(dir, 'tokens.css'));
const t = JSON.parse(fs.readFileSync(src, 'utf8'));

const name = (p) => '--' + (p[0] === 'primitive' ? p : p.slice(1)).join('-');
const ref = (v) => /^\{.+\}$/.test(v) ? `var(${name(v.slice(1, -1).split('.'))})` : v;
function walk(o, prefix, res = []) {
  for (const [k, v] of Object.entries(o)) {
    const p = [...prefix, k];
    if (v && typeof v === 'object' && v.$value !== undefined) res.push([name(p), ref(String(v.$value))]);
    else if (v && typeof v === 'object') walk(v, p, res);
  }
  return res;
}
// names are derived from the layer-qualified path; the layer segment is dropped for semantic/component/dark.
const layer = (key, obj, extra) => walk(obj || {}, [key, ...(extra || [])]);
const block = (rows, ind = '  ') => rows.map(([k, v]) => `${ind}${k}: ${v};`).join('\n');

const prim = layer('primitive', t.primitive);
const sem = layer('semantic', t.semantic);
const comp = layer('component', t.component);
const dark = layer('dark', t.dark && t.dark.semantic).map(([k, v]) => [k.replace('--semantic-', '--'), v]);
// walk() drops only the first segment; dark.semantic.* therefore starts with "semantic-": strip it.

const css = `/* Generated from tokens.json by build-css.cjs. Do not edit by hand. */
/* === PRIMITIVES === */
:root {
${block(prim)}
}

/* === SEMANTIC (light) === */
:root {
${block(sem)}
}

/* === COMPONENTS === */
:root {
${block(comp)}
}

/* === DARK: follows the OS unless data-theme="light" is set === */
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) {
${block(dark, '    ')}
  }
}

/* === DARK: manual switch === */
:root[data-theme="dark"], .dark {
${block(dark)}
}
`;
fs.writeFileSync(out, css);
console.log(`wrote ${path.relative(process.cwd(), out)}: primitive ${prim.length}, semantic ${sem.length}, component ${comp.length}, dark ${dark.length}`);
