#!/usr/bin/env node
/**
 * The two scaffolds (.sh and .ps1) must stage the same artifacts. They drifted once:
 * the shell scaffold copied the nine-file M06 harness and the A02-A04 artifacts while
 * the PowerShell one copied two harness files and no A-series documents, so a Windows
 * user following the same SKILL.md got a project that failed four gates.
 *
 * This compares the set of template filenames each scaffold references. It is a
 * superset check, not an order check: the scaffolds may stage in a different order.
 */
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..');
const FILES = {
  sh: 'scripts/scaffold/init-project.sh',
  ps1: 'scripts/scaffold/init-project.ps1',
};

// Only REAL copies count. Both scaffolds also `echo "  cp <template> <dest>"` as guidance
// for artifacts deferred to a later module; those are instructions to the user, not
// staging, and counting them makes the two files look more alike than they are.
//   sh:  cp "$TEMPLATES/02-design/X.md" "$TARGET_DIR/..."
//   ps1: Copy-Item (Join-Path $templates "02-design/X.md") (Join-Path ...) -Force
const REF = /^\s*(?:cp\s+"\$TEMPLATES\/|Copy-Item\s+\(Join-Path\s+\$templates\s+")([0-9A-Za-z_-]+\/[A-Za-z0-9_.-]+\.(?:md|yml|json))/gm;

function collect(rel) {
  const text = fs.readFileSync(path.join(ROOT, rel), 'utf8');
  const found = new Set();
  let m;
  while ((m = REF.exec(text)) !== null) found.add(m[1]);
  return found;
}

const sh = collect(FILES.sh);
const ps1 = collect(FILES.ps1);

const onlySh = [...sh].filter((f) => !ps1.has(f)).sort();
const onlyPs1 = [...ps1].filter((f) => !sh.has(f)).sort();

console.log('Scaffold parity check');
console.log(`  ${FILES.sh}:  ${sh.size} template references`);
console.log(`  ${FILES.ps1}: ${ps1.size} template references`);

// Files intentionally staged by one scaffold only. Keep this list empty unless the
// difference is a documented platform constraint; every entry needs a reason.
const ALLOWED = new Set([]);

const badSh = onlySh.filter((f) => !ALLOWED.has(f));
const badPs1 = onlyPs1.filter((f) => !ALLOWED.has(f));

if (badSh.length) {
  console.error(`\n❌ Staged by ${FILES.sh} only:`);
  badSh.forEach((f) => console.error(`     ${f}`));
}
if (badPs1.length) {
  console.error(`\n❌ Staged by ${FILES.ps1} only:`);
  badPs1.forEach((f) => console.error(`     ${f}`));
}
if (badSh.length || badPs1.length) {
  console.error('\nA Windows user and a Unix user would get different projects. Mirror the branch.');
  process.exit(1);
}
console.log('✅ Both scaffolds stage the same template set.');

// --- Extended .sh vs .ps1 parity checks ---
function compareSets(label, shSet, ps1Set) {
  const onlyA = [...shSet].filter((x) => !ps1Set.has(x)).sort();
  const onlyB = [...ps1Set].filter((x) => !shSet.has(x)).sort();
  if (onlyA.length === 0 && onlyB.length === 0) {
    console.log(`✅ ${label}: ${shSet.size} items in parity.`);
    return true;
  }
  console.error(`\n❌ ${label} parity mismatch:`);
  if (onlyA.length) console.error(`   .sh only : ${onlyA.join(', ')}`);
  if (onlyB.length) console.error(`   .ps1 only: ${onlyB.join(', ')}`);
  return false;
}

let allOk = true;

