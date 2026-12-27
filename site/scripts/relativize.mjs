// Rewrites root-relative links in a built static site (dist/) into relative links, so the same files
// work when served from a sub-path (for example as a multi-file artifact). Usage:
//   node scripts/relativize.mjs <dist-dir> <out-dir>
import { cpSync, readdirSync, readFileSync, statSync, writeFileSync, mkdirSync } from 'node:fs';
import { join, relative, dirname } from 'node:path';

const [src, out] = process.argv.slice(2);
if (!src || !out) {
  console.error('usage: node scripts/relativize.mjs <dist-dir> <out-dir>');
  process.exit(1);
}
cpSync(src, out, { recursive: true });

function walk(dir) {
  for (const name of readdirSync(dir)) {
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p);
    else if (name.endsWith('.html')) rewrite(p);
  }
}

function rewrite(file) {
  const depth = relative(out, dirname(file)).split(/[\\/]/).filter(Boolean).length;
  const prefix = depth === 0 ? '' : '../'.repeat(depth);
  const html = readFileSync(file, 'utf8').replace(/(href|src)="\/(?!\/)([^"]*)"/g, (_, attr, rest) => {
    const target = rest === '' ? (prefix || './') : prefix + rest;
    return `${attr}="${target}"`;
  });
  writeFileSync(file, html);
}

walk(out);
console.log('relativized', out);
