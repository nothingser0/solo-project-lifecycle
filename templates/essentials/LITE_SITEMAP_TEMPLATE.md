# SITEMAP.md — Small Path (LITE)

> Target: ≥1000B. One page covering Makro (routes, shell, access), Meso (navigation, overlays, transitions), and Mikro (URL params, title, states) for a 3–5 feature MVP.
> ⛔ Produce only AFTER Step 0.5: a human-supplied reference exists in `docs/design/inspiration/`.

## Screen inventory (Makro)

| Screen ID | Route | Feature ID | Shell | Page Title (`<title>`) | Purpose | States needed |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| SCR-001 | `/` | F-01 | `SHELL-MIN-LAND` | `[Product] — [Tagline]` | [landing / entry] | Default |
| SCR-002 | `/login` | F-01 | `SHELL-AUTH` | `Sign In — [Product]` | Authentication | Default, Error |
| SCR-003 | [primary data screen] | F-02 | `SHELL-APP` | `[Core View] — [Product]` | [core workflow] | 5-state (Default, Loading, Empty, Error, Success) — see DESIGN_SPEC |

*Rule: 5-state matrix applies to primary screens only (1–3 screens, SCR-003+). Secondary screens need Default state only. Non-authenticated users visiting protected routes redirect to `/login?redirect=<path>`.*

## Navigation & Overlays (Meso)

- **Desktop (`>=768px`)**: [sidebar / topbar] with [items + active link indicator]
- **Mobile (`<768px`)**: [bottom nav (<=5 slots) / hamburger drawer] with [items]
- **Sub-views / Overlays (Modal, Drawer, Tab)**: [e.g. Create/Edit Drawer or Delete ConfirmDialog on `SCR-003`; list "none" if all actions use dedicated routes]

## Screen details (Meso & Mikro)

### SCR-003 — [primary screen]
- **Entry points**: [links/redirects from, e.g. `/login` success redirect]
- **Primary action**: [the one job of this screen]
- **Exit / Next route**: [where submit/cancel/row-click navigates or opens]
- **URL / query params**: [e.g. `?q=&status=&page=1` or "none"]
- **Data shown**: [fields/list/table summary]
- **Empty state**: [message + CTA]
- **Error state**: [message + retry]
