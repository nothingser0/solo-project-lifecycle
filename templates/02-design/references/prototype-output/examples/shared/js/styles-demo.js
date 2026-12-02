/**
 * Interactive hardware, acoustic, and form state handlers for M04 style exemplars.
 */
document.addEventListener('DOMContentLoaded', () => {
  const reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  // Kinetik-02 (Tactile Industrial): Live Phosphor OLED Oscilloscope & Hardware Deck
  const wavePath = document.getElementById('oled-waveform-path');
  const waveGlow = document.getElementById('oled-waveform-glow');
  const cadToast = document.getElementById('cad-toast');
  const cadToastText = document.getElementById('cad-toast-text');
  const cadToastClose = document.getElementById('cad-toast-close');
  const showCadToast = (msg) => {
    if (!cadToast || !cadToastText) return;
    cadToastText.textContent = msg;
    cadToast.hidden = false;
  };
  if (cadToastClose && cadToast) {
    cadToastClose.addEventListener('click', () => { cadToast.hidden = true; });
  }

  let waveMode = 'sine';
  let cutoffHz = 1840;
  let driveDb = 4.0;
  let clockBpm = 124;
  let scopePhase = 0;
  let scopeRunning = !reduceMotion;
  let scopeRaf = null;
  let lastFocusedFreq = '440.0 Hz';

  const shapeSample = (theta, mode) => {
    if (mode === 'tri') {
      return (2 / Math.PI) * Math.asin(Math.sin(theta));
    }
    if (mode === 'square') {
      const s = Math.sin(theta);
      const slope = cutoffHz < 1200 ? 1.8 : cutoffHz < 3000 ? 4.0 : 9.0;
      return Math.tanh(s * slope);
    }
    return Math.sin(theta);
  };

  const buildHarmonicPath = (activeFreqs, phaseOffset = 0) => {
    const pts = [];
    const width = 460;
    const midY = 48;
    const cutoffGain = Math.min(1.15, 0.58 + cutoffHz / 8500);
    const driveGain = 1 + driveDb / 14;
    for (let x = 0; x <= width; x += 5) {
      let y = 0;
      activeFreqs.forEach((hz, idx) => {
        if (hz > cutoffHz * 0.72 && idx > 0) return;
        const cycles = (hz / 220) * 1.45;
        const amp = (15 / (idx + 1)) * cutoffGain;
        const theta = (x / width) * Math.PI * 2 * cycles + phaseOffset * (idx + 1) * 0.65;
        y += shapeSample(theta, waveMode) * amp;
      });
      if (activeFreqs.length === 0) {
        y = 0;
      } else {
        y = Math.tanh((y * driveGain) / 26) * 34;
      }
      pts.push(`${x === 0 ? 'M' : 'L'} ${x} ${(midY + y).toFixed(1)}`);
    }
    return pts.join(' ');
  };

  const getActiveFreqs = () =>
    Array.from(document.querySelectorAll('[data-keycap][aria-pressed="true"]')).map((b) =>
      parseFloat(b.getAttribute('data-hz') || '440')
    );

  const drawScopeFrame = () => {
    if (!wavePath) return;
    const d = buildHarmonicPath(getActiveFreqs(), scopePhase);
    wavePath.setAttribute('d', d);
    if (waveGlow) waveGlow.setAttribute('d', d);
  };

  const syncOscillator = (focusedFreq) => {
    if (focusedFreq) lastFocusedFreq = focusedFreq;
    const freqs = getActiveFreqs();
    const readout = document.getElementById('oled-readout');
    const status = document.getElementById('oled-status');
    if (readout && status) {
      readout.textContent = freqs.length ? lastFocusedFreq || `${freqs[0].toFixed(1)} Hz` : 'STANDBY';
      status.textContent = `${freqs.length} CH ACTIVE · ${waveMode.toUpperCase()}`;
    }
    drawScopeFrame();
  };

  if (wavePath) {
    syncOscillator('440.0 Hz');
    const runToggle = document.getElementById('cad-scope-run');
    const runLabel = document.getElementById('cad-scope-run-label');
    const tickScope = () => {
      if (!scopeRunning) return;
      scopePhase += (clockBpm / 120) * 0.045;
      drawScopeFrame();
      scopeRaf = requestAnimationFrame(tickScope);
    };
    if (scopeRunning) scopeRaf = requestAnimationFrame(tickScope);

    if (runToggle) {
      if (reduceMotion) {
        runToggle.setAttribute('aria-pressed', 'false');
        if (runLabel) runLabel.textContent = 'Jalankan Osiloskop';
      }
      runToggle.addEventListener('click', () => {
        scopeRunning = !scopeRunning;
        runToggle.setAttribute('aria-pressed', scopeRunning ? 'true' : 'false');
        if (runLabel) runLabel.textContent = scopeRunning ? 'Bekukan Gelombang' : 'Jalankan Osiloskop';
        if (scopeRaf) cancelAnimationFrame(scopeRaf);
        if (scopeRunning) scopeRaf = requestAnimationFrame(tickScope);
      });
    }
  }

  document.querySelectorAll('[data-keycap]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const pressed = btn.getAttribute('aria-pressed') === 'true';
      btn.setAttribute('aria-pressed', pressed ? 'false' : 'true');
      syncOscillator(btn.getAttribute('data-freq'));
    });
  });

  document.querySelectorAll('[data-wave-mode]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-wave-mode]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      waveMode = btn.getAttribute('data-wave-mode') || 'sine';
      syncOscillator();
    });
  });

  document.querySelectorAll('[data-filter-step]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-filter-step]').forEach((other) => other.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      cutoffHz = parseInt(btn.getAttribute('data-cutoff-num') || '1840', 10);
      const cutoffEl = document.getElementById('oled-cutoff');
      if (cutoffEl) cutoffEl.textContent = btn.getAttribute('data-filter-step');
      drawScopeFrame();
    });
  });

  const driveValEl = document.getElementById('cad-drive-val');
  const oledDriveEl = document.getElementById('oled-drive');
  const syncDrive = () => {
    const label = `+${driveDb.toFixed(1)}`;
    if (driveValEl) driveValEl.textContent = label;
    if (oledDriveEl) oledDriveEl.textContent = `${label} dB`;
    drawScopeFrame();
  };
  const driveMinus = document.getElementById('cad-drive-minus');
  const drivePlus = document.getElementById('cad-drive-plus');
  if (driveMinus) driveMinus.addEventListener('click', () => { driveDb = Math.max(0, driveDb - 1); syncDrive(); });
  if (drivePlus) drivePlus.addEventListener('click', () => { driveDb = Math.min(12, driveDb + 1); syncDrive(); });

  const bpmValEl = document.getElementById('cad-bpm-val');
  const oledBpmEl = document.getElementById('oled-bpm');
  const syncBpm = () => {
    if (bpmValEl) bpmValEl.textContent = String(clockBpm);
    if (oledBpmEl) oledBpmEl.textContent = `${clockBpm} BPM`;
  };
  const bpmMinus = document.getElementById('cad-bpm-minus');
  const bpmPlus = document.getElementById('cad-bpm-plus');
  if (bpmMinus) bpmMinus.addEventListener('click', () => { clockBpm = Math.max(80, clockBpm - 4); syncBpm(); });
  if (bpmPlus) bpmPlus.addEventListener('click', () => { clockBpm = Math.min(160, clockBpm + 4); syncBpm(); });

  const cadPatches = {
    sub: { keys: [true, false, false], wave: 'sine', cutoff: '640 Hz', drive: 6, bpm: 96, focus: '220.0 Hz' },
    chord: { keys: [true, true, true], wave: 'sine', cutoff: '1,840 Hz', drive: 4, bpm: 124, focus: '440.0 Hz' },
    bell: { keys: [false, true, true], wave: 'tri', cutoff: '9,600 Hz', drive: 2, bpm: 136, focus: '880.0 Hz' },
  };
  document.querySelectorAll('[data-cad-preset]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const p = cadPatches[btn.getAttribute('data-cad-preset')];
      if (!p) return;
      document.querySelectorAll('[data-cad-preset]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      document.querySelectorAll('[data-keycap]').forEach((k, idx) => {
        k.setAttribute('aria-pressed', p.keys[idx] ? 'true' : 'false');
      });
      const waveBtn = document.querySelector(`[data-wave-mode="${p.wave}"]`);
      if (waveBtn) {
        document.querySelectorAll('[data-wave-mode]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
        waveBtn.setAttribute('aria-pressed', 'true');
        waveMode = p.wave;
      }
      const filterBtn = document.querySelector(`[data-filter-step="${p.cutoff}"]`);
      if (filterBtn) filterBtn.click();
      driveDb = p.drive;
      clockBpm = p.bpm;
      syncDrive();
      syncBpm();
      syncOscillator(p.focus);
      showCadToast(`Preset ${btn.textContent} dimuat ke osilator.`);
    });
  });

  const calBtn = document.getElementById('cad-calibrate-btn');
  const cadStatus = document.getElementById('cad-status');
  if (calBtn && cadStatus) {
    calBtn.addEventListener('click', () => {
      cadStatus.textContent = 'Kalibrasi titik nol DAC selesai tanpa penyimpangan (±0.01 mV).';
      showCadToast('Kalibrasi nol DAC 24-bit selesai (±0.01 mV).');
    });
  }

  const diagDialog = document.getElementById('cad-diag-dialog');
  const openDiag = document.getElementById('cad-open-diag');
  const closeDiag = document.getElementById('cad-diag-close');
  const okDiag = document.getElementById('cad-diag-ok');
  if (diagDialog && openDiag) {
    openDiag.addEventListener('click', () => diagDialog.showModal());
    if (closeDiag) closeDiag.addEventListener('click', () => diagDialog.close());
    if (okDiag) okDiag.addEventListener('click', () => diagDialog.close());
    diagDialog.addEventListener('click', (ev) => {
      if (ev.target === diagDialog) diagDialog.close();
    });
  }

  const cadFinishVal = document.getElementById('cad-finish-value');
  document.querySelectorAll('[data-cad-select]').forEach((wrap) => {
    const trigger = wrap.querySelector('.cad-select-trigger');
    const menu = wrap.querySelector('.cad-select-menu');
    if (!trigger || !menu || !cadFinishVal) return;
    const closeMenu = () => {
      menu.hidden = true;
      trigger.setAttribute('aria-expanded', 'false');
    };
    trigger.addEventListener('click', () => {
      const open = menu.hidden;
      menu.hidden = !open;
      trigger.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    menu.querySelectorAll('.cad-select-option').forEach((opt) => {
      const choose = () => {
        menu.querySelectorAll('.cad-select-option').forEach((o) => o.setAttribute('aria-selected', 'false'));
        opt.setAttribute('aria-selected', 'true');
        cadFinishVal.textContent = opt.getAttribute('data-value') || opt.textContent;
        closeMenu();
        trigger.focus();
      };
      opt.addEventListener('click', choose);
      opt.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); choose(); }
        if (ev.key === 'Escape') { closeMenu(); trigger.focus(); }
      });
    });
    document.addEventListener('click', (ev) => {
      if (!wrap.contains(ev.target)) closeMenu();
    });
  });

  const cadOrderForm = document.getElementById('cad-order-form');
  if (cadOrderForm) {
    cadOrderForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = document.getElementById('cad-email');
      const msg = document.getElementById('cad-order-msg');
      if (!email || !msg) return;
      const val = email.value.trim();
      if (!val || !val.includes('@')) {
        msg.style.color = '#C2410C';
        msg.textContent = 'Masukkan email studio aktif untuk nomor alokasi rak.';
        email.focus();
        return;
      }
      const finish = cadFinishVal ? cadFinishVal.textContent : 'Perak Anodized';
      msg.style.color = '#1C2120';
      msg.textContent = `Alokasi Batch #04 (${finish}) dicatat untuk ${val}.`;
      showCadToast(`Alokasi Kinetik-02 (${finish}) dikirim ke ${val}.`);
      email.value = '';
    });
  }

  // Pelagic Field 04 (Glassmorphism): Depth switcher, reactive waveform, clip loader, log & dispatch
  const pelagicWaveBars = document.getElementById('pelagic-wave-bars');
  const pelagicToast = document.getElementById('pelagic-toast');
  const pelagicToastText = document.getElementById('pelagic-toast-text');
  const pelagicToastClose = document.getElementById('pelagic-toast-close');
  const showPelagicToast = (msg) => {
    if (!pelagicToast || !pelagicToastText) return;
    pelagicToastText.textContent = msg;
    pelagicToast.hidden = false;
  };
  if (pelagicToastClose && pelagicToast) {
    pelagicToastClose.addEventListener('click', () => { pelagicToast.hidden = true; });
  }

  let pelagicDepth = '140';
  let pelagicFilter = 'full';
  let pelagicPlaying = false;
  let pelagicTick = 0;
  let pelagicRaf = null;
  let pelagicClipTitle = '01 · Arus Palung Weber';

  const drawPelagicBars = () => {
    if (!pelagicWaveBars) return;
    const ns = 'http://www.w3.org/2000/svg';
    const count = 40;
    const depthAmp = pelagicDepth === '18' ? 1.1 : pelagicDepth === '420' ? 0.72 : 0.92;
    const freqScale = pelagicFilter === 'low' ? 0.25 : pelagicFilter === 'bio' ? 0.65 : 0.42;
    const color = pelagicFilter === 'bio' ? '#E9C46A' : '#5EEAD4';

    if (pelagicWaveBars.childElementCount !== count) {
      pelagicWaveBars.replaceChildren();
      for (let i = 0; i < count; i += 1) {
        const r = document.createElementNS(ns, 'rect');
        r.setAttribute('x', String(8 + i * 15.8));
        r.setAttribute('width', '6');
        r.setAttribute('rx', '3');
        pelagicWaveBars.appendChild(r);
      }
    }
    pelagicWaveBars.setAttribute('fill', color);
    Array.from(pelagicWaveBars.children).forEach((rect, i) => {
      const wave = Math.abs(Math.sin(i * freqScale + pelagicTick)) * 38 + 10;
      const h = Math.max(8, Math.min(58, Math.round(wave * depthAmp)));
      const y = Math.round((72 - h) / 2);
      rect.setAttribute('y', String(y));
      rect.setAttribute('height', String(h));
    });
  };
  if (pelagicWaveBars) drawPelagicBars();

  const pelagicLogDetails = {
    '18': {
      title: 'Karang Hatta · Terumbu Dangkal',
      body: 'Hidrofon ditempatkan 2 meter di atas lereng karang keras untuk merekam aktivitas udang pistol dan arus pasang surut.',
      temp: '27.8 °C',
    },
    '140': {
      title: 'Selat Banda Selatan · Palung Weber',
      body: 'Hidrofon diturunkan menggunakan kabel Kevlar berpelindung ganda untuk menghindari dengung arus permukaan.',
      temp: '19.4 °C',
    },
    '420': {
      title: 'Lereng Vulkanik Api · Zona Batipelagik',
      body: 'Rekaman zona gelap batipelagik menangkap resonansi sub-bass arus dalam dan gema dinding kaldera.',
      temp: '10.6 °C',
    },
  };

  const setPelagicDepthState = (depthCode) => {
    pelagicDepth = depthCode;
    document.body.setAttribute('data-depth-tint', depthCode);
    const btn = document.querySelector(`[data-depth-btn][data-depth-code="${depthCode}"]`);
    if (btn) {
      document.querySelectorAll('[data-depth-btn]').forEach((other) => other.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      const siteEl = document.getElementById('pelagic-site');
      const depthEl = document.getElementById('pelagic-depth');
      const coordsEl = document.getElementById('pelagic-coords');
      const descEl = document.getElementById('pelagic-desc');
      if (siteEl) siteEl.textContent = btn.getAttribute('data-site') || '';
      if (depthEl) depthEl.textContent = btn.getAttribute('data-depth') || '';
      if (coordsEl) coordsEl.textContent = btn.getAttribute('data-coords') || '';
      if (descEl) descEl.textContent = btn.getAttribute('data-desc') || '';
    }
    const log = pelagicLogDetails[depthCode];
    if (log) {
      const lt = document.getElementById('pelagic-log-title');
      const lb = document.getElementById('pelagic-log-body');
      const ltemp = document.getElementById('pelagic-log-temp');
      if (lt) lt.textContent = log.title;
      if (lb) lb.textContent = log.body;
      if (ltemp) ltemp.textContent = log.temp;
    }
    drawPelagicBars();
  };

  document.querySelectorAll('[data-depth-btn]').forEach((btn) => {
    btn.addEventListener('click', () => {
      setPelagicDepthState(btn.getAttribute('data-depth-code') || '140');
    });
  });

  document.querySelectorAll('[data-pelagic-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-pelagic-filter]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      pelagicFilter = btn.getAttribute('data-pelagic-filter') || 'full';
      drawPelagicBars();
    });
  });

  document.querySelectorAll('[data-pelagic-clip]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-pelagic-clip]').forEach((b) => {
        b.setAttribute('aria-pressed', 'false');
        b.textContent = 'Muat Klip';
      });
      btn.setAttribute('aria-pressed', 'true');
      btn.textContent = 'Dimuat';
      pelagicClipTitle = btn.getAttribute('data-pelagic-clip') || pelagicClipTitle;
      const timer = document.getElementById('pelagic-timer');
      const status = document.getElementById('frost-status');
      if (timer) timer.textContent = btn.getAttribute('data-clip-time') || '14:22 / 45:00';
      if (status) status.textContent = `${pelagicPlaying ? 'Memutar' : 'Siap diputar'} · ${pelagicClipTitle}`;
      setPelagicDepthState(btn.getAttribute('data-clip-depth') || '140');
      showPelagicToast(`${pelagicClipTitle} dimuat ke dek pemutar.`);
    });
  });

  const playToggle = document.getElementById('pelagic-play-btn');
  if (playToggle) {
    const animateWave = () => {
      if (!pelagicPlaying || reduceMotion) return;
      pelagicTick += 0.06;
      drawPelagicBars();
      pelagicRaf = requestAnimationFrame(animateWave);
    };
    playToggle.addEventListener('click', () => {
      pelagicPlaying = !pelagicPlaying;
      playToggle.setAttribute('aria-pressed', pelagicPlaying ? 'true' : 'false');
      const label = document.getElementById('pelagic-play-label');
      const status = document.getElementById('frost-status');
      if (label) label.textContent = pelagicPlaying ? 'Jeda Rekaman' : 'Putar Hidrofon';
      if (status) {
        status.textContent = pelagicPlaying
          ? `Memutar ${pelagicClipTitle} — saluran aktif (-24 dB ambien).`
          : `Dijeda · ${pelagicClipTitle}.`;
      }
      if (pelagicRaf) cancelAnimationFrame(pelagicRaf);
      if (pelagicPlaying && !reduceMotion) pelagicRaf = requestAnimationFrame(animateWave);
    });
  }

  const chBtn = document.getElementById('pelagic-channel-btn');
  if (chBtn) {
    const chModes = ['Stereo L+R', 'Hidrofon Kiri', 'Hidrofon Kanan'];
    let chIdx = 0;
    chBtn.addEventListener('click', () => {
      chIdx = (chIdx + 1) % chModes.length;
      chBtn.textContent = chModes[chIdx];
      showPelagicToast(`Saluran monitor diubah ke ${chModes[chIdx]}.`);
    });
  }

  const pelagicDialog = document.getElementById('pelagic-log-dialog');
  const openPelagicLog = document.getElementById('pelagic-open-log');
  const closePelagicLog = document.getElementById('pelagic-log-close');
  const okPelagicLog = document.getElementById('pelagic-log-ok');
  if (pelagicDialog && openPelagicLog) {
    openPelagicLog.addEventListener('click', () => pelagicDialog.showModal());
    if (closePelagicLog) closePelagicLog.addEventListener('click', () => pelagicDialog.close());
    if (okPelagicLog) okPelagicLog.addEventListener('click', () => pelagicDialog.close());
    pelagicDialog.addEventListener('click', (ev) => {
      if (ev.target === pelagicDialog) pelagicDialog.close();
    });
  }

  const dispatchForm = document.getElementById('ekspedisi');
  if (dispatchForm) {
    dispatchForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = document.getElementById('pelagic-email');
      const msg = document.getElementById('pelagic-dispatch-msg');
      if (!email || !msg) return;
      const val = email.value.trim();
      if (!val || !val.includes('@')) {
        msg.style.color = '#E9C46A';
        msg.textContent = 'Masukkan alamat email aktif untuk menerima berkas WAV bulanan.';
        email.focus();
        return;
      }
      msg.style.color = '#5EEAD4';
      msg.textContent = `Buletin arsip akustik didaftarkan untuk ${val}.`;
      showPelagicToast(`Langganan arsip WAV aktif untuk ${val}.`);
      email.value = '';
    });
  }

  // Subtle cursor-tracked specular reflection on aluminum/carbon Bento tiles
  if (!reduceMotion) {
    document.querySelectorAll('.tk-tile-chalk, .tk-tile-carbon').forEach((tile) => {
      tile.addEventListener('pointermove', (ev) => {
        const rect = tile.getBoundingClientRect();
        tile.style.setProperty('--mx', `${Math.round(ev.clientX - rect.left)}px`);
        tile.style.setProperty('--my', `${Math.round(ev.clientY - rect.top)}px`);
      });
    });
  }

  const macroCard = document.querySelector('.tk-tile-macro');
  const finishLabel = document.getElementById('tk-finish-label');
  document.querySelectorAll('[data-finish]').forEach((swatch) => {
    swatch.addEventListener('click', () => {
      document.querySelectorAll('[data-finish]').forEach((s) => s.setAttribute('aria-pressed', 'false'));
      swatch.setAttribute('aria-pressed', 'true');
      if (macroCard) macroCard.setAttribute('data-tone', swatch.getAttribute('data-tone') || 'silver');
      if (finishLabel) finishLabel.textContent = swatch.getAttribute('data-finish') || 'Perak Anodized Natural';
    });
  });

  const tareBtn = document.getElementById('tk-tare-btn');
  const pourBtn = document.getElementById('tk-pour-btn');
  const liveWeight = document.getElementById('tk-live-weight');
  const liveTime = document.getElementById('tk-live-time');
  const liveFlow = document.getElementById('tk-live-flow');
  const pourBar = document.getElementById('tk-pour-bar');
  const pourHint = document.getElementById('tk-pour-target-hint');
  const vernierNeedle = document.getElementById('tk-vernier-needle');
  const hwLed = document.querySelector('.tk-hw-led');
  let doseGrams = 18;
  let ratioFactor = 15;
  let currentGrams = 18.5;
  let pourRaf = null;

  const syncPourProgress = () => {
    const targetMl = doseGrams * ratioFactor;
    const pct = Math.min(100, Math.round((currentGrams / targetMl) * 100));
    if (pourBar) pourBar.style.width = `${pct}%`;
    if (pourHint) pourHint.textContent = `${currentGrams.toFixed(1)} / ${targetMl} ml`;
    if (hwLed) hwLed.classList.toggle('is-zero', currentGrams <= 0.05);
    if (vernierNeedle) {
      const shift = Math.round(((currentGrams % 100) / 100) * 64 - 16);
      vernierNeedle.style.transform = `translateX(${shift}px)`;
    }
  };

  const animateReadoutTo = (targetGrams, targetTime, targetFlow) => {
    if (pourRaf) cancelAnimationFrame(pourRaf);
    if (reduceMotion || !liveWeight) {
      currentGrams = targetGrams;
      if (liveWeight) liveWeight.textContent = targetGrams.toFixed(1);
      if (liveTime) liveTime.textContent = targetTime;
      if (liveFlow) liveFlow.textContent = targetFlow;
      syncPourProgress();
      return;
    }
    const startGrams = currentGrams;
    const startTime = performance.now();
    const duration = 380;
    if (liveTime) liveTime.textContent = targetTime;
    if (liveFlow) liveFlow.textContent = targetFlow;
    const step = (now) => {
      const t = Math.min(1, (now - startTime) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      currentGrams = startGrams + (targetGrams - startGrams) * eased;
      liveWeight.textContent = currentGrams.toFixed(1);
      syncPourProgress();
      if (t < 1) pourRaf = requestAnimationFrame(step);
    };
    pourRaf = requestAnimationFrame(step);
  };

  if (tareBtn && liveWeight && liveTime) {
    tareBtn.addEventListener('click', () => {
      animateReadoutTo(0.0, '00:00', '0.0');
    });
  }
  if (pourBtn && liveWeight && liveTime) {
    const stages = [
      [45.0, '00:35', '3.8'],
      [152.4, '01:22', '5.1'],
      [270.0, '02:30', '2.4'],
      [18.5, '00:28', '4.2'],
    ];
    let stageIdx = 0;
    pourBtn.addEventListener('click', () => {
      const [w, t, f] = stages[stageIdx % stages.length];
      animateReadoutTo(w, t, f);
      stageIdx += 1;
    });
  }

  const doseValEl = document.getElementById('tk-dose-val');
  const waterValEl = document.getElementById('tk-water-val');
  const syncRecipe = () => {
    if (doseValEl) doseValEl.textContent = `${doseGrams} g`;
    if (waterValEl) waterValEl.textContent = `${doseGrams * ratioFactor} ml`;
    syncPourProgress();
  };

  const minusBtn = document.getElementById('tk-dose-minus');
  const plusBtn = document.getElementById('tk-dose-plus');
  if (minusBtn) {
    minusBtn.addEventListener('click', () => {
      doseGrams = Math.max(10, doseGrams - 1);
      syncRecipe();
    });
  }
  if (plusBtn) {
    plusBtn.addEventListener('click', () => {
      doseGrams = Math.min(36, doseGrams + 1);
      syncRecipe();
    });
  }
  document.querySelectorAll('[data-tk-ratio]').forEach((tab) => {
    tab.addEventListener('click', () => {
      document.querySelectorAll('[data-tk-ratio]').forEach((other) => other.setAttribute('aria-pressed', 'false'));
      tab.setAttribute('aria-pressed', 'true');
      ratioFactor = parseInt(tab.getAttribute('data-tk-ratio') || '15', 10);
      syncRecipe();
    });
  });

  // Takar 01: Toast helper
  const toastEl = document.getElementById('tk-toast');
  const toastText = document.getElementById('tk-toast-text');
  const toastUndo = document.getElementById('tk-toast-undo');
  const toastClose = document.getElementById('tk-toast-close');
  let lastUndoAction = null;
  const showTkToast = (msg, undoLabel = 'Batalkan', onUndo = null) => {
    if (!toastEl || !toastText) return;
    toastText.textContent = msg;
    if (toastUndo) {
      toastUndo.textContent = undoLabel;
      toastUndo.hidden = !onUndo && undoLabel === '';
    }
    lastUndoAction = onUndo;
    toastEl.hidden = false;
  };
  if (toastClose && toastEl) {
    toastClose.addEventListener('click', () => { toastEl.hidden = true; });
  }
  if (toastUndo && toastEl) {
    toastUndo.addEventListener('click', () => {
      if (typeof lastUndoAction === 'function') lastUndoAction();
      toastEl.hidden = true;
    });
  }

  // Takar 01: Batch Log Search, Filter & Skeleton Toggle
  const batchSearch = document.getElementById('tk-batch-search');
  const batchTbody = document.getElementById('tk-batch-tbody');
  const batchEmpty = document.getElementById('tk-table-empty');
  let activeFilter = 'all';
  const filterBatches = () => {
    if (!batchTbody) return;
    const query = (batchSearch ? batchSearch.value : '').trim().toLowerCase();
    let visibleCount = 0;
    batchTbody.querySelectorAll('tr').forEach((row) => {
      const status = row.getAttribute('data-status') || '';
      const hay = row.getAttribute('data-search') || '';
      const matchesFilter = activeFilter === 'all' || status === activeFilter;
      const matchesQuery = !query || hay.includes(query);
      const show = matchesFilter && matchesQuery;
      row.hidden = !show;
      if (show) visibleCount += 1;
    });
    if (batchEmpty) batchEmpty.hidden = visibleCount > 0;
  };
  if (batchSearch) batchSearch.addEventListener('input', filterBatches);
  document.querySelectorAll('[data-batch-filter]').forEach((chip) => {
    chip.addEventListener('click', () => {
      document.querySelectorAll('[data-batch-filter]').forEach((c) => c.setAttribute('aria-pressed', 'false'));
      chip.setAttribute('aria-pressed', 'true');
      activeFilter = chip.getAttribute('data-batch-filter') || 'all';
      filterBatches();
    });
  });

  const skelBtn = document.getElementById('tk-skeleton-toggle');
  const skelBox = document.getElementById('tk-table-skeleton');
  const tableWrap = document.getElementById('tk-table-wrap');
  if (skelBtn && skelBox && tableWrap) {
    skelBtn.addEventListener('click', () => {
      const loading = !skelBox.hidden;
      skelBox.hidden = loading;
      tableWrap.hidden = !loading;
      skelBtn.textContent = loading ? 'Muat Ulang' : 'Tampilkan Data';
    });
  }

  document.querySelectorAll('[data-toast-msg]').forEach((btn) => {
    btn.addEventListener('click', () => {
      showTkToast(
        btn.getAttribute('data-toast-msg') || 'Tindakan dicatat.',
        btn.getAttribute('data-undo-label') || 'Batalkan',
        () => showTkToast('Tindakan dibatalkan.', 'Tutup')
      );
    });
  });

  // Takar 01: Custom Popover Select
  document.querySelectorAll('[data-tk-select]').forEach((wrap) => {
    const trigger = wrap.querySelector('.tk-select-trigger');
    const valueEl = wrap.querySelector('#tk-variant-value');
    const menu = wrap.querySelector('.tk-select-menu');
    if (!trigger || !menu || !valueEl) return;
    const closeMenu = () => {
      menu.hidden = true;
      trigger.setAttribute('aria-expanded', 'false');
    };
    trigger.addEventListener('click', () => {
      const open = menu.hidden;
      menu.hidden = !open;
      trigger.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    menu.querySelectorAll('.tk-select-option').forEach((opt) => {
      const choose = () => {
        menu.querySelectorAll('.tk-select-option').forEach((o) => o.setAttribute('aria-selected', 'false'));
        opt.setAttribute('aria-selected', 'true');
        valueEl.textContent = opt.getAttribute('data-value') || opt.textContent;
        closeMenu();
        trigger.focus();
      };
      opt.addEventListener('click', choose);
      opt.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); choose(); }
        if (ev.key === 'Escape') { closeMenu(); trigger.focus(); }
      });
    });
    document.addEventListener('click', (ev) => {
      if (!wrap.contains(ev.target)) closeMenu();
    });
  });

  // Takar 01: Tactile Switches
  document.querySelectorAll('.tk-switch').forEach((sw) => {
    sw.addEventListener('click', () => {
      const checked = sw.getAttribute('aria-checked') === 'true';
      sw.setAttribute('aria-checked', checked ? 'false' : 'true');
    });
  });

  // Takar 01: Order Form Inline Validation
  const tkForm = document.getElementById('tk-order-form');
  if (tkForm) {
    tkForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = document.getElementById('tk-buyer-email');
      const err = document.getElementById('tk-email-err');
      const variant = document.getElementById('tk-variant-value');
      if (!email || !err) return;
      const val = email.value.trim();
      if (!val || !val.includes('@')) {
        err.textContent = 'Masukkan alamat email aktif agar nomor antrean dapat dikirim.';
        err.hidden = false;
        email.focus();
        return;
      }
      err.hidden = true;
      err.textContent = '';
      showTkToast(
        `Antrean Batch 04 (${variant ? variant.textContent : 'Perak'}) dicatat untuk ${val}.`,
        'Batalkan',
        () => showTkToast('Reservasi antrean Batch 04 dibatalkan.', 'Tutup')
      );
      email.value = '';
    });
  }

  // Takar 01: Native Warranty Modal
  const dialog = document.getElementById('tk-warranty-dialog');
  const openDialog = document.getElementById('tk-open-warranty');
  const closeDialog = document.getElementById('tk-close-warranty');
  const confirmDialog = document.getElementById('tk-confirm-warranty');
  if (dialog && openDialog) {
    openDialog.addEventListener('click', () => dialog.showModal());
    if (closeDialog) closeDialog.addEventListener('click', () => dialog.close());
    if (confirmDialog) confirmDialog.addEventListener('click', () => dialog.close());
    dialog.addEventListener('click', (ev) => {
      if (ev.target === dialog) dialog.close();
    });
  }

  document.querySelectorAll('[data-demo-feedback]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const targetId = btn.getAttribute('data-demo-feedback');
      const el = document.getElementById(targetId);
      if (el) {
        el.textContent = btn.getAttribute('data-msg') || 'Tindakan tercatat.';
      }
    });
  });

  // Kunsthalle 04 (Swiss Grid): Grid overlay, plates, type specimen, schedule, dialog & RSVP
  const swissToast = document.getElementById('swiss-toast');
  const swissToastText = document.getElementById('swiss-toast-text');
  const swissToastClose = document.getElementById('swiss-toast-close');
  const showSwissToast = (msg) => {
    if (!swissToast || !swissToastText) return;
    swissToastText.textContent = msg;
    swissToast.hidden = false;
  };
  if (swissToastClose && swissToast) {
    swissToastClose.addEventListener('click', () => { swissToast.hidden = true; });
  }

  const gridToggle = document.getElementById('swiss-grid-toggle');
  const gridOverlay = document.getElementById('swiss-grid-overlay');
  if (gridToggle && gridOverlay) {
    gridToggle.addEventListener('click', () => {
      const active = gridToggle.getAttribute('aria-pressed') === 'true';
      gridToggle.setAttribute('aria-pressed', active ? 'false' : 'true');
      gridOverlay.hidden = active;
    });
  }

  const plateImg = document.getElementById('swiss-plate-img');
  const plateAlt = document.getElementById('swiss-plate-alt');
  const plateCode = document.getElementById('swiss-plate-code');
  const plateTitle = document.getElementById('swiss-plate-title');
  const plateDim = document.getElementById('swiss-plate-dim');
  const renderSwissPlateSvg = (svgEl, shapes) => {
    const ns = 'http://www.w3.org/2000/svg';
    svgEl.replaceChildren();
    shapes.forEach(([tag, attrs]) => {
      const el = document.createElementNS(ns, tag);
      Object.entries(attrs).forEach(([k, v]) => el.setAttribute(k, String(v)));
      svgEl.appendChild(el);
    });
  };
  const swissPlates = {
    '01': {
      code: 'PLAT 01 / DIN A3',
      title: 'FIG. 01 — STUDI PROPORSI MODULAR 1:1.414',
      dim: '420 × 594 MM',
      shapes: null,
    },
    '02': {
      code: 'PLAT 02 / RASIO PHI',
      title: 'FIG. 02 — PEMBAGIAN EMAS FIBONACCI 1:1.618',
      dim: '340 × 550 MM',
      shapes: [
        ['rect', { width: 640, height: 480, fill: '#E5E0D4' }],
        ['rect', { x: 32, y: 32, width: 576, height: 416, fill: '#EFECE4', stroke: '#141311', 'stroke-width': 2 }],
        ['line', { x1: 388, y1: 32, x2: 388, y2: 448, stroke: '#141311', 'stroke-width': 2 }],
        ['line', { x1: 388, y1: 252, x2: 608, y2: 252, stroke: '#141311', 'stroke-width': 1.5 }],
        ['line', { x1: 472, y1: 252, x2: 472, y2: 448, stroke: '#141311', 'stroke-width': 1.5 }],
        ['rect', { x: 32, y: 32, width: 356, height: 416, fill: '#141311' }],
        ['circle', { cx: 210, cy: 240, r: 132, fill: '#EFECE4' }],
        ['circle', { cx: 210, cy: 240, r: 64, fill: '#C83222' }],
        ['rect', { x: 388, y: 32, width: 220, height: 220, fill: '#C83222' }],
        ['path', { d: 'M 388 252 A 220 220 0 0 0 608 32 L 388 32 Z', fill: '#141311', 'fill-opacity': 0.22 }],
        ['rect', { x: 496, y: 280, width: 84, height: 140, fill: '#141311' }],
      ],
    },
    '03': {
      code: 'PLAT 03 / KUARTO 1974',
      title: 'FIG. 03 — MODUL RAMBU STASIUN KERETA 3:4',
      dim: '300 × 400 MM',
      shapes: [
        ['rect', { width: 640, height: 480, fill: '#E5E0D4' }],
        ['rect', { x: 32, y: 32, width: 576, height: 416, fill: '#EFECE4', stroke: '#141311', 'stroke-width': 2 }],
        ['line', { x1: 176, y1: 32, x2: 176, y2: 448, stroke: '#141311', 'stroke-width': 1.5 }],
        ['line', { x1: 320, y1: 32, x2: 320, y2: 448, stroke: '#141311', 'stroke-width': 1.5 }],
        ['line', { x1: 464, y1: 32, x2: 464, y2: 448, stroke: '#141311', 'stroke-width': 1.5 }],
        ['line', { x1: 32, y1: 170, x2: 608, y2: 170, stroke: '#141311', 'stroke-width': 1.5 }],
        ['line', { x1: 32, y1: 310, x2: 608, y2: 310, stroke: '#141311', 'stroke-width': 1.5 }],
        ['rect', { x: 32, y: 32, width: 288, height: 138, fill: '#141311' }],
        ['circle', { cx: 104, cy: 101, r: 34, fill: '#C83222' }],
        ['rect', { x: 320, y: 170, width: 144, height: 140, fill: '#C83222' }],
        ['path', { d: 'M 492 240 L 580 240 M 548 208 L 580 240 L 548 272', stroke: '#141311', 'stroke-width': 14, fill: 'none' }],
        ['rect', { x: 68, y: 346, width: 216, height: 22, fill: '#141311' }],
        ['rect', { x: 68, y: 382, width: 140, height: 22, fill: '#C83222' }],
      ],
    },
  };
  document.querySelectorAll('[data-swiss-plate]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = btn.getAttribute('data-swiss-plate') || '01';
      const spec = swissPlates[id];
      if (!spec) return;
      document.querySelectorAll('[data-swiss-plate]').forEach((b) => {
        b.setAttribute('aria-pressed', b.getAttribute('data-swiss-plate') === id ? 'true' : 'false');
      });
      if (plateCode) plateCode.textContent = spec.code;
      if (plateTitle) plateTitle.textContent = spec.title;
      if (plateDim) plateDim.textContent = spec.dim;
      if (plateImg && plateAlt) {
        if (spec.shapes) {
          renderSwissPlateSvg(plateAlt, spec.shapes);
          plateImg.hidden = true;
          plateAlt.hidden = false;
        } else {
          plateAlt.hidden = true;
          plateImg.hidden = false;
        }
      }
    });
  });

  const swissDownloadBtn = document.getElementById('swiss-download-btn');
  if (swissDownloadBtn) {
    swissDownloadBtn.addEventListener('click', () => {
      showSwissToast('Lembar jadwal pameran Kunsthalle 04 (PDF A3) siap diunduh.');
    });
  }

  const swissPresets = {
    arsitektur62: {
      source: 'ARSIP BANDUNG · NO. 14 / 1962',
      ratio: 'SKALA 1:1.414 · BASELINE 8 PX',
      h1: 'RUANG & STRUKTUR',
      h1Meta: 'Syne 800 · -0.035em',
      h2: 'Keseimbangan kolom asimetris pada kertas HVS 90gsm',
      h2Meta: 'IBM Plex Sans 700 · -0.02em',
      body: 'Garis pemisah 1px menggantikan kotak bayangan agar pembaca langsung membedakan tajuk kuratorial dan jadwal terstruktur.',
      bodyMeta: 'IBM Plex Sans 400 · 48ch',
      idx: 'FIG. 14 — CETAK OFFSET DUA TINTA (HITAM CARBON + MERAH VERMILION)',
      idxMeta: 'IBM Plex Mono 700 · +0.12em',
    },
    stasiun74: {
      source: 'ARSIP PJKA JAKARTA · EDISI 1974',
      ratio: 'SKALA 1:1.333 · MODUL 12 KOLOM',
      h1: 'PERON JALUR 04',
      h1Meta: 'Syne 800 · -0.03em',
      h2: 'Keterbacaan jarak 18 meter dengan kontras enamel hitam-krem',
      h2Meta: 'IBM Plex Sans 700 · -0.015em',
      body: 'Angka tabular menjaga kolom jadwal keberangkatan tetap lurus vertikal saat nomor peron dan jam berubah.',
      bodyMeta: 'IBM Plex Sans 400 · 46ch',
      idx: 'PLAT 08 — STANDAR RAMBU STASIUN LINTAS JAWA (1974)',
      idxMeta: 'IBM Plex Mono 700 · +0.12em',
    },
    poster81: {
      source: 'TRIENALE GRAFIKA · KATALOG 1981',
      ratio: 'SKALA 1:1.618 · RASIO EMAS',
      h1: 'BENTUK TANPA BIAS',
      h1Meta: 'Syne 800 · -0.04em',
      h2: 'Kontras judul raksasa dan catatan kaki monospasi presisi',
      h2Meta: 'IBM Plex Sans 700 · -0.02em',
      body: 'Ruang kosong di sisi kiri bertindak sebagai penyeimbang optik terhadap kepadatan indeks dan blok tinta vermilion.',
      bodyMeta: 'IBM Plex Sans 400 · 50ch',
      idx: 'KAT. 22 — POSTER PAMERAN CETAK SARING 60 × 90 CM',
      idxMeta: 'IBM Plex Mono 700 · +0.12em',
    },
  };
  document.querySelectorAll('[data-swiss-preset]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const key = btn.getAttribute('data-swiss-preset');
      const data = swissPresets[key];
      if (!data) return;
      document.querySelectorAll('[data-swiss-preset]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      const map = {
        'swiss-spec-source': data.source,
        'swiss-spec-ratio': data.ratio,
        'swiss-spec-h1': data.h1,
        'swiss-spec-h1-meta': data.h1Meta,
        'swiss-spec-h2': data.h2,
        'swiss-spec-h2-meta': data.h2Meta,
        'swiss-spec-body': data.body,
        'swiss-spec-body-meta': data.bodyMeta,
        'swiss-spec-idx': data.idx,
        'swiss-spec-idx-meta': data.idxMeta,
      };
      Object.entries(map).forEach(([id, text]) => {
        const el = document.getElementById(id);
        if (el) el.textContent = text;
      });
    });
  });

  const swissSearch = document.getElementById('swiss-schedule-search');
  const swissRows = document.querySelectorAll('#swiss-schedule-list .schedule-row');
  const swissCount = document.getElementById('swiss-session-count');
  const swissEmpty = document.getElementById('swiss-schedule-empty');
  let swissFilter = 'all';
  const filterSwissSchedule = () => {
    if (!swissRows.length) return;
    const q = (swissSearch ? swissSearch.value : '').trim().toLowerCase();
    let visible = 0;
    swissRows.forEach((row) => {
      const type = row.getAttribute('data-type') || '';
      const hay = row.getAttribute('data-search') || '';
      const show = (swissFilter === 'all' || type === swissFilter) && (!q || hay.includes(q));
      row.hidden = !show;
      if (show) visible += 1;
    });
    if (swissCount) swissCount.textContent = `0${visible} SESI TERJADWAL`;
    if (swissEmpty) swissEmpty.hidden = visible > 0;
  };
  if (swissSearch) swissSearch.addEventListener('input', filterSwissSchedule);
  document.querySelectorAll('[data-swiss-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-swiss-filter]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      swissFilter = btn.getAttribute('data-swiss-filter') || 'all';
      filterSwissSchedule();
    });
  });

  const swissSessionValue = document.getElementById('swiss-session-value');
  const setSwissSelectedSession = (label) => {
    if (!swissSessionValue) return;
    swissSessionValue.textContent = label;
    document.querySelectorAll('.swiss-select-option').forEach((opt) => {
      opt.setAttribute('aria-selected', opt.getAttribute('data-value') === label ? 'true' : 'false');
    });
  };
  document.querySelectorAll('[data-swiss-select]').forEach((wrap) => {
    const trigger = wrap.querySelector('.swiss-select-trigger');
    const menu = wrap.querySelector('.swiss-select-menu');
    if (!trigger || !menu) return;
    const closeMenu = () => {
      menu.hidden = true;
      trigger.setAttribute('aria-expanded', 'false');
    };
    trigger.addEventListener('click', () => {
      const open = menu.hidden;
      menu.hidden = !open;
      trigger.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    menu.querySelectorAll('.swiss-select-option').forEach((opt) => {
      const choose = () => {
        setSwissSelectedSession(opt.getAttribute('data-value') || opt.textContent);
        closeMenu();
        trigger.focus();
      };
      opt.addEventListener('click', choose);
      opt.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); choose(); }
        if (ev.key === 'Escape') { closeMenu(); trigger.focus(); }
      });
    });
    document.addEventListener('click', (ev) => {
      if (!wrap.contains(ev.target)) closeMenu();
    });
  });

  document.querySelectorAll('[data-swiss-reserve]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const session = btn.getAttribute('data-swiss-reserve') || '01 · Kuliah Pembuka (14 Des)';
      setSwissSelectedSession(session);
      const rsvpSection = document.getElementById('rsvp');
      const emailInput = document.getElementById('swiss-email');
      if (rsvpSection) rsvpSection.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth' });
      if (emailInput) emailInput.focus({ preventScroll: true });
      showSwissToast(`Sesi dipilih: ${session}. Lengkapi email untuk konfirmasi.`);
    });
  });

  const swissDialog = document.getElementById('swiss-detail-dialog');
  const swissDialogClose = document.getElementById('swiss-dialog-close');
  const swissDialogReserve = document.getElementById('swiss-dialog-reserve');
  const swissDetails = {
    '01': {
      code: 'SESI 01 · KULIAH PEMBUKA',
      title: 'Anatomi Majalah Arsitektur 1962',
      body: 'Kurator Hendra Wijaya membedah arsip asli majalah teknik dan arsitektur cetakan Bandung–Surabaya 1958–1966, termasuk rasio margin DIN dan sistem cetak dua pelat.',
      when: '14 DES · 10:00 WIB',
      where: 'Auditorium Sayap Timur',
      reserve: '01 · Kuliah Pembuka (14 Des)',
    },
    '02': {
      code: 'SESI 02 · LOKAKARYA PRAKTIK',
      title: 'Menurunkan Proporsi Buku ke Layar Kecil',
      body: 'Sari Puspita memandu peserta menerjemahkan grid cetak 12 kolom ke tata letak web responsif menggunakan aturan garis 1px dan skala tipografi modular tanpa kotak kartu.',
      when: '16 DES · 13:30 WIB',
      where: 'Studio Cetak Lt. 2',
      reserve: '02 · Lokakarya Proporsi (16 Des)',
    },
    '03': {
      code: 'SESI 03 · TUR ARSIP',
      title: 'Sistem Rambu Stasiun Kereta 1974',
      body: 'Tur terpandu meninjau sketsa huruf piksel mekanis, papan enamel penunjuk arah peron, dan manual standar rambu transportasi umum dekade 1970-an.',
      when: '21 DES · 16:00 WIB',
      where: 'Galeri Utara',
      reserve: '03 · Tur Arsip Stasiun (21 Des)',
    },
    '04': {
      code: 'SESI 04 · KLINIK TATA LETAK',
      title: 'Grid Asimetris & Cetak Dua Tinta',
      body: 'Sesi kritik portofolio dan penyusunan lipatan katalog A3 berpasangan warna Carbon + Vermilion dengan toleransi potong cetak studio.',
      when: '27 DES · 14:00 WIB',
      where: 'Ruang Arsip Selatan',
      reserve: '04 · Klinik Grid A3 (27 Des)',
    },
  };
  let activeDialogSession = '01 · Kuliah Pembuka (14 Des)';
  document.querySelectorAll('[data-swiss-detail]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const id = btn.getAttribute('data-swiss-detail');
      const d = swissDetails[id];
      if (!d || !swissDialog) return;
      activeDialogSession = d.reserve;
      const codeEl = document.getElementById('swiss-dialog-code');
      const titleEl = document.getElementById('swiss-dialog-title');
      const bodyEl = document.getElementById('swiss-dialog-body');
      const whenEl = document.getElementById('swiss-dialog-when');
      const whereEl = document.getElementById('swiss-dialog-where');
      if (codeEl) codeEl.textContent = d.code;
      if (titleEl) titleEl.textContent = d.title;
      if (bodyEl) bodyEl.textContent = d.body;
      if (whenEl) whenEl.textContent = d.when;
      if (whereEl) whereEl.textContent = d.where;
      swissDialog.showModal();
    });
  });
  if (swissDialogClose && swissDialog) {
    swissDialogClose.addEventListener('click', () => swissDialog.close());
    swissDialog.addEventListener('click', (ev) => {
      if (ev.target === swissDialog) swissDialog.close();
    });
  }
  if (swissDialogReserve && swissDialog) {
    swissDialogReserve.addEventListener('click', () => {
      setSwissSelectedSession(activeDialogSession);
      swissDialog.close();
      const emailInput = document.getElementById('swiss-email');
      if (emailInput) emailInput.focus();
      showSwissToast(`Sesi dipilih: ${activeDialogSession}.`);
    });
  }

  let swissSeats = 1;
  const seatCountEl = document.getElementById('swiss-seat-count');
  const seatMinus = document.getElementById('swiss-seat-minus');
  const seatPlus = document.getElementById('swiss-seat-plus');
  const syncSwissSeats = () => {
    if (seatCountEl) seatCountEl.textContent = `${swissSeats} Kursi`;
  };
  if (seatMinus) seatMinus.addEventListener('click', () => { swissSeats = Math.max(1, swissSeats - 1); syncSwissSeats(); });
  if (seatPlus) seatPlus.addEventListener('click', () => { swissSeats = Math.min(4, swissSeats + 1); syncSwissSeats(); });

  const swissForm = document.getElementById('swiss-rsvp-form');
  if (swissForm) {
    swissForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const input = document.getElementById('swiss-email');
      const out = document.getElementById('swiss-rsvp-status');
      if (!input || !out) return;
      const val = input.value.trim();
      if (!val || !val.includes('@')) {
        out.textContent = 'Masukkan alamat email aktif agar kartu undangan dapat dikirim.';
        out.style.color = '#C83222';
        input.focus();
        return;
      }
      const sessionName = swissSessionValue ? swissSessionValue.textContent : '01 · Kuliah Pembuka';
      out.style.color = '#141311';
      out.textContent = `${swissSeats} kursi tercatat (${sessionName}) untuk ${val}.`;
      showSwissToast(`RSVP dikonfirmasi (${swissSeats} kursi · ${sessionName}).`);
      input.value = '';
    });
  }

  // Riso/Kiln 09 (Neo-Brutalism): Drum switcher, estimator, catalog filter, dialog, select & toast
  const nbToast = document.getElementById('nb-toast');
  const nbToastText = document.getElementById('nb-toast-text');
  const nbToastUndo = document.getElementById('nb-toast-undo');
  const nbToastClose = document.getElementById('nb-toast-close');
  let nbUndoAction = null;
  const showNbToast = (msg, undoLabel = '', onUndo = null) => {
    if (!nbToast || !nbToastText) return;
    nbToastText.textContent = msg;
    if (nbToastUndo) {
      nbToastUndo.textContent = undoLabel || 'Batalkan';
      nbToastUndo.hidden = !onUndo;
    }
    nbUndoAction = onUndo;
    nbToast.hidden = false;
  };
  if (nbToastClose && nbToast) {
    nbToastClose.addEventListener('click', () => { nbToast.hidden = true; });
  }
  if (nbToastUndo && nbToast) {
    nbToastUndo.addEventListener('click', () => {
      if (typeof nbUndoAction === 'function') nbUndoAction();
      nbToast.hidden = true;
    });
  }

  const risoSvg = document.getElementById('nb-riso-svg');
  const drumCaption = document.getElementById('nb-drum-caption');
  const drumCaptions = {
    both: 'PLAT #09 / OVERPRINT 2-DRUM (REGISTRASI 0 MM)',
    cobalt: 'DRUM A AKTIF / TINTA KOBALT BIRU (PASS 1)',
    vermilion: 'DRUM B AKTIF / TINTA VERMILION ROSE (PASS 2)',
    offset: 'SIMULASI GESER +3 MM / EFEK MISPRINT RISOGRAPH',
  };
  document.querySelectorAll('[data-nb-drum]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const mode = btn.getAttribute('data-nb-drum') || 'both';
      document.querySelectorAll('[data-nb-drum]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      if (risoSvg) risoSvg.setAttribute('data-drum', mode);
      if (drumCaption) drumCaption.textContent = drumCaptions[mode] || drumCaptions.both;
    });
  });

  const nbArchiveDialog = document.getElementById('nb-archive-dialog');
  const nbOpenArchive = document.getElementById('nb-open-archive');
  const nbCloseArchive = document.getElementById('nb-dialog-close');
  const nbOkArchive = document.getElementById('nb-dialog-ok');
  if (nbArchiveDialog && nbOpenArchive) {
    nbOpenArchive.addEventListener('click', () => nbArchiveDialog.showModal());
    if (nbCloseArchive) nbCloseArchive.addEventListener('click', () => nbArchiveDialog.close());
    if (nbOkArchive) nbOkArchive.addEventListener('click', () => nbArchiveDialog.close());
    nbArchiveDialog.addEventListener('click', (ev) => {
      if (ev.target === nbArchiveDialog) nbArchiveDialog.close();
    });
  }

  // Riso Print Cost Estimator
  let nbPaperPrice = 4200;
  let nbInkCost = 220000;
  let nbDrums = 2;
  let nbQty = 100;
  const nbQtyVal = document.getElementById('nb-qty-val');
  const nbEstTotal = document.getElementById('nb-est-total');
  const nbEstUnit = document.getElementById('nb-est-unit');
  const nbEstTime = document.getElementById('nb-est-time');
  const formatIdr = (num) => `Rp ${Math.round(num).toLocaleString('id-ID')}`;
  const syncRisoEstimate = () => {
    const total = nbInkCost + nbQty * nbPaperPrice;
    const perUnit = total / nbQty;
    if (nbQtyVal) nbQtyVal.textContent = `${nbQty} eks`;
    if (nbEstTotal) nbEstTotal.textContent = formatIdr(total);
    if (nbEstUnit) nbEstUnit.textContent = `${formatIdr(perUnit)} / eks`;
    if (nbEstTime) nbEstTime.textContent = `${nbDrums === 1 ? 1 : nbDrums} Hari Kerja`;
  };
  document.querySelectorAll('[data-nb-paper]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-nb-paper]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      nbPaperPrice = parseInt(btn.getAttribute('data-paper-price') || '4200', 10);
      syncRisoEstimate();
    });
  });
  document.querySelectorAll('[data-nb-ink]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-nb-ink]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      nbDrums = parseInt(btn.getAttribute('data-nb-ink') || '2', 10);
      nbInkCost = parseInt(btn.getAttribute('data-ink-cost') || '220000', 10);
      syncRisoEstimate();
    });
  });
  const nbQtyMinus = document.getElementById('nb-qty-minus');
  const nbQtyPlus = document.getElementById('nb-qty-plus');
  if (nbQtyMinus) nbQtyMinus.addEventListener('click', () => { nbQty = Math.max(50, nbQty - 25); syncRisoEstimate(); });
  if (nbQtyPlus) nbQtyPlus.addEventListener('click', () => { nbQty = Math.min(300, nbQty + 25); syncRisoEstimate(); });
  const nbQuoteBtn = document.getElementById('nb-quote-btn');
  if (nbQuoteBtn) {
    nbQuoteBtn.addEventListener('click', () => {
      const total = nbEstTotal ? nbEstTotal.textContent : 'Rp 640.000';
      showNbToast(`Estimasi ${nbQty} eks (${nbDrums} drum) = ${total} disalin.`);
    });
  }

  // Riso Catalog Search & Filter
  const nbSearch = document.getElementById('nb-catalog-search');
  const nbRows = document.querySelectorAll('#nb-catalog-list .nb-issue-row');
  const nbEmpty = document.getElementById('nb-catalog-empty');
  let nbFilter = 'all';
  const filterNbCatalog = () => {
    if (!nbRows.length) return;
    const q = (nbSearch ? nbSearch.value : '').trim().toLowerCase();
    let visible = 0;
    nbRows.forEach((row) => {
      const st = row.getAttribute('data-status') || '';
      const hay = row.getAttribute('data-search') || '';
      const show = (nbFilter === 'all' || st === nbFilter) && (!q || hay.includes(q));
      row.hidden = !show;
      if (show) visible += 1;
    });
    if (nbEmpty) nbEmpty.hidden = visible > 0;
  };
  if (nbSearch) nbSearch.addEventListener('input', filterNbCatalog);
  document.querySelectorAll('[data-nb-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-nb-filter]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      nbFilter = btn.getAttribute('data-nb-filter') || 'all';
      filterNbCatalog();
    });
  });

  // Package Select & Reservation Form
  const nbPackValue = document.getElementById('nb-pack-value');
  const setNbPack = (label) => {
    if (!nbPackValue) return;
    nbPackValue.textContent = label;
    document.querySelectorAll('.nb-select-option').forEach((opt) => {
      opt.setAttribute('aria-selected', opt.getAttribute('data-value') === label ? 'true' : 'false');
    });
  };
  document.querySelectorAll('[data-nb-select]').forEach((wrap) => {
    const trigger = wrap.querySelector('.nb-select-trigger');
    const menu = wrap.querySelector('.nb-select-menu');
    if (!trigger || !menu) return;
    const closeMenu = () => {
      menu.hidden = true;
      trigger.setAttribute('aria-expanded', 'false');
    };
    trigger.addEventListener('click', () => {
      const open = menu.hidden;
      menu.hidden = !open;
      trigger.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    menu.querySelectorAll('.nb-select-option').forEach((opt) => {
      const choose = () => {
        setNbPack(opt.getAttribute('data-value') || opt.textContent);
        closeMenu();
        trigger.focus();
      };
      opt.addEventListener('click', choose);
      opt.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); choose(); }
        if (ev.key === 'Escape') { closeMenu(); trigger.focus(); }
      });
    });
    document.addEventListener('click', (ev) => {
      if (!wrap.contains(ev.target)) closeMenu();
    });
  });

  document.querySelectorAll('[data-nb-pick]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const pack = btn.getAttribute('data-nb-pick') || 'Zine #09 Saja — Rp 185.000';
      setNbPack(pack);
      const sec = document.getElementById('reservasi');
      const email = document.getElementById('nb-email');
      if (sec) sec.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth' });
      if (email) email.focus({ preventScroll: true });
      showNbToast(`Paket dipilih: ${pack}.`);
    });
  });

  document.querySelectorAll('[data-nb-toast]').forEach((btn) => {
    btn.addEventListener('click', () => {
      showNbToast(btn.getAttribute('data-nb-toast') || 'Tersedia di studio Kemang Selatan.');
    });
  });

  let nbRemaining = 27;
  const nbStockVal = document.getElementById('nb-stock-val');
  const nbHeaderPill = document.querySelector('.nb-header-pill');
  const syncNbStock = () => {
    if (nbStockVal) nbStockVal.textContent = `${nbRemaining} / 120 eksemplar`;
    if (nbHeaderPill) nbHeaderPill.textContent = `RAK #09 · SISA ${nbRemaining}`;
  };

  const risoForm = document.getElementById('riso-order-form');
  if (risoForm) {
    risoForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const input = document.getElementById('nb-email');
      const out = document.getElementById('nb-status');
      if (!input || !out) return;
      const val = input.value.trim();
      if (!val || !val.includes('@')) {
        out.style.color = '#E11D48';
        out.textContent = 'Isi alamat email aktif sebelum mencatat reservasi cetakan.';
        input.focus();
        return;
      }
      const packName = nbPackValue ? nbPackValue.textContent : 'Zine #09';
      nbRemaining = Math.max(1, nbRemaining - 1);
      syncNbStock();
      out.style.color = '#121212';
      out.textContent = `Nomor seri ditahan (${packName}) untuk ${val} — ambil di Kemang Selatan.`;
      showNbToast(`Nomor seri #09 dicatat untuk ${val}.`, 'Batalkan', () => {
        nbRemaining = Math.min(27, nbRemaining + 1);
        syncNbStock();
        out.textContent = 'Reservasi nomor seri #09 dibatalkan.';
      });
      input.value = '';
    });
  }

  // Karsa Horologi (Dark Luxury / Chiaroscuro): Spotlight, dial editions, lume, tourbillon & salon
  const luxExhibition = document.getElementById('kaliber');
  const luxDialStage = document.querySelector('.lux-dial-stage');
  if (luxDialStage && !reduceMotion) {
    luxDialStage.addEventListener('pointermove', (ev) => {
      const rect = luxDialStage.getBoundingClientRect();
      luxDialStage.style.setProperty('--lx', `${Math.round(ev.clientX - rect.left)}px`);
      luxDialStage.style.setProperty('--ly', `${Math.round(ev.clientY - rect.top)}px`);
    });
  }

  const luxToast = document.getElementById('lux-toast');
  const luxToastText = document.getElementById('lux-toast-text');
  const luxToastClose = document.getElementById('lux-toast-close');
  const showLuxToast = (msg) => {
    if (!luxToast || !luxToastText) return;
    luxToastText.textContent = msg;
    luxToast.hidden = false;
  };
  if (luxToastClose && luxToast) {
    luxToastClose.addEventListener('click', () => { luxToast.hidden = true; });
  }

  const luxPlateLabel = document.getElementById('lux-plate-label');
  const luxPlateDims = document.getElementById('lux-plate-dims');
  const luxPlateCaption = document.getElementById('lux-plate-caption-text');
  const luxEditions = {
    bronze: {
      label: 'PLAT I · TOURBILLON PERUNGGU TEROKSIDASI',
      dims: 'Ø 38.5 MM · CADANGAN DAYA 72 JAM',
      caption: 'Jarum menit baja panggang api & jembatan tourbillon tunggal',
    },
    slate: {
      label: 'PLAT II · ENAMEL BATU TULIS BANDUNG',
      dims: 'Ø 37.0 MM · SEKRUP BIRU PANAS',
      caption: 'Lempeng enamel bakar suhu 820°C dengan indeks perunggu terukir',
    },
    ivory: {
      label: 'PLAT III · PERAK GADING SEKTOR',
      dims: 'Ø 38.5 MM · GUILLOCHÉ TANGAN',
      caption: 'Permukaan perak buram disikat melingkar dengan jarum karbon hitam',
    },
  };
  document.querySelectorAll('[data-lux-edition]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const ed = btn.getAttribute('data-lux-edition') || 'bronze';
      const info = luxEditions[ed];
      if (!info) return;
      document.querySelectorAll('[data-lux-edition]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      if (luxExhibition) luxExhibition.setAttribute('data-edition', ed);
      if (luxPlateLabel) luxPlateLabel.textContent = info.label;
      if (luxPlateDims) luxPlateDims.textContent = info.dims;
      if (luxPlateCaption) luxPlateCaption.textContent = info.caption;
    });
  });

  const lumeToggle = document.getElementById('lux-lume-toggle');
  if (lumeToggle && luxExhibition) {
    lumeToggle.addEventListener('click', () => {
      const night = lumeToggle.getAttribute('aria-pressed') === 'true';
      lumeToggle.setAttribute('aria-pressed', night ? 'false' : 'true');
      luxExhibition.setAttribute('data-lume', night ? 'day' : 'night');
      lumeToggle.textContent = night ? 'Mode Pendar Malam' : 'Mode Cahaya Atelier';
    });
  }

  const cageToggle = document.getElementById('lux-cage-toggle');
  const cageEl = document.getElementById('lux-tourbillon-cage');
  if (cageToggle && cageEl) {
    if (reduceMotion) {
      cageToggle.setAttribute('aria-pressed', 'false');
      cageToggle.textContent = 'Putar Tourbillon';
      cageEl.classList.add('is-paused');
    }
    cageToggle.addEventListener('click', () => {
      const active = cageToggle.getAttribute('aria-pressed') === 'true';
      cageToggle.setAttribute('aria-pressed', active ? 'false' : 'true');
      cageEl.classList.toggle('is-paused', active);
      cageToggle.textContent = active ? 'Putar Tourbillon' : 'Jeda Tourbillon';
    });
  }

  document.querySelectorAll('[data-lux-filter]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const filter = btn.getAttribute('data-lux-filter') || 'all';
      document.querySelectorAll('[data-lux-filter]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      document.querySelectorAll('#lux-lot-list .lot-row').forEach((row) => {
        const st = row.getAttribute('data-lot-status') || 'open';
        row.hidden = !(filter === 'all' || st === filter);
      });
    });
  });

  const luxLotValue = document.getElementById('lux-lot-value');
  const setLuxLot = (val) => {
    if (!luxLotValue) return;
    luxLotValue.textContent = val;
    document.querySelectorAll('.lux-select-option').forEach((opt) => {
      opt.setAttribute('aria-selected', opt.getAttribute('data-value') === val ? 'true' : 'false');
    });
  };
  document.querySelectorAll('[data-lux-select]').forEach((wrap) => {
    const trigger = wrap.querySelector('.lux-select-trigger');
    const menu = wrap.querySelector('.lux-select-menu');
    if (!trigger || !menu) return;
    const closeMenu = () => {
      menu.hidden = true;
      trigger.setAttribute('aria-expanded', 'false');
    };
    trigger.addEventListener('click', () => {
      const open = menu.hidden;
      menu.hidden = !open;
      trigger.setAttribute('aria-expanded', open ? 'true' : 'false');
    });
    menu.querySelectorAll('.lux-select-option').forEach((opt) => {
      const choose = () => {
        setLuxLot(opt.getAttribute('data-value') || opt.textContent);
        closeMenu();
        trigger.focus();
      };
      opt.addEventListener('click', choose);
      opt.addEventListener('keydown', (ev) => {
        if (ev.key === 'Enter' || ev.key === ' ') { ev.preventDefault(); choose(); }
        if (ev.key === 'Escape') { closeMenu(); trigger.focus(); }
      });
    });
    document.addEventListener('click', (ev) => {
      if (!wrap.contains(ev.target)) closeMenu();
    });
  });

  document.querySelectorAll('[data-lux-select-lot]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const lot = btn.getAttribute('data-lux-select-lot') || 'KH-04 Slate & Perunggu Mentah (Lot 04/18)';
      setLuxLot(lot);
      const sec = document.getElementById('salon');
      const email = document.getElementById('lux-email');
      if (sec) sec.scrollIntoView({ behavior: reduceMotion ? 'auto' : 'smooth' });
      if (email) email.focus({ preventScroll: true });
      showLuxToast(`Seri dipilih: ${lot}.`);
    });
  });

  const luxDossierDialog = document.getElementById('lux-dossier-dialog');
  const luxDossierClose = document.getElementById('lux-dossier-close');
  const luxDossierChoose = document.getElementById('lux-dossier-choose');
  const luxDossiers = {
    kh04: {
      kicker: 'DOSSIER TEKNIS · LOT 04 / 18',
      title: 'KH-04 Slate & Perunggu Mentah',
      body: 'Kaliber pemutar manual in-house dengan sangkar tourbillon satu menit dan jembatan perunggu teroksidasi alami.',
      size: '38.5 × 9.8 mm',
      caseMat: 'Titanium Kelas 5 + Bezel Perunggu',
      price: 'Rp 148.000.000',
      lotVal: 'KH-04 Slate & Perunggu Mentah (Lot 04/18)',
    },
    kh05: {
      kicker: 'DOSSIER TEKNIS · LOT 11 / 18',
      title: 'KH-05 Enamel Batu Tulis Bandung',
      body: 'Lempeng dial enamel grand feu berwarna batu tulis gelap, dipadukan sekrup baja biru hasil pembakaran api langsung.',
      size: '37.0 × 9.4 mm',
      caseMat: 'Baja 316L Poles Tangan',
      price: 'Rp 136.000.000',
      lotVal: 'KH-05 Enamel Batu Tulis (Lot 11/18)',
    },
    kh06: {
      kicker: 'DOSSIER TEKNIS · LOT 15 / 18',
      title: 'KH-06 Perak Gading Sektor',
      body: 'Dial sektor klasik berbahan perak murni 925 dengan ukiran guilloché mesin engkol manual.',
      size: '38.5 × 9.6 mm',
      caseMat: 'Titanium Kelas 5 Sikat Satin',
      price: 'Rp 142.000.000',
      lotVal: 'KH-06 Perak Gading Sektor (Lot 15/18)',
    },
    kh01: {
      kicker: 'DOSSIER ARSIP · PROTOTIPE 2023',
      title: 'KH-01 Prototipe Atelier 2023',
      body: 'Unit percobaan pertama bengkel Dago Atas; tidak dialokasikan untuk penjualan dan tersimpan permanen di lemari arsip.',
      size: '39.0 × 10.2 mm',
      caseMat: 'Baja Tempa Awal',
      price: 'Koleksi Arsip',
      lotVal: null,
    },
  };
  let activeDossierLot = null;
  document.querySelectorAll('[data-lux-inspect]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const d = luxDossiers[btn.getAttribute('data-lux-inspect')];
      if (!d || !luxDossierDialog) return;
      activeDossierLot = d.lotVal;
      const setTxt = (id, t) => { const el = document.getElementById(id); if (el) el.textContent = t; };
      setTxt('lux-dossier-kicker', d.kicker);
      setTxt('lux-dossier-title', d.title);
      setTxt('lux-dossier-body', d.body);
      setTxt('lux-dossier-size', d.size);
      setTxt('lux-dossier-case', d.caseMat);
      setTxt('lux-dossier-price', d.price);
      if (luxDossierChoose) luxDossierChoose.hidden = !d.lotVal;
      luxDossierDialog.showModal();
    });
  });
  if (luxDossierClose && luxDossierDialog) {
    luxDossierClose.addEventListener('click', () => luxDossierDialog.close());
    luxDossierDialog.addEventListener('click', (ev) => {
      if (ev.target === luxDossierDialog) luxDossierDialog.close();
    });
  }
  if (luxDossierChoose && luxDossierDialog) {
    luxDossierChoose.addEventListener('click', () => {
      if (activeDossierLot) setLuxLot(activeDossierLot);
      luxDossierDialog.close();
      const email = document.getElementById('lux-email');
      if (email) email.focus();
    });
  }

  let luxDay = 'Selasa–Kamis';
  document.querySelectorAll('[data-lux-day]').forEach((btn) => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-lux-day]').forEach((b) => b.setAttribute('aria-pressed', 'false'));
      btn.setAttribute('aria-pressed', 'true');
      luxDay = btn.getAttribute('data-lux-day') || 'Selasa–Kamis';
    });
  });

  const luxSalonForm = document.getElementById('lux-salon-form');
  if (luxSalonForm) {
    luxSalonForm.addEventListener('submit', (e) => {
      e.preventDefault();
      const email = document.getElementById('lux-email');
      const note = document.getElementById('lux-note');
      if (!email || !note) return;
      const val = email.value.trim();
      if (!val || !val.includes('@')) {
        note.style.color = '#D69B66';
        note.textContent = 'Mohon masukkan alamat email aktif agar kurator dapat mengirim jadwal privat.';
        email.focus();
        return;
      }
      const lot = luxLotValue ? luxLotValue.textContent : 'KH-04';
      note.style.color = '#B87D4B';
      note.textContent = `Permintaan kunjungan (${lot} · ${luxDay}) dicatat untuk ${val}.`;
      showLuxToast(`Jadwal kurator (${luxDay}) dikirim ke ${val}.`);
      email.value = '';
    });
  }
});
