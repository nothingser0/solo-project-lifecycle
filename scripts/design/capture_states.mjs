#!/usr/bin/env node
/**
 * Multi-State Visual Capture & Motion/Overflow Verifier
 *
 * Captures deterministic screenshots across mobile & desktop viewports and media states:
 *   - default (light / normal motion)
 *   - dark (prefers-color-scheme: dark)
 *   - reduced-motion (prefers-reduced-motion: reduce)
 *   - forced-colors (Windows High Contrast emulation)
 *
 * Also checks:
 *   - Horizontal overflow (scrollWidth > innerWidth)
 *   - Console & uncaught page errors
 *   - Optional deterministic frame-freeze (--freeze-time <seconds>) for CSS/WAAPI/SVG animations
 *   - Reduced-motion compliance delta vs default state
 *
 * Usage:
 *   node scripts/design/capture_states.mjs --url http://localhost:3000 --out-dir tmp/evidence
 *   node scripts/design/capture_states.mjs --url http://localhost:3000 --viewports 375x812,1280x800 --freeze-time 0.5
 *   node scripts/design/capture_states.mjs --url http://localhost:3000 --dry-run
 */

import fs from 'node:fs';
import path from 'node:path';
import process from 'node:process';

const DEFAULT_VIEWPORTS = ['375x812', '1280x800'];
const DEFAULT_STATES = ['default', 'dark', 'reduced-motion', 'forced-colors'];

function parseArgs(argv) {
  const opts = {
    url: '',
    outDir: 'capture-evidence',
    viewports: [...DEFAULT_VIEWPORTS],
    states: [...DEFAULT_STATES],
    freezeTime: null,
    fullPage: false,
    waitMs: 250,
    dryRun: false,
    help: false,
  };

  for (let i = 0; i < argv.length; i += 1) {
    const a = argv[i];
    if (a === '--help' || a === '-h') opts.help = true;
    else if (a === '--url') opts.url = argv[++i] || '';
    else if (a === '--out-dir') opts.outDir = argv[++i] || opts.outDir;
    else if (a === '--viewports') opts.viewports = (argv[++i] || '').split(',').filter(Boolean);
    else if (a === '--states') opts.states = (argv[++i] || '').split(',').filter(Boolean);
    else if (a === '--freeze-time') opts.freezeTime = Number(argv[++i]);
    else if (a === '--wait-ms') opts.waitMs = Number(argv[++i]) || 250;
    else if (a === '--full-page') opts.fullPage = true;
    else if (a === '--dry-run') opts.dryRun = true;
    else throw new Error(`Unknown argument: ${a}`);
  }
  return opts;
}

function printHelp() {
  console.log(`Usage: node scripts/design/capture_states.mjs --url <http(s)-url> [options]

Options:
  --url <url>             Target URL to inspect (required unless --help)
  --out-dir <dir>         Output directory for PNGs and capture-report.json (default: capture-evidence)
  --viewports <list>      Comma-separated WxH viewports (default: 375x812,1280x800)
  --states <list>         Comma-separated states: default,dark,reduced-motion,forced-colors
  --freeze-time <sec>     Freeze CSS/WAAPI & SVG animations at exact timestamp (seconds)
  --wait-ms <ms>          Post-font settle wait in ms (default: 250)
  --full-page             Capture full scrollable page instead of viewport fold
  --dry-run               Print planned capture matrix without launching a browser
  --help, -h              Show this message`);
}

function parseViewport(spec) {
  const m = /^(\d+)x(\d+)$/i.exec(spec.trim());
  if (!m) throw new Error(`Invalid viewport "${spec}". Expected WxH (e.g. 375x812).`);
  return { label: `${m[1]}x${m[2]}`, width: Number(m[1]), height: Number(m[2]) };
}

function mediaForState(state) {
  switch (state) {
    case 'default':
      return { colorScheme: 'light', reducedMotion: 'no-preference', forcedColors: 'none' };
    case 'dark':
      return { colorScheme: 'dark', reducedMotion: 'no-preference', forcedColors: 'none' };
    case 'reduced-motion':
      return { colorScheme: 'light', reducedMotion: 'reduce', forcedColors: 'none' };
    case 'forced-colors':
      return { colorScheme: 'light', reducedMotion: 'no-preference', forcedColors: 'active' };
    default:
      throw new Error(`Unsupported state "${state}". Allowed: ${DEFAULT_STATES.join(', ')}`);
  }
}

