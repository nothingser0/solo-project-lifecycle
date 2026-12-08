/**
 * Accessible Responsive SVG Chart Core (Zero Dependencies)
 *
 * Copy into your project (e.g. src/components/charts/charts-core.tsx) alongside charts.css.
 * Enforces:
 *   - Data honesty: null gaps break lines (never plotted as 0), bars start at 0, monotone splines never overshoot
 *   - Responsive narrow-width layout: never rotates labels, never shrinks viewBox, >= 11px label floor
 *   - Accessibility: aria-hidden SVG + text takeaway + semantic data table + single-tab-stop keyboard scrub
 */

import React, { useCallback, useId, useState } from 'react';

export interface ChartDatum {
  label: string;
  shortLabel?: string;
  value: number | null;
}

export interface ChartLayoutOptions {
  data: ChartDatum[];
  width: number;
  height: number;
  chartType: 'line' | 'bar';
  referenceValues?: number[];
  minFontPx?: number;
}

export interface ChartTick {
  value: number;
  y: number;
  formatted: string;
}

export interface ChartPointLayout {
  index: number;
  label: string;
  x: number;
  y: number | null;
  value: number | null;
  showXLabel: boolean;
}

export interface ChartLayoutResult {
  plot: { left: number; top: number; right: number; bottom: number; width: number; height: number };
  yMin: number;
  yMax: number;
  yTicks: ChartTick[];
  points: ChartPointLayout[];
  fontPx: number;
  compact: boolean;
}

export function formatHumanNumber(value: number): string {
  const abs = Math.abs(value);
  if (abs >= 1_000_000_000) return `${(value / 1_000_000_000).toFixed(1).replace(/\.0$/, '')}B`;
  if (abs >= 1_000_000) return `${(value / 1_000_000).toFixed(1).replace(/\.0$/, '')}M`;
  if (abs >= 1_000) return `${(value / 1_000).toFixed(1).replace(/\.0$/, '')}K`;
  return Number.isInteger(value) ? String(value) : value.toFixed(1);
}

function niceStep(range: number, targetTicks: number): number {
  const rough = range / Math.max(1, targetTicks);
  const mag = Math.pow(10, Math.floor(Math.log10(rough || 1)));
  const norm = rough / mag;
  if (norm <= 1.5) return 1 * mag;
  if (norm <= 3) return 2 * mag;
  if (norm <= 7) return 5 * mag;
  return 10 * mag;
}

/**
 * Pure deterministic layout solver. Test across 260, 320, 390, 768, 1040px without DOM dependencies.
 */
