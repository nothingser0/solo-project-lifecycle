# Color Palette Atlas (WCAG-Verified Semantic Tokens)

> **Purpose**: Curated, contrast-verified light & dark color systems per product domain. Eliminates generic AI-slop purple/indigo defaults and guarantees WCAG 2.1 AA (`>= 4.5:1` body text, `>= 3:1` UI controls/large text).
> **Usage**: Load only during **M04 · UI/UX & Prototyping** when locking `DESIGN.md` tokens.

---

## 1. Anti-Slop Color Rules

1. **Never use pure `#000000` or `#FFFFFF` everywhere**: anchor light surfaces on warm/cool off-whites (`#FAF9F6`, `#F8FAFC`) and dark surfaces on deep slate/charcoal (`#0B0F17`, `#111318`).
2. **Maximum 1 primary brand accent + 1 neutral scale + semantic status tokens** (`success`, `warning`, `danger`).
3. **Verify button text contrast**: bright accents like `#10B981` or `#F59E0B` fail AA with white text (`#FFFFFF`) — pair them with dark ink (`#052E16` / `#1C1917`).
4. **Never use unverified `text-slate-400` or `text-gray-300` for body/label text on white** (contrast ~2.5:1 — fails AA). Use `#475569` (7.0:1) or `#64748B` (4.7:1) minimum.

---

## 2. Domain Color Palettes (Light + Dark Pairs)

### 2.1 Fintech & Payment Systems (Trust Navy + Emerald)
- **Use for**: Billing, invoicing, accounting, QRIS/Midtrans dashboards, banking tools.
- **Light**: `--bg: #F8FAFC` · `--surface: #FFFFFF` · `--border: #E2E8F0` · `--text: #0F172A` (17.4:1) · `--text-muted: #475569` (7.2:1) · `--accent: #0F4C81` (`--accent-fg: #FFFFFF`, 8.7:1) · `--success: #047857` · `--warning: #B45309` · `--danger: #B91C1C`
- **Dark**: `--bg: #090E1A` · `--surface: #111827` · `--border: #1F2937` · `--text: #F1F5F9` (16.5:1) · `--text-muted: #94A3B8` (6.8:1) · `--accent: #38BDF8` (`--accent-fg: #082F49`, 9.4:1)

### 2.2 B2B SaaS & Operations (Graphite + Cobalt)
- **Use for**: CRM, ERP, project management, internal admin portals.
- **Light**: `--bg: #F9FAFB` · `--surface: #FFFFFF` · `--border: #E5E7EB` · `--text: #111827` (16.8:1) · `--text-muted: #4B5563` (7.1:1) · `--accent: #1D4ED8` (`--accent-fg: #FFFFFF`, 6.7:1) · `--success: #15803D` · `--warning: #A16207` · `--danger: #DC2626`
- **Dark**: `--bg: #0C0F14` · `--surface: #151A23` · `--border: #262E3D` · `--text: #F3F4F6` (16.2:1) · `--text-muted: #9CA3AF` (7.0:1) · `--accent: #60A5FA` (`--accent-fg: #0B192C`, 8.1:1)

### 2.3 Healthcare & Clinical (Calm Teal + Warm Stone)
- **Use for**: Clinics, EMR, telemedicine, patient portals, pharmacy.
- **Light**: `--bg: #FAF9F7` · `--surface: #FFFFFF` · `--border: #E7E5E4` · `--text: #1C1917` (16.6:1) · `--text-muted: #57534E` (7.0:1) · `--accent: #0F766E` (`--accent-fg: #FFFFFF`, 5.4:1) · `--success: #15803D` · `--warning: #B45309` · `--danger: #BE123C`
- **Dark**: `--bg: #0B1212` · `--surface: #131D1D` · `--border: #233333` · `--text: #F5F5F4` (16.4:1) · `--text-muted: #A8A29E` (7.2:1) · `--accent: #2DD4BF` (`--accent-fg: #042F2E`, 10.6:1)

### 2.4 E-Commerce & Fashion Retail (Warm Ivory + Espresso / Terracotta)
- **Use for**: Storefronts, fashion, F&B, lifestyle D2C brands.
- **Light**: `--bg: #FBF8F3` · `--surface: #FFFFFF` · `--border: #E8E0D5` · `--text: #1F1A17` (16.2:1) · `--text-muted: #5E534B` (6.8:1) · `--accent: #9A3412` (`--accent-fg: #FFFFFF`, 7.5:1) · `--success: #166534` · `--warning: #B45309` · `--danger: #B91C1C`
- **Dark**: `--bg: #14110F` · `--surface: #1E1916` · `--border: #332B26` · `--text: #FAF5F0` (16.0:1) · `--text-muted: #B8ABA0` (7.1:1) · `--accent: #FB923C` (`--accent-fg: #2A1205`, 8.2:1)

