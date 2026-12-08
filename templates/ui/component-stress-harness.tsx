'use client';

/**
 * Isolated UI Component Stress-Test & Variant Comparison Harness
 *
 * Mount on a temporary local scratch route (e.g. app/_dev/stress/page.tsx).
 * Rules:
 *   - Import ONE untouched production component; never modify component source for the harness.
 *   - Inherits the app's real global CSS, fonts, and providers (never simulate themes with fake classes).
 *   - Feed mock/fixture props only — never wire to live APIs or production writes.
 *   - Delete the temporary route and fixtures once review is complete.
 */

import React from 'react';

export const STRESS_FIXTURES = {
  text: {
    empty: '',
    oneWord: 'Active',
    typical: 'Quarterly Invoice Reconciliation',
    multiSentence:
      'Automated reconciliation checks every posted ledger entry against bank settlement batches and flags discrepancies before month-end close.',
    unbreakable60:
      'https://billing.example.com/invoices/INV-2026-0000000000000000000000948271',
  },
  shape: {
    emojiMixed: 'Urgent review required ⚠️🔥 before 17:00 WIB ✅',
    rtl: 'تقرير الفواتير الشهرية المكتملة',
    mixedDirection: 'فاتورة Acme Cloud POS #INV-2049 مستحقة غداً',
    diacriticsTall: 'Đánh giá hiệu suất hệ thống — Ångström & Łódź',
    tabularNumbers: ['1,240.00', '98,450.50', '0.05', '12,000,000.00'],
  },
  quantities: {
    zero: [] as string[],
    one: ['Primary Item'],
    realistic: ['Operations', 'Finance', 'Procurement', 'Warehouse', 'Support'],
    tenX: Array.from({ length: 50 }, (_, i) => `Record #${String(i + 1).padStart(3, '0')} — Ledger Entry`),
  },
} as const;

export interface StressScenario {
  axis: 'content-length' | 'content-shape' | 'quantity' | 'container' | 'state' | 'variant';
  label: string;
  width?: string;
  squeezed?: boolean;
  note?: string;
  render: () => React.ReactNode;
}

export interface ComponentStressHarnessProps {
  componentName: string;
  summary: string;
  droppedAxes: string[];
  scenarios: StressScenario[];
}

export function ComponentStressHarness({
  componentName,
  summary,
  droppedAxes,
  scenarios,
}: ComponentStressHarnessProps) {
  return (
    <main
      style={{
        maxWidth: '1280px',
        margin: '0 auto',
        padding: '2rem 1.5rem 5rem',
        display: 'grid',
        gap: '2rem',
      }}
    >
      <header style={{ borderBottom: '1px solid currentColor', paddingBottom: '1rem' }}>
        <h1 style={{ margin: 0, fontSize: '1.5rem' }}>Stress Harness: {componentName}</h1>
        <p style={{ margin: '0.5rem 0 0', opacity: 0.8 }}>{summary}</p>
        {droppedAxes.length > 0 && (
          <p style={{ margin: '0.5rem 0 0', fontSize: '0.875rem', opacity: 0.7 }}>
            Dropped axes (cue not matched): {droppedAxes.join(' · ')}
          </p>
        )}
        <p style={{ margin: '0.5rem 0 0', fontSize: '0.875rem', opacity: 0.7 }}>
          Toggle OS dark mode, 200% browser zoom, Tab focus, and prefers-reduced-motion live in the browser.
        </p>
      </header>

      {scenarios.map((scenario) => (
        <section
          key={`${scenario.axis}-${scenario.label}`}
          style={{
            display: 'grid',
            gap: '0.5rem',
            border: '1px dashed color-mix(in srgb, currentColor 25%, transparent)',
            borderRadius: '0.5rem',
            padding: '1rem',
          }}
        >
          <div style={{ fontSize: '0.8125rem', fontFamily: 'monospace', opacity: 0.75 }}>
            [{scenario.axis}] {scenario.label}
            {scenario.width ? ` — container: ${scenario.width}` : ''}
          </div>
          {scenario.note && (
            <div style={{ fontSize: '0.8125rem', fontWeight: 600 }}>Observed break: {scenario.note}</div>
          )}
          {scenario.squeezed ? (
            <div style={{ display: 'flex', gap: '0.75rem', maxWidth: '420px', alignItems: 'center' }}>
              <div style={{ flex: '0 0 180px', padding: '0.5rem', border: '1px solid currentColor', opacity: 0.6 }}>
                Fixed 180px Sibling
              </div>
              <div style={{ flex: '1 1 auto', minWidth: 0 }}>{scenario.render()}</div>
            </div>
          ) : (
            <div style={{ width: scenario.width ?? '100%', maxWidth: '100%' }}>{scenario.render()}</div>
          )}
        </section>
      ))}
    </main>
  );
}