export function computeChartLayout(opts: ChartLayoutOptions): ChartLayoutResult {
  const { data, width, height, chartType, referenceValues = [], minFontPx = 11 } = opts;
  const compact = width < 420;
  const fontPx = Math.max(11, minFontPx);

  const numericValues = data
    .map((d) => d.value)
    .filter((v): v is number => v !== null && Number.isFinite(v));
  const allDomainValues = [...numericValues, ...referenceValues];

  const rawMin = allDomainValues.length ? Math.min(...allDomainValues) : 0;
  const rawMax = allDomainValues.length ? Math.max(...allDomainValues) : 100;

  // Bars MUST start at zero; lines may zoom around positive ranges
  const baseMin = chartType === 'bar' ? Math.min(0, rawMin) : rawMin;
  const span = Math.max(1, rawMax - baseMin);
  const tickCount = compact ? 3 : 4;
  const step = niceStep(span, tickCount);

  const yMin = chartType === 'bar' ? Math.min(0, Math.floor(baseMin / step) * step) : Math.floor(baseMin / step) * step;
  const yMax = Math.ceil((rawMax + span * 0.05) / step) * step;

  const padLeft = compact ? 12 : 44;
  const padRight = 14;
  const padTop = 14;
  const padBottom = 26;

  const plotWidth = Math.max(40, width - padLeft - padRight);
  const plotHeight = Math.max(40, height - padTop - padBottom);
  const yScale = (v: number) => padTop + plotHeight - ((v - yMin) / Math.max(1e-6, yMax - yMin)) * plotHeight;

  const yTicks: ChartTick[] = [];
  for (let v = yMin; v <= yMax + step * 0.001; v += step) {
    yTicks.push({ value: v, y: yScale(v), formatted: formatHumanNumber(v) });
  }

  // Thin X-axis labels horizontally based on estimated pixel width so labels never rotate or collide
  const maxLabelChars = Math.max(
    1,
    ...data.map((d) => (compact && d.shortLabel ? d.shortLabel : d.label).length)
  );
  const estLabelWidth = maxLabelChars * (fontPx * 0.62) + 14;
  const maxVisibleLabels = Math.max(2, Math.floor(plotWidth / estLabelWidth));
  const labelStride = Math.max(1, Math.ceil(data.length / maxVisibleLabels));

  const points: ChartPointLayout[] = data.map((d, idx) => {
    const t = data.length <= 1 ? 0.5 : idx / (data.length - 1);
    const x = padLeft + t * plotWidth;
    const isEdge = idx === 0 || idx === data.length - 1;
    const showXLabel = isEdge || (idx % labelStride === 0 && data.length - 1 - idx >= Math.ceil(labelStride / 2));
    return {
      index: idx,
      label: compact && d.shortLabel ? d.shortLabel : d.label,
      x,
      y: d.value === null ? null : yScale(d.value),
      value: d.value,
      showXLabel,
    };
  });

  return {
    plot: {
      left: padLeft,
      top: padTop,
      right: padLeft + plotWidth,
      bottom: padTop + plotHeight,
      width: plotWidth,
      height: plotHeight,
    },
    yMin,
    yMax,
    yTicks,
    points,
    fontPx,
    compact,
  };
}

/**
 * Splits a series at null gaps so missing/future periods never fabricate a line down to zero.
 */
export function splitLineRuns(points: ChartPointLayout[]): Array<Array<{ x: number; y: number }>> {
  const runs: Array<Array<{ x: number; y: number }>> = [];
  let current: Array<{ x: number; y: number }> = [];
  for (const pt of points) {
    if (pt.y === null) {
      if (current.length) {
        runs.push(current);
        current = [];
      }
    } else {
      current.push({ x: pt.x, y: pt.y });
    }
  }
  if (current.length) runs.push(current);
  return runs;
}

/**
 * Fritsch-Carlson monotone cubic spline path: smooth without overshooting data extrema.
 */
export function monotonePath(pts: Array<{ x: number; y: number }>): string {
  if (pts.length === 0) return '';
  if (pts.length === 1) return `M ${pts[0].x.toFixed(1)} ${pts[0].y.toFixed(1)}`;
  if (pts.length === 2) {
    return `M ${pts[0].x.toFixed(1)} ${pts[0].y.toFixed(1)} L ${pts[1].x.toFixed(1)} ${pts[1].y.toFixed(1)}`;
  }

  const n = pts.length;
  const dx: number[] = [];
  const slopes: number[] = [];
  for (let i = 0; i < n - 1; i += 1) {
    const d = pts[i + 1].x - pts[i].x || 1;
    dx.push(d);
    slopes.push((pts[i + 1].y - pts[i].y) / d);
  }

  const m: number[] = new Array(n).fill(0);
  m[0] = slopes[0];
  m[n - 1] = slopes[n - 2];
  for (let i = 1; i < n - 1; i += 1) {
    if (slopes[i - 1] * slopes[i] <= 0) {
      m[i] = 0;
    } else {
      const w1 = dx[i - 1] + 2 * dx[i];
      const w2 = 2 * dx[i - 1] + dx[i];
      m[i] = (w1 + w2) / (w1 / slopes[i - 1] + w2 / slopes[i]);
    }
  }

  let d = `M ${pts[0].x.toFixed(1)} ${pts[0].y.toFixed(1)}`;
  for (let i = 0; i < n - 1; i += 1) {
    const step = dx[i] / 3;
    const c1x = pts[i].x + step;
    const c1y = pts[i].y + m[i] * step;
    const c2x = pts[i + 1].x - step;
    const c2y = pts[i + 1].y - m[i + 1] * step;
    d += ` C ${c1x.toFixed(1)} ${c1y.toFixed(1)}, ${c2x.toFixed(1)} ${c2y.toFixed(1)}, ${pts[i + 1].x.toFixed(1)} ${pts[i + 1].y.toFixed(1)}`;
  }
  return d;
}

