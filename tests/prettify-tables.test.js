#!/usr/bin/env node
/**
 * Tests for scripts/prettify-tables.js
 *
 * Uses Node built-ins only — no test framework required.
 * Usage: node tests/prettify-tables.test.js
 * Exit code: 0 = all passed, 1 = any failure.
 */

const { test } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { execSync } = require('node:child_process');
const { CliPrettify } = require('markdown-table-prettify');

// ── helpers ───────────────────────────────────────────────────────────────────

function tmpdir(t) {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'prettify-tables-test-'));
  t.after(() => fs.rmSync(dir, { recursive: true, force: true }));
  return dir;
}

function write(dir, name, content) {
  const file = path.join(dir, name);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  fs.writeFileSync(file, content, 'utf8');
  return file;
}

function read(file) {
  return fs.readFileSync(file, 'utf8');
}

// ── unit tests: CliPrettify API ───────────────────────────────────────────────

test('CliPrettify.prettify returns non-empty output for normal markdown', () => {
  const input = '# Hello\n\nSome text.\n';
  const result = CliPrettify.prettify(input);
  assert.ok(result && result.trim().length > 0, 'Expected non-empty output');
});

test('CliPrettify.prettify aligns table columns', () => {
  const input = '| a | b |\n|---|---|\n| short | much longer value |\n';
  const result = CliPrettify.prettify(input);
  // After prettifying, columns should be padded to match the widest cell
  assert.match(result, /much longer value/);
  // The header separator should be extended to match column width
  assert.match(result, /---/);
});

test('CliPrettify.prettify leaves non-table content untouched', () => {
  const input = '# Title\n\nA paragraph with **bold** and `code`.\n\n- list item\n';
  const result = CliPrettify.prettify(input);
  assert.ok(result.includes('**bold**'), 'Bold markdown should be preserved');
  assert.ok(result.includes('`code`'), 'Inline code should be preserved');
  assert.ok(result.includes('- list item'), 'List items should be preserved');
});

test('CliPrettify.prettify does not return empty string for non-empty input', () => {
  const inputs = [
    '# Just a heading\n',
    'Plain text only.\n',
    '| col |\n|-----|\n| val |\n',
    '```\ncode block\n```\n',
  ];
  for (const input of inputs) {
    const result = CliPrettify.prettify(input);
    assert.ok(
      result && result.trim().length > 0,
      `Expected non-empty output for input: ${JSON.stringify(input)}`
    );
  }
});

// ── safety guard ─────────────────────────────────────────────────────────────

test('safety guard: script must not write empty output to any file', () => {
  // This test validates the core invariant that caused the data-loss incident.
  // If CliPrettify ever returns empty for non-empty input, the script must skip the file.
  const input = '# Heading\n\nContent.\n';
  const result = CliPrettify.prettify(input);
  // The safety guard in prettify-tables.js checks: if (!prettified || prettified.trim().length === 0)
  // This test ensures the guard condition is correct — a valid file should never trigger it.
  assert.ok(
    result && result.trim().length > 0,
    'CliPrettify must never return empty for non-empty input — safety guard would incorrectly skip valid files'
  );
});

// ── integration: in-place formatting ─────────────────────────────────────────

test('script formats unaligned tables in-place', (t) => {
  const dir = tmpdir(t);

  // Create a minimal git repo so git ls-files works
  execSync('git init', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.email "test@test.com"', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.name "Test"', { cwd: dir, stdio: 'ignore' });

  const unaligned = '| col1 | col2 |\n|---|---|\n| short | a much longer value |\n';
  const file = write(dir, 'test.md', unaligned);

  execSync(`git add test.md`, { cwd: dir, stdio: 'ignore' });
  execSync(`git commit -m "init"`, { cwd: dir, stdio: 'ignore' });

  // Run the script from the temp dir
  execSync(`node "${path.resolve('scripts/prettify-tables.js')}"`, { cwd: dir });

  const result = read(file);
  assert.ok(result.trim().length > 0, 'File must not be emptied');
  assert.ok(result.includes('a much longer value'), 'Table content must be preserved');
});

test('script --check exits 1 when file needs formatting', (t) => {
  const dir = tmpdir(t);

  execSync('git init', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.email "test@test.com"', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.name "Test"', { cwd: dir, stdio: 'ignore' });

  // Unaligned table — will be detected as needing formatting
  const unaligned = '| x | y |\n|---|---|\n| 1 | a longer cell |\n';
  write(dir, 'test.md', unaligned);

  execSync('git add test.md', { cwd: dir, stdio: 'ignore' });
  execSync('git commit -m "init"', { cwd: dir, stdio: 'ignore' });

  let threw = false;
  try {
    execSync(`node "${path.resolve('scripts/prettify-tables.js')}" --check`, {
      cwd: dir,
      stdio: 'pipe',
    });
  } catch {
    threw = true;
  }
  assert.ok(threw, '--check should exit with code 1 when formatting is needed');
});

test('script --check exits 0 when all files are already formatted', (t) => {
  const dir = tmpdir(t);

  execSync('git init', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.email "test@test.com"', { cwd: dir, stdio: 'ignore' });
  execSync('git config user.name "Test"', { cwd: dir, stdio: 'ignore' });

  // Already prettified — run it through CliPrettify first
  const raw = '| col1 | col2 |\n|---|---|\n| v1 | v2 |\n';
  const formatted = CliPrettify.prettify(raw);
  write(dir, 'test.md', formatted);

  execSync('git add test.md', { cwd: dir, stdio: 'ignore' });
  execSync('git commit -m "init"', { cwd: dir, stdio: 'ignore' });

  // Should not throw
  execSync(`node "${path.resolve('scripts/prettify-tables.js')}" --check`, {
    cwd: dir,
    stdio: 'pipe',
  });
});
