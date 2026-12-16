#!/usr/bin/env node
/**
 * init-wizard.js - Interactive Intake Gate & Project Onboarding Wizard
 *
 * Guides a solo developer or founder through the 9 mandatory Intake Gate
 * questions (templates/essentials/INTAKE_GATE.md), computes the High-Water-Mark
 * scale, writes a compliant docs/pm/PROJECT_STATE.md, and scaffolds the project
 * via init-project.sh (when bash is available).
 *
 * Usage:
 *   node scripts/scaffold/init-wizard.js <target-dir>
 *   node scripts/scaffold/init-wizard.js <target-dir> --answers intake.json
 *   node scripts/scaffold/init-wizard.js --help
 */

const fs = require("node:fs");
const path = require("node:path");
const readline = require("node:readline");
const { spawnSync } = require("node:child_process");

const ROOT = path.resolve(__dirname, "..", "..");

function classifyScale(ans) {
  let tier = 1;
  let reason = "1-5 P0 features, isolated DB, best-effort SLA";
  const p0 = Number(ans.p0Count) || 0;
  const integrations = (ans.integrations || "none").trim();
  const intCount =
    !integrations || /^(none|no|tidak ada|-)$/i.test(integrations)
      ? 0
      : integrations.split(",").map((s) => s.trim()).filter(Boolean).length;

  if (p0 > 25) {
    tier = 4;
    reason = ">25 P0 features (Enterprise scope)";
  } else if (p0 >= 16) {
    tier = 3;
    reason = "16-25 P0 features (Large Scale platform)";
  } else if (p0 >= 6) {
    tier = 2;
    reason = "6-15 P0 features (Medium Scale)";
  }

  if (/^(yes|ya|true)/i.test(ans.sensitiveData || "") && tier < 2) {
    tier = 2;
    reason = "High-Water Mark: Personal/sensitive data requires privacy and security safeguards";
  }
  if (intCount >= 1 && tier < 2) {
    tier = 2;
    reason = "High-Water Mark: External integration/webhook elevates tier to Medium";
  }
  if (intCount >= 6 && tier < 3) {
    tier = 3;
    reason = "High-Water Mark: 6+ distinct integrations (heavy multi-vendor orchestration) elevate tier to Large";
  }
  if (/^(yes|ya|true|multi)/i.test(ans.branchHierarchy || "") && tier < 3) {
    tier = 3;
    reason = "High-Water Mark: Multi-branch/multi-tenant hierarchy elevates tier to Large";
  }
  if (/^(yes|ya|true)/i.test(ans.legacyCore || "")) {
    tier = 4;
    reason = "High-Water Mark: Legacy core replacement is non-delegable and elevates tier to Enterprise";
  }
  if (/formal assurance:\s*(required|yes|mandatory)/i.test(ans.compliance || "")) {
    tier = 4;
    reason = "High-Water Mark: Explicit formal assurance obligation elevates tier to Enterprise";
  }

  const map = { 1: "small", 2: "medium", 3: "large", 4: "enterprise" };
  return { scale: map[tier], tier, reason };
}

function buildProjectState(ans, classified) {
  const today = new Date().toISOString().slice(0, 10);
  const scaleTitle = classified.scale.charAt(0).toUpperCase() + classified.scale.slice(1);
  return `# PROJECT_STATE

- **Project**: ${ans.projectName || "Untitled Project"}
- **Scale**: ${scaleTitle}
- **Delivery**: ${ans.delivery || "solo"}
- **Current Phase**: M00 · Product Research & Discovery (Intake)
- **Updated**: ${today}

## Intake Gate (9 Mandatory Fields)

- **Intake-Success-Metric**: ${ans.successMetric}
- **Intake-P0-Features**: ${ans.p0Count} (${ans.p0Summary})
- **Intake-Non-Features**: ${ans.nonFeatures}
- **Intake-Time-Capacity**: ${ans.timeCapacity}
- **Intake-Sensitive-Data**: ${ans.sensitiveData}
- **Intake-Legacy-Core**: ${ans.legacyCore}
- **Intake-Integrations**: ${ans.integrations}
- **Intake-Branch-Hierarchy**: ${ans.branchHierarchy}
- **Intake-Compliance**: ${ans.compliance}
- **Intake-Status**: ANSWERED

## Next Action

Run \`./scripts/gates/classify-scale.sh docs/pm/PROJECT_STATE.md\` and proceed with the ${scaleTitle} path (${classified.reason}).
`;
}