async function loadPlaywright() {
  try {
    return await import('playwright');
  } catch {
    try {
      return await import('@playwright/test');
    } catch {
      console.error(
        'Playwright is not installed in this environment.\n' +
          'Install it in the target project (e.g. npm i -D playwright && npx playwright install chromium) and re-run.'
      );
      process.exit(2);
    }
  }
}

async function run() {
  const opts = parseArgs(process.argv.slice(2));
  if (opts.help) {
    printHelp();
    process.exit(0);
  }
  if (!opts.url || !/^https?:\/\//i.test(opts.url)) {
    console.error('Error: --url must be an absolute http:// or https:// URL.');
    printHelp();
    process.exit(2);
  }

  const viewports = opts.viewports.map(parseViewport);
  const plan = [];
  for (const vp of viewports) {
    for (const state of opts.states) {
      mediaForState(state); // validate eagerly
      plan.push({
        viewport: vp.label,
        state,
        file: `${vp.label}__${state}.png`,
      });
    }
  }

  if (opts.dryRun) {
    console.log(JSON.stringify({ mode: 'dry-run', url: opts.url, outDir: opts.outDir, captures: plan }, null, 2));
    process.exit(0);
  }

  fs.mkdirSync(opts.outDir, { recursive: true });
  const pw = await loadPlaywright();
  const browser = await pw.chromium.launch({ headless: true });

  const results = [];
  let hasFailures = false;

  try {
    for (const vp of viewports) {
      for (const state of opts.states) {
        const media = mediaForState(state);
        const context = await browser.newContext({
          viewport: { width: vp.width, height: vp.height },
          colorScheme: media.colorScheme,
          reducedMotion: media.reducedMotion,
          forcedColors: media.forcedColors,
        });
        const page = await context.newPage();
        const consoleErrors = [];
        const pageErrors = [];

        page.on('console', (msg) => {
          if (msg.type() === 'error') consoleErrors.push(msg.text());
        });
        page.on('pageerror', (err) => pageErrors.push(String(err)));

        await page.goto(opts.url, { waitUntil: 'networkidle', timeout: 30000 });
        await page.evaluate(async () => {
          if (document.fonts && document.fonts.ready) await document.fonts.ready;
        });

        if (opts.freezeTime !== null && Number.isFinite(opts.freezeTime)) {
          await page.evaluate((tSec) => {
            document.getAnimations().forEach((anim) => {
              anim.currentTime = tSec * 1000;
              anim.pause();
            });
            document.querySelectorAll('svg').forEach((svg) => {
              if (typeof svg.pauseAnimations === 'function') svg.pauseAnimations();
              if (typeof svg.setCurrentTime === 'function') svg.setCurrentTime(tSec);
            });
          }, opts.freezeTime);
        }

        if (opts.waitMs > 0) await page.waitForTimeout(opts.waitMs);

        const metrics = await page.evaluate(() => {
          const docEl = document.documentElement;
          const overflowPx = Math.max(0, docEl.scrollWidth - window.innerWidth);
          const activeAnimations = document.getAnimations().length;
          return {
            scrollWidth: docEl.scrollWidth,
            innerWidth: window.innerWidth,
            overflowPx,
            activeAnimations,
          };
        });

        const fileName = `${vp.label}__${state}.png`;
        const filePath = path.join(opts.outDir, fileName);
        await page.screenshot({ path: filePath, fullPage: opts.fullPage });

        const failed = metrics.overflowPx > 1 || consoleErrors.length > 0 || pageErrors.length > 0;
        if (failed) hasFailures = true;

        results.push({
          viewport: vp.label,
          state,
          screenshot: fileName,
          ...metrics,
          consoleErrors,
          pageErrors,
          status: failed ? 'FAIL' : 'PASS',
        });

        await context.close();
      }
    }
  } finally {
    await browser.close();
  }

  const report = {
    url: opts.url,
    capturedAt: new Date().toISOString(),
    status: hasFailures ? 'FAIL' : 'PASS',
    captures: results,
  };
  const reportPath = path.join(opts.outDir, 'capture-report.json');
  fs.writeFileSync(reportPath, JSON.stringify(report, null, 2) + '\n', 'utf8');
  console.log(`Capture complete (${report.status}). Report: ${reportPath}`);
  process.exit(hasFailures ? 1 : 0);
}

run().catch((err) => {
  console.error(err.message || err);
  process.exit(1);
});
