#!/usr/bin/env node
/**
 * design-picker.js - Search & Export CLI for the 300-item Design Catalog
 *
 * Queries references/design/catalog/{palettes,fonts,websites}.json without
 * loading the entire catalog into an AI agent's context window.
 *
 * Usage:
 *   node scripts/design/design-picker.js --stats
 *   node scripts/design/design-picker.js --domain fintech --mode dark
 *   node scripts/design/design-picker.js --style editorial
 *   node scripts/design/design-picker.js --export-css PAL-001 FNT-036
 *   node scripts/design/design-picker.js --export-design-md PAL-001 FNT-036
 */

const fs = require("node:fs");
const path = require("node:path");

const ROOT = path.resolve(__dirname, "..", "..");
const CATALOG_DIR = path.join(ROOT, "references", "design", "catalog");

function loadJson(name) {
  return JSON.parse(fs.readFileSync(path.join(CATALOG_DIR, name), "utf8"));
}

function parseArgs(argv) {
  const out = {};
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === "--stats") out.stats = true;
    else if (a === "--help" || a === "-h") out.help = true;
    else if (a === "--domain") out.domain = argv[++i];
    else if (a === "--mode") out.mode = argv[++i];
    else if (a === "--style") out.style = argv[++i];
    else if (a === "--limit") out.limit = Number(argv[++i]) || 5;
    else if (a === "--export-css") {
      out.exportPalette = argv[++i];
      out.exportFont = argv[++i];
    } else if (a === "--export-design-md") {
      out.exportDesignPalette = argv[++i];
      out.exportDesignFont = argv[++i];
    }
  }
  return out;
}

function main() {
  const args = parseArgs(process.argv.slice(2));
  if (args.help || Object.keys(args).length === 0) {
    console.log("Usage:");
    console.log("  node scripts/design/design-picker.js --stats");
    console.log("  node scripts/design/design-picker.js --domain <domain> [--mode light|dark] [--limit N]");
    console.log("  node scripts/design/design-picker.js --style <style> [--limit N]");
    console.log("  node scripts/design/design-picker.js --export-css <PAL-xxx> <FNT-xxx>");
    console.log("  node scripts/design/design-picker.js --export-design-md <PAL-xxx> <FNT-xxx>");
    process.exit(0);
  }

  const palData = loadJson("palettes.json");
  const fntData = loadJson("fonts.json");
  const webData = loadJson("websites.json");

  if (args.stats) {
    console.log(`Palettes : ${palData.count}`);
    console.log(`Fonts    : ${fntData.count}`);
    console.log(`Websites : ${webData.count}`);
    console.log(`Total    : ${palData.count + fntData.count + webData.count}`);
    process.exit(0);
  }

  if (args.exportPalette && args.exportFont) {
    const p = palData.palettes.find((x) => x.id === args.exportPalette.toUpperCase());
    const f = fntData.fonts.find((x) => x.id === args.exportFont.toUpperCase());
    if (!p || !f) {
      console.error("Palette or Font ID not found.");
      process.exit(1);
    }
    console.log(`/* ${p.id} (${p.name}) + ${f.id} (${f.name}) */`);
    console.log(`/* Google Fonts: ${f.googleFontsUrl} */`);
    console.log(`:root {`);
    console.log(`  --bg: ${p.bg};`);
    console.log(`  --surface: ${p.surface};`);
    console.log(`  --border: ${p.border};`);
    console.log(`  --text: ${p.text};`);
    console.log(`  --text-muted: ${p.textMuted};`);
    console.log(`  --accent: ${p.accent};`);
    console.log(`  --accent-fg: ${p.accentFg};`);
    console.log(`  --font-display: "${f.display}", sans-serif;`);
    console.log(`  --font-body: "${f.body}", sans-serif;`);
    console.log(`  --font-mono: "${f.mono}", monospace;`);
    console.log(`}`);
    process.exit(0);
  }

  if (args.exportDesignPalette && args.exportDesignFont) {
    const p = palData.palettes.find((x) => x.id === args.exportDesignPalette.toUpperCase());
    const f = fntData.fonts.find((x) => x.id === args.exportDesignFont.toUpperCase());
    if (!p || !f) {
      console.error("Palette or Font ID not found.");
      process.exit(1);
    }
    const variance = p.domain === "editorial" || p.domain === "creative" ? "high" : p.domain === "pos-logistics" ? "low" : "medium";
    const density = p.domain === "pos-logistics" || p.domain === "devtools" ? "compact" : p.domain === "editorial" ? "airy" : "comfortable";
    console.log(`## Design Tokens & Taste Dials (${p.id} + ${f.id})`);
    console.log("");
    console.log(`- **Palette**: \`${p.id}\` (${p.name}, ${p.mode}, text contrast ${p.textContrast}:1)`);
    console.log(`- **Typography**: \`${f.id}\` (${f.name}, mono: \`${f.mono}\`, scaleRatio: ${f.scaleRatio})`);
    console.log(`- **Google Fonts**: ${f.googleFontsUrl}`);
    console.log(`- **DESIGN_VARIANCE**: \`${variance}\` · **VISUAL_DENSITY**: \`${density}\` · **MOTION_INTENSITY**: \`tactile\``);
    console.log("");
    console.log("```css");
    console.log(`:root { --bg: ${p.bg}; --surface: ${p.surface}; --border: ${p.border}; --text: ${p.text}; --text-muted: ${p.textMuted}; --accent: ${p.accent}; --accent-fg: ${p.accentFg}; }`);
    console.log("```");
    process.exit(0);
  }

  const limit = args.limit || 5;
  if (args.domain) {
    const pals = palData.palettes
      .filter((p) => p.domain === args.domain && (!args.mode || p.mode === args.mode))
      .slice(0, limit);
    const webs = webData.websites.filter((w) => w.domain === args.domain).slice(0, limit);
    console.log(`=== Palettes (${args.domain}) ===`);
    for (const p of pals) console.log(`  ${p.id}  ${p.name}  bg=${p.bg} accent=${p.accent} (${p.textContrast}:1)`);
    console.log(`=== Website Benchmarks (${args.domain}) ===`);
    for (const w of webs) console.log(`  ${w.id}  ${w.archetype} [${w.recommendedStyle}]`);
  }

  if (args.style) {
    const fnts = fntData.fonts.filter((f) => f.style === args.style).slice(0, limit);
    const webs = webData.websites.filter((w) => w.recommendedStyle === args.style).slice(0, limit);
    console.log(`=== Font Pairings (${args.style}) ===`);
    for (const f of fnts) console.log(`  ${f.id}  ${f.name} (mono: ${f.mono})`);
    console.log(`=== Website Benchmarks (${args.style}) ===`);
    for (const w of webs) console.log(`  ${w.id}  ${w.archetype} (${w.domain})`);
  }
}

main();