// 2. check-package-versions (.sh vs .ps1) — 16 supported frameworks
const cpvSh = fs.readFileSync(path.join(ROOT, 'scripts/verify/check-package-versions.sh'), 'utf8');
const cpvPs = fs.readFileSync(path.join(ROOT, 'scripts/verify/check-package-versions.ps1'), 'utf8');
const cpvShSet = new Set([...cpvSh.matchAll(/^\s{4}([a-z0-9-]+)(?:\|[a-z0-9|-]+)?\)/gm)].map((m) => m[1]));
const cpvPsSet = new Set([...cpvPs.matchAll(/^\s{4}"([a-z0-9-]+)"\s*\{/gm)].map((m) => m[1]));
if (!compareSets('check-package-versions frameworks', cpvShSet, cpvPsSet)) allOk = false;
const cpvPsMapTargets = new Set([...cpvPs.matchAll(/^\s{4}"[a-z0-9-]+"\s*=\s*"([a-z0-9-]+)"/gm)].map((m) => m[1]));
if (!compareSets('check-package-versions.ps1 frameworkMap targets', cpvPsSet, cpvPsMapTargets)) allOk = false;

// 3. verify-framework-version (.sh vs .ps1) — 9 lockfile comparators
const vfvSh = fs.readFileSync(path.join(ROOT, 'scripts/verify/verify-framework-version.sh'), 'utf8');
const vfvPs = fs.readFileSync(path.join(ROOT, 'scripts/verify/verify-framework-version.ps1'), 'utf8');
const vfvShSet = new Set(
  [...vfvSh.matchAll(/^\s{4}([A-Za-z0-9.]+)(?:\|[^\n)]*)?\)/gm)]
    .map((m) => m[1].toLowerCase())
    .filter((k) => k !== '*')
);
const vfvPsSet = new Set(
  [...vfvPs.matchAll(/^\s{4}(?:\{\s*\$_ -in\s*"([^"]+)"|"([^"]+)")/gm)]
    .map((m) => (m[1] || m[2]).toLowerCase())
);
if (!compareSets('verify-framework-version comparators', vfvShSet, vfvPsSet)) allOk = false;

// 4. template-picker (.sh vs .ps1) source templates
const tpSh = fs.readFileSync(path.join(ROOT, 'scripts/scaffold/template-picker.sh'), 'utf8');
const tpPs = fs.readFileSync(path.join(ROOT, 'scripts/scaffold/template-picker.ps1'), 'utf8');
const tpRe = /\$TEMPLATES_?DIR\/(\d{2}-[a-z-]+\/[A-Za-z0-9_.-]+\.(?:md|yml))/gi;
const tpShSet = new Set([...tpSh.matchAll(tpRe)].map((m) => m[1]));
const tpPsSet = new Set([...tpPs.matchAll(tpRe)].map((m) => m[1]));
if (!compareSets('template-picker templates', tpShSet, tpPsSet)) allOk = false;

// 4b. generate-todo (.sh vs .ps1) stack command maps
const gtSh = fs.readFileSync(path.join(ROOT, 'scripts/scaffold/generate-todo.sh'), 'utf8');
const gtPs = fs.readFileSync(path.join(ROOT, 'scripts/scaffold/generate-todo.ps1'), 'utf8');
const gtShSet = new Set(
  [...gtSh.matchAll(/^\s{4}([a-z0-9]+)\)/gm)].map((m) => m[1]).filter((k) => k !== '*')
);
const gtPsSet = new Set(
  [...gtPs.matchAll(/^\s{4}"([a-z0-9]+)"\s*\{/gm)].map((m) => m[1])
);
if (!compareSets('generate-todo stacks', gtShSet, gtPsSet)) allOk = false;

// 5. Required paired scripts exist in both Bash and PowerShell
for (const base of [
  'scripts/scaffold/generate-fsd',
  'scripts/scaffold/generate-todo',
  'scripts/scaffold/template-picker',
  'scripts/gates/validate-gate',
  'scripts/gates/classify-scale',
]) {
  for (const ext of ['.sh', '.ps1']) {
    if (!fs.existsSync(path.join(ROOT, `${base}${ext}`))) {
      console.error(`❌ Missing paired script: ${base}${ext}`);
      allOk = false;
    }
  }
}

process.exit(allOk ? 0 : 1);
