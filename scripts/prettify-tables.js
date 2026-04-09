#!/usr/bin/env node
/**
 * Runs markdown-table-prettify over all tracked markdown files in scope.
 * Uses the Node.js API directly — never spawns a subprocess.
 *
 * Usage:
 *   node scripts/prettify-tables.js           # format in-place
 *   node scripts/prettify-tables.js --check   # exit 1 if any file would change
 */

const { execSync } = require('child_process');
const fs = require('fs');
const { CliPrettify } = require('markdown-table-prettify');

const checkMode = process.argv.includes('--check');

// All tracked markdown files, excluding node_modules
const tracked = execSync('git ls-files "*.md"', { encoding: 'utf8' })
  .split('\n')
  .map((f) => f.trim())
  .filter((f) => f && !f.includes('node_modules'));

let dirty = [];

for (const file of tracked) {
  if (!fs.existsSync(file)) continue;

  const original = fs.readFileSync(file, 'utf8');
  const prettified = CliPrettify.prettify(original);

  // Safety guard: never write an empty result
  if (!prettified || prettified.trim().length === 0) {
    console.error(`ERROR: prettifier returned empty output for ${file} — skipping`);
    continue;
  }

  if (prettified !== original) {
    if (checkMode) {
      console.log(`needs formatting: ${file}`);
      dirty.push(file);
    } else {
      fs.writeFileSync(file, prettified, 'utf8');
      console.log(`formatted: ${file}`);
    }
  }
}

if (checkMode && dirty.length > 0) {
  console.error(`\n${dirty.length} file(s) need table formatting. Run: npm run prettify:tables`);
  process.exit(1);
}

if (!checkMode) {
  console.log('\nDone.');
}
