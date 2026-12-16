#!/usr/bin/env node
/**
 * Production ETL Data Importer
 * Usage:
 *   DATABASE_URL="postgresql://..." node scripts/runtime/etl-import.js --source data/source.csv [--table documents] [--batch 1000] [--dry-run]
 */

const fs = require('fs');
const readline = require('readline');
const { Readable } = require('stream');

const args = process.argv.slice(2);
const sourceIdx = args.indexOf('--source');
const sourceFile = sourceIdx !== -1 && args[sourceIdx + 1] ? args[sourceIdx + 1] : 'data/import.csv';

const tableIdx = args.indexOf('--table');
const targetTable = tableIdx !== -1 && args[tableIdx + 1] ? args[tableIdx + 1] : 'documents';

const batchIdx = args.indexOf('--batch');
const batchSize = batchIdx !== -1 && args[batchIdx + 1] ? parseInt(args[batchIdx + 1], 10) : 1000;
const isDryRun = args.includes('--dry-run');

const databaseUrl = process.env.DATABASE_URL || '';

function parseCsvLine(line) {
  const cols = [];
  let cur = '';
  let inQuotes = false;
  for (let i = 0; i < line.length; i++) {
    const ch = line[i];
    if (ch === '"') {
      if (inQuotes && line[i + 1] === '"') {
        cur += '"';
        i++;
      } else {
        inQuotes = !inQuotes;
      }
    } else if (ch === ',' && !inQuotes) {
      cols.push(cur.trim());
      cur = '';
    } else {
      cur += ch;
    }
  }
  cols.push(cur.trim());
  return cols;
}

function maskDatabaseUrl(rawUrl) {
  if (!rawUrl) return '[Local Mock Mode]';
  try {
    const parsed = new URL(rawUrl);
    if (parsed.password) {
      parsed.password = '***';
    }
    return parsed.toString();
  } catch {
    return rawUrl.replace(/:[^:@]+@/, ':***@');
  }
}

console.log('=== Production ETL Importer ===');
console.log(`Source File : ${sourceFile}`);
console.log(`Target Table: ${targetTable}`);
console.log(`Batch Size  : ${batchSize}`);
console.log(`Dry Run Mode: ${isDryRun ? 'ENABLED' : 'DISABLED'}`);
console.log(`Database URL: ${maskDatabaseUrl(databaseUrl)}`);
console.log('-------------------------------');

async function executeImport() {
  let inputStream;
  if (!fs.existsSync(sourceFile)) {
    if (!isDryRun) {
      console.error(`[ERROR] Source file "${sourceFile}" does not exist. Provide a real export CSV or pass --dry-run.`);
      process.exit(1);
    }
    console.log(`[DRY-RUN] Source file "${sourceFile}" not found; validating in-memory sample CSV (no disk/DB writes).`);
    inputStream = Readable.from([
      'id,title,amount,created_at\n',
      '1,"Invoice #001, Initial",150000,2026-01-01\n',
      '2,"Invoice #002, Final",250000,2026-01-02\n',
    ]);
  } else {
    inputStream = fs.createReadStream(sourceFile);
  }

  const rl = readline.createInterface({
    input: inputStream,
    crlfDelay: Infinity,
  });

  let isHeader = true;
  let headers = [];
  let buffer = [];
  let rowCount = 0;
  let batchCount = 0;

  for await (const line of rl) {
    const trimmed = line.trim();
    if (!trimmed) continue;

    if (isHeader) {
      headers = parseCsvLine(trimmed);
      isHeader = false;
      continue;
    }

    const cols = parseCsvLine(trimmed);
    if (cols.length === headers.length) {
      const record = {};
      for (let i = 0; i < headers.length; i++) {
        record[headers[i]] = cols[i];
      }
      buffer.push(record);
      rowCount++;
    }

    if (buffer.length >= batchSize) {
      batchCount++;
      if (!isDryRun) {
        // Execute database batch write (e.g., pg / knex / prisma)
      }
      buffer = [];
    }
  }

  if (buffer.length > 0) {
    batchCount++;
  }

  if (isDryRun) {
    console.log(`[DRY-RUN] Validated ${rowCount} records for table "${targetTable}" across ${batchCount} batches (zero writes).`);
    return;
  }

  // No database driver is wired into this starter script: rows are parsed and batched
  // but NOT persisted. Wire your DB client (pg / knex / prisma) into the batch-write block above.
  console.log(`[PARSED] ${rowCount} records for table "${targetTable}" across ${batchCount} batches — NOT persisted (starter stub).`);
  console.log('[ACTION REQUIRED] Implement the batch write with your DB driver before production use.');
}

executeImport().catch((err) => {
  console.error('[FATAL] Import failed:', err.message);
  process.exit(1);
});