async function askQuestions(targetDir) {
  const rl = readline.createInterface({ input: process.stdin, output: process.stdout });
  const ask = (q, defVal) =>
    new Promise((resolve) => {
      const suffix = defVal !== undefined ? ` [${defVal}]` : "";
      rl.question(`${q}${suffix}: `, (ans) => resolve(ans.trim() || (defVal !== undefined ? String(defVal) : "")));
    });

  console.log("=== Solo Project Lifecycle — Onboarding Wizard ===");
  console.log(`Target directory: ${targetDir}\n`);

  const ans = {};
  ans.projectName = await ask("Project name", path.basename(path.resolve(targetDir)));
  ans.delivery = await ask("1. Project Type (solo | portfolio | client | internal)", "solo");
  ans.successMetric = await ask("2. Success Metric (measurable outcome)", "10 active users complete core workflow");
  ans.p0Count = await ask("3a. Number of P0 Must-Have features", "3");
  ans.p0Summary = await ask("3b. Brief list of P0 features", "auth, core CRUD, dashboard");
  ans.nonFeatures = await ask("3c. Explicit Non-Features (at least 1)", "mobile app, multi-currency");
  ans.timeCapacity = await ask("4. Time Capacity (hrs/week x weeks)", "20 hrs/week x 3 weeks = 60 hrs");
  ans.sensitiveData = await ask("5. Login or Sensitive Data (no | auth-only | yes)", "auth-only");
  ans.legacyCore = await ask("6. Legacy Core Replacement (no | yes)", "no");
  ans.integrations = await ask("7. External Integrations (none, or comma-separated)", "none");
  ans.branchHierarchy = await ask("8. Branch / Tenant Hierarchy (no | yes)", "no");
  ans.compliance = await ask("9. Privacy & Formal Assurance (none | baseline privacy (UU PDP); formal assurance: none | ...)", "none");

  rl.close();
  return ans;
}

async function main() {
  const argv = process.argv.slice(2);
  if (argv.length === 0 || argv.includes("--help") || argv.includes("-h")) {
    console.log("Usage: node scripts/scaffold/init-wizard.js <target-dir> [--answers <file.json>] [--dry-run]");
    process.exit(0);
  }

  let targetDir = null;
  let answersFile = null;
  let dryRun = false;

  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === "--answers") {
      answersFile = argv[++i];
    } else if (argv[i] === "--dry-run") {
      dryRun = true;
    } else if (!targetDir) {
      targetDir = argv[i];
    }
  }

  if (!targetDir) {
    console.error("Error: <target-dir> is required.");
    process.exit(1);
  }

  const ans = answersFile
    ? JSON.parse(fs.readFileSync(answersFile, "utf8").replace(/^\uFEFF/, ""))
    : await askQuestions(targetDir);
  const classified = classifyScale(ans);
  const content = buildProjectState(ans, classified);

  console.log(`\nEvaluated Scale: ${classified.scale.toUpperCase()} (${classified.reason})`);

  if (dryRun) {
    console.log("\n--- DRY RUN: docs/pm/PROJECT_STATE.md ---");
    console.log(content);
    process.exit(0);
  }

  const absTarget = path.resolve(targetDir);
  const initSh = path.join(ROOT, "scripts", "scaffold", "init-project.sh");
  const initPs1 = path.join(ROOT, "scripts", "scaffold", "init-project.ps1");
  let scaffoldRan = false;
  if (process.platform === "win32" && fs.existsSync(initPs1)) {
    const res = spawnSync(
      "powershell.exe",
      ["-ExecutionPolicy", "Bypass", "-File", initPs1, absTarget, classified.scale],
      { stdio: "inherit" }
    );
    scaffoldRan = !res.error && res.status === 0;
  } else if (fs.existsSync(initSh)) {
    const res = spawnSync("bash", [initSh, absTarget, classified.scale], { stdio: "inherit" });
    scaffoldRan = !res.error && res.status === 0;
  }
  if (!scaffoldRan) {
    fs.mkdirSync(path.join(absTarget, "docs", "pm"), { recursive: true });
  }

  const statePath = path.join(absTarget, "docs", "pm", "PROJECT_STATE.md");
  fs.mkdirSync(path.dirname(statePath), { recursive: true });
  fs.writeFileSync(statePath, content, "utf8");
  console.log(`\nWrote ${statePath}`);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