### 2.5 Developer Tools & Observability (Obsidian + Cyan/Amber)
- **Use for**: API dashboards, CLI portals, log viewers, analytics.
- **Light**: `--bg: #F4F4F5` · `--surface: #FFFFFF` · `--border: #E4E4E7` · `--text: #09090B` (18.9:1) · `--text-muted: #52525B` (7.2:1) · `--accent: #0369A1` (`--accent-fg: #FFFFFF`, 5.9:1)
- **Dark**: `--bg: #09090B` · `--surface: #121215` · `--border: #27272A` · `--text: #FAFAFA` (18.8:1) · `--text-muted: #A1A1AA` (7.6:1) · `--accent: #22D3EE` (`--accent-fg: #083344`, 10.8:1)

### 2.6 POS, Logistics & Warehouse (High-Contrast Daylight)
- **Use for**: Retail cashier, inventory scanners, fleet tracking (must be legible under glare).
- **Light**: `--bg: #FFFFFF` · `--surface: #F1F5F9` · `--border: #CBD5E1` · `--text: #020617` (19.9:1) · `--text-muted: #334155` (10.3:1) · `--accent: #1E40AF` (`--accent-fg: #FFFFFF`, 8.9:1) · `--success: #166534` · `--warning: #92400E` · `--danger: #991B1B`
- **Dark**: `--bg: #020617` · `--surface: #0F172A` · `--border: #334155` · `--text: #F8FAFC` (18.5:1) · `--text-muted: #CBD5E1` (11.5:1) · `--accent: #FACC15` (`--accent-fg: #1E293B`, 11.9:1)

### 2.7 Education & LMS (Warm Paper + Forest Green)
- **Use for**: Courses, student portals, reading-heavy platforms.
- **Light**: `--bg: #FAF8F5` · `--surface: #FFFFFF` · `--border: #E5E0D8` · `--text: #1A201D` (16.4:1) · `--text-muted: #4D5952` (6.9:1) · `--accent: #166534` (`--accent-fg: #FFFFFF`, 6.8:1)
- **Dark**: `--bg: #0E1310` · `--surface: #161E1A` · `--border: #28362F` · `--text: #F2F5F3` (16.3:1) · `--text-muted: #9EB0A6` (7.4:1) · `--accent: #4ADE80` (`--accent-fg: #052E16`, 10.7:1)

### 2.8 Editorial, Legal & Consulting (Ink + Burgundy)
- **Use for**: Law firms, agency proposals, documentation, B2B consulting.
- **Light**: `--bg: #FCFBF9` · `--surface: #FFFFFF` · `--border: #E6E2DC` · `--text: #18181B` (17.2:1) · `--text-muted: #52525B` (7.5:1) · `--accent: #881337` (`--accent-fg: #FFFFFF`, 8.9:1)
- **Dark**: `--bg: #111012` · `--surface: #1A181C` · `--border: #2F2B33` · `--text: #F5F4F6` (16.7:1) · `--text-muted: #A9A4B0` (7.3:1) · `--accent: #FB7185` (`--accent-fg: #3B0714`, 7.1:1)

---

## 3. Drop-In CSS Variable Template (`DESIGN.md` Ready)

```css
:root {
  --bg: #F8FAFC;
  --surface: #FFFFFF;
  --border: #E2E8F0;
  --text: #0F172A;
  --text-muted: #475569;
  --accent: #0F4C81;
  --accent-fg: #FFFFFF;
  --success: #047857;
  --warning: #B45309;
  --danger: #B91C1C;
  --focus-ring: 0 0 0 3px rgba(15, 76, 129, 0.35);
}

[data-theme="dark"] {
  --bg: #090E1A;
  --surface: #111827;
  --border: #1F2937;
  --text: #F1F5F9;
  --text-muted: #94A3B8;
  --accent: #38BDF8;
  --accent-fg: #082F49;
  --success: #34D399;
  --warning: #FBBF24;
  --danger: #F87171;
  --focus-ring: 0 0 0 3px rgba(56, 189, 248, 0.35);
}
```
