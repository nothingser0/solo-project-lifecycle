'use client';

/**
 * Deterministic Live HTML Product Demo Engine (Zero Dependencies)
 *
 * Replaces blurry GIFs/MP4 screen recordings with sharp, text-selectable live HTML demos.
 * Core invariant: every frame is a pure function of one clock `t` (seconds into the current step),
 * rendered inside a fixed 1200x750 stage scaled uniformly (`--demo-scale = containerWidth / 1200`).
 *
 * Supports:
 *   - Automatic pause when scrolled offscreen (IntersectionObserver)
 *   - Step switching without setTimeout drift
 *   - Deterministic screenshot freeze via URL query `?t=<seconds>&step=<index>`
 *   - Static designed end-frame under prefers-reduced-motion: reduce
 */

import React, { useEffect, useRef, useState } from 'react';

export interface DemoStep {
  id: string;
  label: string;
  durationSec: number;
  /** Render the entire 1200x750 stage deterministically from elapsed time t (0..durationSec). */
  render: (t: number, progress: number) => React.ReactNode;
}

export interface InteractiveHtmlDemoProps {
  title: string;
  steps: DemoStep[];
  stageWidth?: number;
  stageHeight?: number;
  loop?: boolean;
}

export function InteractiveHtmlDemo({
  title,
  steps,
  stageWidth = 1200,
  stageHeight = 750,
  loop = true,
}: InteractiveHtmlDemoProps) {
  const hostRef = useRef<HTMLDivElement>(null);
  const [scale, setScale] = useState(1);
  const [stepIndex, setStepIndex] = useState(0);
  const [elapsed, setElapsed] = useState(0);
  const [inView, setInView] = useState(true);
  const [reducedMotion, setReducedMotion] = useState(false);
  const [frozenTime, setFrozenTime] = useState<number | null>(null);

  // Respect prefers-reduced-motion + optional ?t=N&step=K deterministic freeze harness
  useEffect(() => {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    const syncMotion = () => setReducedMotion(mq.matches);
    syncMotion();
    mq.addEventListener('change', syncMotion);

    const params = new URLSearchParams(window.location.search);
    const qStep = params.get('step');
    if (qStep !== null && Number.isInteger(Number(qStep))) {
      const clamped = Math.max(0, Math.min(steps.length - 1, Number(qStep)));
      setStepIndex(clamped);
    }
    const qTime = params.get('t');
    if (qTime !== null && Number.isFinite(Number(qTime))) {
      setFrozenTime(Math.max(0, Number(qTime)));
    }

    return () => mq.removeEventListener('change', syncMotion);
  }, [steps.length]);

  // Uniformly scale the 1200x750 stage to fit any container width without reflowing inner UI
  useEffect(() => {
    const el = hostRef.current;
    if (!el) return;
    const ro = new ResizeObserver((entries) => {
      const width = entries[0]?.contentRect.width || stageWidth;
      setScale(Math.min(1, width / stageWidth));
    });
    ro.observe(el);
    return () => ro.disconnect();
  }, [stageWidth]);

  // Play only while visible on screen
  useEffect(() => {
    const el = hostRef.current;
    if (!el) return;
    const io = new IntersectionObserver(
      (entries) => setInView(Boolean(entries[0]?.isIntersecting)),
      { threshold: 0.15 }
    );
    io.observe(el);
    return () => io.disconnect();
  }, []);

  const activeStep = steps[stepIndex] ?? steps[0];

  // Single deterministic rAF clock (no chained setTimeouts)
  useEffect(() => {
    if (!activeStep) return;
    if (frozenTime !== null) {
      setElapsed(Math.min(activeStep.durationSec, frozenTime));
      return;
    }
    if (reducedMotion) {
      setElapsed(activeStep.durationSec);
      return;
    }
    if (!inView) return;

    let rafId = 0;
    let lastTs = performance.now();
    let localT = elapsed >= activeStep.durationSec ? 0 : elapsed;

    const tick = (now: number) => {
      const dt = Math.min(0.1, (now - lastTs) / 1000); // clamp tab-switch jumps
      lastTs = now;
      localT += dt;
      if (localT >= activeStep.durationSec) {
        if (stepIndex < steps.length - 1) {
          setStepIndex((i) => i + 1);
          setElapsed(0);
          return;
        }
        if (loop) {
          setStepIndex(0);
          setElapsed(0);
          return;
        }
        setElapsed(activeStep.durationSec);
        return;
      }
      setElapsed(localT);
      rafId = requestAnimationFrame(tick);
    };

    rafId = requestAnimationFrame(tick);
    return () => cancelAnimationFrame(rafId);
  }, [activeStep, frozenTime, inView, loop, reducedMotion, stepIndex, steps.length]);

  if (!activeStep) return null;

  const progress = activeStep.durationSec > 0 ? Math.min(1, elapsed / activeStep.durationSec) : 1;

  return (
    <figure style={{ margin: 0, display: 'grid', gap: '0.75rem' }} aria-label={title}>
      <div
        ref={hostRef}
        style={{
          width: '100%',
          height: `${Math.round(stageHeight * scale)}px`,
          overflow: 'hidden',
          borderRadius: '0.75rem',
          border: '1px solid var(--border, #d4d4d8)',
          position: 'relative',
        }}
      >
        <div
          style={{
            width: `${stageWidth}px`,
            height: `${stageHeight}px`,
            transform: `scale(${scale})`,
            transformOrigin: 'top left',
            position: 'relative',
          }}
        >
          {activeStep.render(elapsed, progress)}
        </div>
      </div>

      {steps.length > 1 && (
        <div role="tablist" aria-label={`${title} steps`} style={{ display: 'flex', flexWrap: 'wrap', gap: '0.5rem' }}>
          {steps.map((s, idx) => {
            const active = idx === stepIndex;
            return (
              <button
                key={s.id}
                type="button"
                role="tab"
                aria-selected={active}
                onClick={() => {
                  setFrozenTime(null);
                  setStepIndex(idx);
                  setElapsed(reducedMotion ? s.durationSec : 0);
                }}
                style={{
                  minHeight: '44px',
                  padding: '0 0.875rem',
                  borderRadius: '0.5rem',
                  border: '1px solid var(--border, #d4d4d8)',
                  background: active ? 'var(--foreground, #111827)' : 'transparent',
                  color: active ? 'var(--background, #ffffff)' : 'var(--foreground, #111827)',
                  fontSize: '0.875rem',
                  cursor: 'pointer',
                }}
              >
                {idx + 1}. {s.label}
              </button>
            );
          })}
        </div>
      )}
    </figure>
  );
}
