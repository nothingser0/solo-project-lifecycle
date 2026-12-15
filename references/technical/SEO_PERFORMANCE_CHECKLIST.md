# SEO, Metadata & Web Performance Checklist

> **Purpose**: Pre-launch SEO, social sharing, and Core Web Vitals verification for public-facing web/SaaS apps (**M07 / M10**).

---

## 1. Metadata & Crawling

- [ ] Unique `<title>` (`50–60` chars) and `<meta name="description">` (`120–155` chars) per public route.
- [ ] Canonical `<link rel="canonical" href="...">` set on public pages to prevent duplicate-content indexing.
- [ ] OpenGraph (`og:title`, `og:description`, `og:image` 1200×630, `og:url`) and Twitter Card tags verified.
- [ ] `robots.txt` and `sitemap.xml` present; private app/admin routes (`/dashboard/*`, `/api/*`) marked `noindex` or disallowed.
- [ ] Single `<h1>` per page with logical `h1 -> h2 -> h3` heading hierarchy.

## 2. Core Web Vitals & Asset Discipline

- [ ] **LCP < 2.5s**: Hero image preloaded or `fetchpriority="high"`, never lazy-loaded (`loading="eager"`).
- [ ] **CLS < 0.1**: Explicit `width` and `height` (or `aspect-ratio`) on all images, embeds, and skeletons.
- [ ] **INP < 200ms**: Heavy charts/editors code-split or dynamically imported; no blocking main-thread loops on input.
- [ ] **Fonts**: Self-hosted or `display=swap` with fallback metrics; max 2 font families loaded.
- [ ] **Images**: WebP/AVIF served with responsive `srcset`; zero raw >500KB PNGs or base64 blobs in HTML/DB.