export interface ChartDataTableProps {
  caption: string;
  data: ChartDatum[];
  valueHeader?: string;
  formatValue?: (v: number) => string;
  visible?: boolean;
}

export function ChartDataTable({
  caption,
  data,
  valueHeader = 'Value',
  formatValue = formatHumanNumber,
  visible = false,
}: ChartDataTableProps) {
  return (
    <table className={visible ? 'spl-chart-table' : 'spl-sr-only'}>
      <caption>{caption}</caption>
      <thead>
        <tr>
          <th scope="col">Period</th>
          <th scope="col">{valueHeader}</th>
        </tr>
      </thead>
      <tbody>
        {data.map((row) => (
          <tr key={row.label}>
            <th scope="row">{row.label}</th>
            <td>{row.value === null ? 'Not tracked' : formatValue(row.value)}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export interface AccessibleChartFrameProps {
  title: string;
  takeaway: string;
  data: ChartDatum[];
  formatValue?: (v: number) => string;
  children: (activeIndex: number | null, setActiveIndex: (i: number | null) => void) => React.ReactNode;
}

export function AccessibleChartFrame({
  title,
  takeaway,
  data,
  formatValue = formatHumanNumber,
  children,
}: AccessibleChartFrameProps) {
  const [activeIndex, setActiveIndex] = useState<number | null>(null);
  const [showTable, setShowTable] = useState(false);
  const titleId = useId();

  const current = activeIndex !== null ? data[activeIndex] : null;
  const valueText = current
    ? `${current.label}: ${current.value === null ? 'Not tracked' : formatValue(current.value)}`
    : `${title}. Use left and right arrow keys to inspect values.`;

  const onKeyDown = useCallback(
    (e: React.KeyboardEvent<HTMLDivElement>) => {
      if (!data.length) return;
      if (e.key === 'ArrowRight') {
        e.preventDefault();
        setActiveIndex((prev) => (prev === null ? 0 : Math.min(data.length - 1, prev + 1)));
      } else if (e.key === 'ArrowLeft') {
        e.preventDefault();
        setActiveIndex((prev) => (prev === null ? data.length - 1 : Math.max(0, prev - 1)));
      } else if (e.key === 'Home') {
        e.preventDefault();
        setActiveIndex(0);
      } else if (e.key === 'End') {
        e.preventDefault();
        setActiveIndex(data.length - 1);
      } else if (e.key === 'Escape') {
        setActiveIndex(null);
      }
    },
    [data.length]
  );

  return (
    <figure className="spl-chart-card" aria-labelledby={titleId}>
      <figcaption className="spl-chart-header">
        <div>
          <h3 id={titleId} className="spl-chart-title">
            {title}
          </h3>
          <p className="spl-chart-takeaway">{takeaway}</p>
        </div>
        <button
          type="button"
          className="spl-chart-toggle"
          aria-pressed={showTable}
          onClick={() => setShowTable((v) => !v)}
        >
          {showTable ? 'Hide table' : 'View as table'}
        </button>
      </figcaption>

      <div
        className="spl-chart-stage"
        tabIndex={0}
        role="slider"
        aria-roledescription="interactive chart"
        aria-label={title}
        aria-valuemin={0}
        aria-valuemax={Math.max(0, data.length - 1)}
        aria-valuenow={activeIndex ?? 0}
        aria-valuetext={valueText}
        onKeyDown={onKeyDown}
        onBlur={() => setActiveIndex(null)}
      >
        {children(activeIndex, setActiveIndex)}
      </div>

      <ChartDataTable caption={title} data={data} formatValue={formatValue} visible={showTable} />
    </figure>
  );
}
