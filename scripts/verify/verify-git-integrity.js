#!/usr/bin/env node
/**
 * verify-git-integrity.js - Detects silent on-disk file corruption (e.g. TDEF
 * encryption headers, NUL bytes, or invalid UTF-8) across all tracked text files
 * that git status might miss when file length/mtime match the index cache.
 *
 * Usage: node scripts/verify/verify-git-integrity.js
 * Exit codes: 0 = clean, 1 = corrupted file(s) found
 */

const fs = require("node:fs");
const path = require("node:path");
const { execSync } = require("node:child_process");

const ROOT = path.resolve(__dirname, "..", "..");
const TEXT_EXT = /\.(md|sh|ps1|js|mjs|ts|tsx|py|json|yml|yaml|html|css|txt)$/i;
const decoder = new TextDecoder("utf-8", { fatal: true });

function main() {
  const tracked = execSync("git ls-files", { cwd: ROOT, encoding: "utf8" })
    .trim()
    .split(/\r?\n/)
    .filter(Boolean);

  const bad = [];
  let checked = 0;

  for (const rel of tracked) {
    if (!TEXT_EXT.test(rel)) continue;
    const abs = path.join(ROOT, rel);
    if (!fs.existsSync(abs)) {
      bad.push({ rel, reason: "missing on disk" });
      continue;
    }
    checked++;
    const buf = fs.readFileSync(abs);
    if (buf.length >= 4 && buf[0] === 0x54 && buf[1] === 0x44 && buf[2] === 0x45 && buf[3] === 0x46) {
      bad.push({ rel, reason: "TDEF header detected (encrypted/corrupted)" });
      continue;
    }
    if (buf.includes(0x00)) {
      bad.push({ rel, reason: "NUL byte detected in text file" });
      continue;
    }
    try {
      decoder.decode(buf);
    } catch {
      bad.push({ rel, reason: "invalid UTF-8 byte sequence" });
    }
  }

  console.log("=== Tracked Text File Integrity Check ===");
  console.log(`Checked: ${checked} tracked text files`);

  if (bad.length > 0) {
    console.error(`\n❌ ${bad.length} corrupted file(s) detected:`);
    for (const item of bad) {
      console.error(`  - ${item.rel}: ${item.reason}`);
    }
    console.error("\nRestore clean copies with: rm <file> && git checkout HEAD -- <file>");
    process.exit(1);
  }

  console.log("✅ All tracked text files are valid UTF-8 with zero corruption.");
  process.exit(0);
}

main();
