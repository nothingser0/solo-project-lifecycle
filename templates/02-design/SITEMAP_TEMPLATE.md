# Sitemap & Navigation Structure

> **Purpose**: Define the complete Information Architecture across **Makro** (surfaces, roles, shells, RBAC), **Meso** (per-role navigation, screen anatomy, user journeys, modals/drawers/tabs), and **Mikro** (URL/query states, trigger-to-target links, page `<title>` & breadcrumbs).

**Project**: [Project Name]  
**Date**: [YYYY-MM-DD]  
**Author**: [Your Name]  
**Scope Reference**: `docs/pm/SCOPE_STATEMENT.md` (P0/P1 Features, RBAC & User Stories)  
**Tenant Architecture**: [Single-Tenant / Multi-Tenant / Hybrid]

---

## 1. Sitemap Overview (Makro · Meso · Mikro Architecture)

Total pages: [X screens/routes]  
Estimated implementation: [X days/weeks]  
Navigation depth: [X levels (keep ≤3 levels)]  
- **Code-First Prototype Entry**: `docs/design/components/index.html` (showcase) · `docs/design/screens/` (interactive HTML screens; low-fi wireframes are prohibited in M04)
- **3-Layer IA Coverage Contract**:
  - **Makro**: System surfaces, per-role route inventory (`SCR-PUB-*`, `SCR-USR-*`, `SCR-STF-*`, `SCR-MGR-*`, `SCR-ADM-*`), Layout Shell assignment (`SHELL-*`), RBAC matrix & boundaries, redirects, legal/token & error routes.
  - **Meso**: Per-role Desktop + Mobile (`<768px`) navigation menus, minimum section anatomy per page (§1.1), screen-to-screen user journeys, and non-URL sub-views (**Modals, Drawers, Tabs** in §9.1).
  - **Mikro**: Dynamic params, URL query-state contracts (`?tab=`, `?status=`, `?page=`, `?modal=`, `?redirect=`), trigger-to-target interactions (§11), unique page `<title>`, and breadcrumb labels.
- **Information Architecture (IA) Hierarchy Diagram**:

```mermaid
graph TD
    Root[Root Application Shell] --> Public[Public & Legal Routes - SHELL-MKT / SHELL-MIN-LAND]
    Root --> Auth[Auth & Token Shell - SHELL-AUTH]
    Root --> App[Protected App / Dashboard - SHELL-APP / SHELL-OPS]

    Public --> Home["/ (Landing Page - SCR-PUB-01)"]
    Public --> Pricing["/pricing (SCR-PUB-03)"]

    Auth --> Login["/login (SCR-PUB-08)"]

    App --> Member["/dashboard (Member - SCR-USR-01)"]
    App --> Staff["/ops/workspace (Staff - SCR-STF-01)"]
    App --> Manager["/manager/dashboard (Manager - SCR-MGR-01)"]
    App --> Admin["/admin/overview (Admin - SCR-ADM-01)"]
```

## 1.1 Page Content Anatomy & Minimum Section Standards

> **MANDATE: Anti-Stub Content**:
> AI Agent sering menghasilkan halaman yang "hanya 1 card pendek" atau landing page tanpa isi konkret. Setiap halaman yang didefinisikan dalam sitemap WAJIB merinci komponen konten minimal di bawah ini agar spesifikasi UI tidak menjadi stub/kopong:
>
> 1. **Public Landing (`/`)**: Wajib minimal 6 seksi konten nyata (The 6-Section Mandate):
>    - *Hero Section* (Heading berbobot, sub-headline nilai produk, primary CTA, badge pembuktian, dan frame mockup visual preview UI nyata).
>    - *Product UI Mockup / Live Preview Frame* (Tangkapan layar antarmuka aplikasi atau frame interaktif asli, bukan cuma kartu teks).
>    - *Problem & Solution Showcase* (3 kartu titik nyeri pengguna lama vs solusi otomatis software modern).
>    - *Feature Deep-Dives* (Minimal 3 blok demonstrasi fitur unggulan dengan ilustrasi alur kerja konkret).
>    - *Interactive Value / Calculator / Comparison* (Kalkulator estimasi penghematan waktu/biaya atau matriks komparasi fitur).
>    - *FAQ & Closing CTA* (Akordeon 4–6 tanya jawab umum seputar privasi & cara kerja + tombol aksi penutup).
> 2. **Authentication & Token Screens (`/login`, `/register`, `/verify-email`, `/invite/:token`)**:
>    - *Form Autentikasi Nyata* (Wajib memanggil API/action login asli; dilarang membungkus tombol submit dalam tag `<Link href="/dashboard">` tanpa verifikasi kredensial).
>    - *Remember Me* (Checkbox "Ingat Saya" untuk persistensi sesi).
>    - *Forgot Password* (Link alur pemulihan kata sandi).
>    - *Validation Alert* (Kotak peringatan pesan error jika email/password salah atau kosong, plus state token kedaluwarsa/invalid).
> 3. **Dashboard Utuh (`/dashboard`)**: Dilarang hanya menampilkan salam *"Selamat Datang"*. Wajib memuat:
>    - *Stat KPI Cards* (Minimal 3–4 metrik utama dengan perbandingan tren +/-%).
>    - *Gantt / Timeline Calendar / Schedule Matrix* (Jadwal horizontal tanggal/reservasi jika domain memiliki jadwal/kalender per referensi visual).
>    - *Primary Action Bar* (Tombol jalan pintas transaksi/pembuatan data baru).
>    - *Recent Activity / Transaction Feed* (Tabel/daftar 5–10 transaksi mutasi terakhir dengan status badge).
>    - *Action Drawer / Alert Feed* (Panel aksi cepat yang dapat dibuka-tutup / collapsible).
> 4. **Halaman Daftar Entitas (`/[resource]`)**: Wajib memuat:
>    - *Toolbar*: Input pencarian live (debounce 300ms) + filter status kustom popover + tombol tambah data.
>    - *Data Grid / Table*: Kolom data terstruktur + status badge + menu aksi baris (Lihat, Edit, Arsipkan); reflow ke stacked cards pada `<640px`.
>    - *Pagination & Summary*: Info *"Menampilkan X dari Y data"* + kontrol paginasi.
> 5. **Halaman Detail Entitas (`/[resource]/:id`)**: Wajib memuat:
>    - *Header Summary*: ID entitas, tanggal dibuat, status badge, action bar (Ubah, Cetak, Hapus).
>    - *Field Grouping*: Informasi data dibagi ke 2–3 kartu bertema (Informasi Utama, Detail Finansial/Operasional).
>    - *Audit History Timeline*: Riwayat perubahan data (siapa yang mengubah, kapan, dan status perubahan).
>
> **MANDATE: Zero Stub Pages Tolerance**: Membuat halaman dengan hanya tag `<h1>` dan deskripsi singkat 1 paragraf (`< 15` baris / `< 400` bytes) tanpa tabel atau form adalah pelanggaran kualitas fatal yang langsung menggagalkan Gate M06!

---

## 2. Public Marketing, Legal & Public-Token Routes

*Every route across §2–§6 binds its `Screen ID` (`SCR-*`), `Feature ID` (`F-*`), `Shell ID` (`SHELL-*`), breadcrumb hierarchy, and unique `<title>`.*

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/` | Landing Page — value prop, 6-section preview, CTA | `SCR-PUB-01` | F-01 | `SHELL-MKT` / `SHELL-MIN-LAND` | Home | `[Product] — [Tagline]` | P0 |
| `/about` | About — company background & trust cues | `SCR-PUB-02` | F-01 | `SHELL-MKT` | Home > About | `About — [Product]` | P2 |
| `/pricing` | Pricing — plans, comparison & FAQ | `SCR-PUB-03` | F-01 | `SHELL-MKT` | Home > Pricing | `Pricing — [Product]` | P0 |
| `/features` | Features — interactive workflow deep-dive | `SCR-PUB-04` | F-01 | `SHELL-MKT` | Home > Features | `Features — [Product]` | P1 |
| `/contact` | Contact — inquiry form & support channel | `SCR-PUB-05` | F-01 | `SHELL-MKT` | Home > Contact | `Contact — [Product]` | P2 |
| `/privacy` | Legal — privacy policy & UU PDP disclosure | `SCR-PUB-06` | F-01 | `SHELL-MKT` | Home > Privacy Policy | `Privacy Policy — [Product]` | P1 |
| `/terms` | Legal — terms of service & SLA summary | `SCR-PUB-07` | F-01 | `SHELL-MKT` | Home > Terms | `Terms of Service — [Product]` | P1 |

---

## 2.1 Auth & Token Handshake Routes (Standalone Minimalist — ZERO Marketing Navbar & Footer)

> **SECURITY RULE: Distraction-Free Auth**: Auth & token pages MUST NOT render the public marketing header, navigation links, or standard site footer. Render only a centered card with a minimal back-link and logo to maximize conversion and prevent auth drop-off.

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/login` | Login — email/password authentication + remember me | `SCR-PUB-08` | F-01 | `SHELL-AUTH` | None (Standalone) | `Sign In — [Product]` | P0 |
| `/register` | Sign Up — account registration & validation | `SCR-PUB-09` | F-01 | `SHELL-AUTH` | None (Standalone) | `Create Account — [Product]` | P0 |
| `/forgot-password` | Password Reset — request reset email/link | `SCR-PUB-10` | F-01 | `SHELL-AUTH` | Sign In > Reset | `Reset Password — [Product]` | P1 |
| `/verify-email` | Email Verification — token validation handshake | `SCR-PUB-11` | F-01 | `SHELL-AUTH` | None (Standalone) | `Verify Email — [Product]` | P1 |
| `/invite/:token` | Invite Accept — accept team/tenant invitation (optional if multi-user) | `SCR-PUB-12` | F-01 | `SHELL-AUTH` | None (Standalone) | `Accept Invitation — [Product]` | P1 |

---

## 3. Authenticated Routes - Member / Customer / Client Role

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/dashboard` | Member Dashboard — KPIs, recent activity, quick actions | `SCR-USR-01` | F-02 | `SHELL-APP` | Dashboard | `Dashboard — [Product]` | P0 |
| `/profile` | Profile — self profile, password & 2FA | `SCR-USR-02` | F-07 | `SHELL-APP` | Dashboard > Profile | `My Profile — [Product]` | P1 |
| `/[resource]` | My Resources — live search, filters, table/card grid | `SCR-USR-03` | F-03 | `SHELL-APP` | Dashboard > [Resources] | `[Resources] — [Product]` | P0 |
| `/[resource]/new` | Create Resource — validated creation form | `SCR-USR-04` | F-03 | `SHELL-APP` | [Resources] > New | `New [Resource] — [Product]` | P0 |
| `/[resource]/:id` | Resource Detail — summary, tabs, audit timeline | `SCR-USR-05` | F-03 | `SHELL-APP` | [Resources] > #[id] | `[Resource] Details — [Product]` | P0 |
| `/[resource]/:id/edit` | Edit Resource — pre-populated edit + conflict check | `SCR-USR-06` | F-03 | `SHELL-APP` | [Resources] > #[id] > Edit | `Edit [Resource] — [Product]` | P0 |
| `/billing` | Billing & Subscription — invoices, payment methods | `SCR-USR-07` | F-06 | `SHELL-APP` | Dashboard > Billing | `Billing — [Product]` | P1 |
| `/notifications` | Notifications — in-app alerts & reminders | `SCR-USR-08` | F-07 | `SHELL-APP` | Dashboard > Notifications | `Notifications — [Product]` | P2 |

---

## 4. Authenticated Routes - Staff / Operator / Cashier Role

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/ops/workspace` | Operator Terminal / POS — high-frequency daily execution | `SCR-STF-01` | F-04 | `SHELL-OPS` | Operations Workspace | `Workspace — [Product]` | P0 |
| `/ops/queue` | Operations Queue — pending jobs, tickets, checkout queue | `SCR-STF-02` | F-04 | `SHELL-APP` | Workspace > Queue | `Operations Queue — [Product]` | P0 |
| `/ops/transactions` | Shift Transactions — current shift entries (margin hidden) | `SCR-STF-03` | F-04 | `SHELL-APP` | Workspace > Transactions | `Shift Transactions — [Product]` | P1 |
| `/ops/stock-opname` | Blind Stock Opname — physical count without book totals | `SCR-STF-04` | F-04 | `SHELL-APP` | Workspace > Stock Opname | `Stock Opname — [Product]` | P1 |

---

## 5. Authenticated Routes - Manager / Supervisor Role

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/manager/dashboard` | Branch/Team Dashboard — shift aggregation & team KPIs | `SCR-MGR-01` | F-05 | `SHELL-APP` | Manager Dashboard | `Manager Overview — [Product]` | P0 |
| `/manager/approvals` | Approval Center — discount overrides, voids, leave requests | `SCR-MGR-02` | F-05 | `SHELL-APP` | Manager > Approvals | `Approval Center — [Product]` | P0 |
| `/manager/inventory` | Inventory Control — stock adjustments & supplier POs | `SCR-MGR-03` | F-05 | `SHELL-APP` | Manager > Inventory | `Inventory Control — [Product]` | P1 |
| `/manager/reports` | Operational Reports — shift reconciliation & discrepancies | `SCR-MGR-04` | F-06 | `SHELL-APP` | Manager > Reports | `Operational Reports — [Product]` | P1 |

---

## 6. Authenticated Routes - Admin / Owner / Superadmin Role

| Route | Page Name & Purpose | Screen ID | Feature ID | Shell ID | Breadcrumb / Parent | Page Title (`<title>`) | Priority |
|:------|:--------------------|:----------|:-----------|:---------|:--------------------|:-----------------------|:--------:|
| `/admin/overview` | Executive Dashboard — multi-branch financials, P&L, churn | `SCR-ADM-01` | F-06 | `SHELL-APP` | Admin Overview | `Executive Overview — [Product]` | P0 |
| `/admin/finances` | Finances & Ledger — cashflow, payouts, bank accounts | `SCR-ADM-02` | F-06 | `SHELL-APP` | Admin > Finances | `Finances & Ledger — [Product]` | P0 |
| `/admin/users` | User & RBAC Management — roles, staff invites, revocations | `SCR-ADM-03` | F-07 | `SHELL-APP` | Admin > Users | `User Management — [Product]` | P0 |
| `/admin/branches` | Branch / Tenant Config — branch rules, tax, printers | `SCR-ADM-04` | F-07 | `SHELL-APP` | Admin > Branches | `Branch Settings — [Product]` | P1 |
| `/admin/audit-logs` | Security Audit Trail — immutable log of sensitive overrides | `SCR-ADM-05` | F-07 | `SHELL-APP` | Admin > Audit Trail | `Audit Logs — [Product]` | P1 |
| `/admin/settings` | Global System Settings — payment gateway keys, webhooks, backups | `SCR-ADM-06` | F-07 | `SHELL-APP` | Admin > Settings | `System Settings — [Product]` | P1 |

---

## 7. Role-Based Route Access Matrix (RBAC Alignment)

*Cross-checked with `SCOPE_STATEMENT.md` Section 3 (RBAC Matrix). Every route must define access level per role.*

| Route Path | Screen ID | Public / Guest | Member / Customer | Staff / Operator | Manager | Admin / Owner | Denial Redirect |
|:-----------|:---------:|:--------------:|:-----------------:|:----------------:|:-------:|:-------------:|:----------------|
| `/` | `SCR-PUB-01` | Full | Full | Full | Full | Full | - |
| `/pricing` | `SCR-PUB-03` | Full | Full | Full | Full | Full | - |
| `/login` | `SCR-PUB-08` | Full | Redirect `/dashboard` | Redirect `/ops/workspace` | Redirect `/manager/dashboard` | Redirect `/admin/overview` | - |
| `/dashboard` | `SCR-USR-01` | Deny | Full | Deny | Deny | Deny | `/login?redirect=/dashboard` |
| `/ops/workspace` | `SCR-STF-01` | Deny | Deny | Full | Full | Full | `/login` or `/403` |
| `/ops/stock-opname` | `SCR-STF-04` | Deny | Deny | Count Only | Full | Full | `/403` |
| `/manager/approvals` | `SCR-MGR-02` | Deny | Deny | Deny | Full (No self-approve) | Full | `/403` |
| `/admin/finances` | `SCR-ADM-02` | Deny | Deny | Deny | Deny | Full | `/403` |
| `/admin/users` | `SCR-ADM-03` | Deny | Deny | Deny | Read-Only | Full | `/403` |
| `/admin/audit-logs` | `SCR-ADM-05` | Deny | Deny | Deny | Deny | Full | `/403` |

### 7.1 Granular Role Capability & Boundary Rules (Boleh Apa vs DILARANG Apa)

> **MANDATORY: RBAC Boundary Specification**:
> Setiap role pengguna yang didefinisikan dalam SITEMAP wajib memiliki rincian aksi yang diizinkan dan aksi yang DILARANG keras. Dilarang keras membiarkan role bawahan (seperti Staff/Operator) melihat data finansial rahasia (omzet, laba bersih, rekening bank) atau membiarkan role staff diabaikan tanpa layar view khusus.

1. **Admin / Owner (ROL-01)**:
   - **Boleh**: Akses semua modul; mutasi tarif sewa & listrik; ubah rekening bank; verifikasi transaksi; kelola akun staff & hak akses.
   - **Dilarang**: *Tidak ada pembatasan*.
2. **Manager / Supervisor (ROL-02)**:
   - **Boleh**: Monitoring shift; review tiket komplain; approval override diskon; manajemen inventaris stok/kamar.
   - **Dilarang**: Mengubah nomor rekening penampung dana, menghapus entitas inti bisnis, mengakses `/admin/finances` atau log audit master (`/admin/audit-logs`), menyetujui pengajuan diri sendiri.
3. **Staff / Operator / Penjaga (ROL-03)**:
   - **Boleh**: Input harian (meteran kWh, stok fisik opname, pelaporan tiket rusak); update status kamar (misal: Selesai Bersih); lihat kontak penyewa/klien.
   - **DILARANG & DISEMBUNYIKAN (UI MASKED)**:
     - **Dilarang melihat kartu omzet finansial, total uang masuk, atau laba bersih kos**.
     - **Dilarang mengakses halaman pembukuan kas & pengeluaran (`/admin/finances`)**.
     - **Dilarang mengubah tarif pokok sewa atau konfigurasi rekening bank**.
4. **Member / Customer / Tenant (ROL-04)**:
   - **Boleh**: Melihat profil sendiri, riwayat transaksi/invoice pribadi via tautan token, mengajukan komplain kamar.
   - **Dilarang**: Mengakses data kamar/penyewa lain atau melihat dashboard internal pengelola.

---

## 8. Navigation Structure (Sitemap Tree)

```text
├── Public & Legal
│   ├── Landing (/)
│   ├── About (/about)
│   ├── Pricing (/pricing)
│   ├── Features (/features)
│   ├── Contact (/contact)
│   ├── Privacy Policy (/privacy)
│   ├── Terms of Service (/terms)
│   ├── Login (/login)
│   ├── Sign Up (/register)
│   ├── Reset Password (/forgot-password)
│   ├── Verify Email (/verify-email)
│   └── Invite Accept (/invite/:token)
│
└── Authenticated
    ├── Member / Customer
    │   ├── Dashboard (/dashboard)
    │   ├── Resources (/[resource], /new, /:id, /:id/edit)
    │   ├── Billing (/billing)
    │   ├── Profile (/profile)
    │   └── Notifications (/notifications)
    │
    ├── Staff / Operator
    │   ├── Workspace / POS (/ops/workspace)
    │   ├── Queue (/ops/queue)
    │   ├── Transactions (/ops/transactions)
    │   └── Stock Opname (/ops/stock-opname)
    │
    ├── Manager / Supervisor
    │   ├── Manager Dashboard (/manager/dashboard)
    │   ├── Approvals (/manager/approvals)
    │   ├── Inventory (/manager/inventory)
    │   └── Reports (/manager/reports)
    │
    └── Admin / Owner
        ├── Overview (/admin/overview)
        ├── Finances (/admin/finances)
        ├── Users & RBAC (/admin/users)
        ├── Branches (/admin/branches)
        ├── Audit Trail (/admin/audit-logs)
        └── Settings (/admin/settings)
```

---

## 9. Navigation Components & Layout Shell Matrix (Meso Navigation)

### Layout Shell Taxonomy

| Shell ID | Shell Name | Visible Components | Target Routes |
| :--- | :--- | :--- | :--- |
| **SHELL-MIN-LAND** | Minimalist One-Page | Hero Section + Floating/Compact CTA + Micro Footer (No multi-page links, single scroll) | Single-purpose utility `/`, tool waitlist, early micro-SaaS |
| **SHELL-MKT** | Marketing Shell | Full Header + Full Footer | `/`, `/about`, `/pricing`, `/features`, `/contact`, `/privacy`, `/terms` |
| **SHELL-AUTH** | Standalone Auth | Centered Card + Minimal Logo (Zero Navbar, Zero Links, Zero Footer) | `/login`, `/register`, `/forgot-password`, `/verify-email`, `/invite/:token` |
| **SHELL-APP** | Application Dashboard | App Topbar + Collapsible Sidebar + Help Badge (Zero Public Marketing Navbar/Footer) | `/dashboard`, `/[resource]*`, `/billing`, `/manager/*`, `/admin/*` |
| **SHELL-OPS** | Fullscreen Terminal | High-density Header only (Zero Sidebar, Zero Marketing Navbar/Footer) | `/ops/workspace` (POS/Terminal) |
| **SHELL-PRINT** | Clean Print Document | Raw Printable Canvas (Zero Header, Zero Footer, Zero Navigation, White BG) | `/invoices/:id/print`, `/receipts/:id/print` |
| **SHELL-ERR** | Minimal Error | Centered Illustration + Primary Return Button | `/404`, `/403`, `/500`, `/maintenance` |

### Per-Role Desktop & Mobile (`<768px`) Navigation Matrix

*Every role renders ONLY the routes allowed by §7; forbidden links are omitted from the DOM (never rendered disabled).*

| Role | Desktop Primary Nav (Topbar / Sidebar `>=768px`) | Topbar Utility Slots | Mobile Bottom Nav (`<768px`, max 5 slots) | Mobile Drawer / Overflow Menu |
| :--- | :--- | :--- | :--- | :--- |
| **Public (`SHELL-MKT`)** | Logo (`/`), Features, Pricing, About | Login, Sign Up CTA | None (Hamburger drawer) | Features, Pricing, About, Contact, Legal, Login, Sign Up |
| **Member (`SHELL-APP`)** | Dashboard, [Resources] (badge), Billing | Search, Notifications, Profile menu (Profile, Logout) | Dashboard, [Resources], +New, Billing, Profile | Notifications, Help & Support, Logout |
| **Staff (`SHELL-OPS`/`SHELL-APP`)** | Workspace (`/ops/workspace`), Queue, Transactions, Stock Opname | Shift badge, Offline sync badge, Profile/Logout | Workspace, Queue, Transactions, Opname | Shift summary, Help, Logout |
| **Manager (`SHELL-APP`)** | Manager Dashboard, Approvals (pending badge), Inventory, Reports | Branch switcher, Notifications, Profile menu | Overview, Approvals, Inventory, Reports, More | Staff Workspace shortcut, Logout |
| **Admin (`SHELL-APP`)** | Overview, Finances, Users & RBAC, Branches, Audit Trail, Settings | Tenant/Branch switcher, Global search, Profile menu | Overview, Finances, Users, Settings, More | Branches, Audit Trail, System Backups, Logout |

### Footer (Marketing Shell — `SHELL-MKT`)
- **Company**: About (`/about`), Contact (`/contact`)
- **Product**: Features (`/features`), Pricing (`/pricing`)
- **Legal**: Privacy Policy (`/privacy`), Terms of Service (`/terms`)

---

## 9.1 Sub-Views, Overlays & Screen-to-Screen Journeys (Meso Layer)

### Non-URL Sub-Views (Modals, Drawers & Tab Panels)

*Overlays and tabbed sub-views that do not warrant their own top-level route MUST be registered here before Component Requirements (`0C`) and Design Spec (`3`).*

| Overlay ID | Type | Parent Screen(s) | Trigger Element | URL Sync (Optional) | RBAC & Safety Rule |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `OVL-01` | Drawer | `SCR-USR-01`, `SCR-MGR-01` | Alert Bell / Quick Action | `?drawer=alerts` | Scoped to user's own tenant/branch |
| `OVL-02` | Tab Panel | `SCR-USR-05` | Detail Sub-Tabs (Overview / Activity / Files) | `?tab=overview\|activity\|files` | Preserves tab state across reload |
| `OVL-03` | Modal (`ConfirmDialog`) | `SCR-USR-03`, `SCR-USR-05` | Delete / Void button | None (ephemeral `z-50`) | Requires typed confirmation + audit reason |
| `OVL-04` | Modal (`SupervisorOverrideModal`) | `SCR-STF-01` | Discount > threshold / Zero-stock override | None (`z-50`) | Manager PIN + reason required; logged to audit trail |

### Screen-to-Screen User Journeys (Meso Flows)

| Flow ID | Role | Entry Point | Screen Sequence | Primary Action | Success Target | Cancel / Error Fallback |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `FLOW-01` | Public → Member | `SCR-PUB-01` (`/`) | `/` → `/register` (`SCR-PUB-09`) → `/verify-email` (`SCR-PUB-11`) → `/dashboard` (`SCR-USR-01`) | Submit registration + verify email | Redirect `/dashboard` + welcome toast | Inline field errors + resend verification CTA |
| `FLOW-02` | Member | `SCR-USR-01` | `/dashboard` → `/[resource]` (`SCR-USR-03`) → `/[resource]/new` (`SCR-USR-04`) → `/[resource]/:id` (`SCR-USR-05`) | Create new record | Redirect `/[resource]/:id` + success toast | Stay on form, keep inputs, show retry alert |
| `FLOW-03` | Staff → Manager | `SCR-STF-01` | `/ops/workspace` → `OVL-04` (Override) / `/manager/approvals` (`SCR-MGR-02`) | Request/approve override | Commit transaction + receipt view | Reject with reason; keep cart state intact |

---

## 10. Redirects & Access Control

| Condition | From | To | Status Code |
|:----------|:-----|:---|:-----------:|
| Unauthenticated user visits protected route | `/dashboard` | `/login?redirect=/dashboard` | 302 |
| Authenticated user visits login | `/login` | Role default route (`/dashboard`, `/ops/workspace`, `/manager/dashboard`, `/admin/overview`) | 302 |
| Unauthorized role visits restricted route | `/admin/*` | `/403` | 403 |
| Invalid route | `/invalid-path` | `/404` | 404 |

---

## 11. Dynamic Routes, URL State & Element Triggers (Mikro Layer)

### Route Parameters

| Pattern | Example | Description |
|:--------|:--------|:------------|
| `/[resource]/:id` | `/documents/123` | Single resource by ID |
| `/[resource]/:id/edit` | `/documents/123/edit` | Edit resource form |
| `/invite/:token` | `/invite/inv_9f8a2c` | Pending team/tenant invitation token |
| `/invoices/:id/print` | `/invoices/123/print` | Printable document (`SHELL-PRINT`) |

### URL Query-State Contracts

| Route | Query Params | Example | Behavior / State Persistence |
|:------|:-------------|:--------|:-----------------------------|
| `/[resource]` | `?page=1&limit=20&sort=created_at&order=desc&q=&status=` | `/documents?page=2&status=pending` | Survives browser refresh and Back button |
| `/[resource]/:id` | `?tab=overview\|activity\|files` | `/documents/123?tab=activity` | Selects active detail sub-tab |
| `/login` | `?redirect=/target/path` | `/login?redirect=/billing` | Post-auth redirect (validated internal path only) |
| `/manager/reports` | `?from=YYYY-MM-DD&to=YYYY-MM-DD&branch=` | `/manager/reports?from=2026-10-01&to=2026-10-31` | Persists report filter window |

### Element-Level Trigger Map (Screen Mikro Interactions)

| Parent Screen | UI Element / Trigger | Action Type | Target / Destination | Focus, Scroll & State Rule |
| :--- | :--- | :--- | :--- | :--- |
| `SCR-USR-03` | Search input (`SearchInput`) | Query Sync | `?q=<term>&page=1` | 300ms debounce; resets page to 1; retains input focus |
| `SCR-USR-03` | Table row click / View button | Route Navigate | `/[resource]/:id` (`SCR-USR-05`) | Row action menu (`PopoverMenu`) uses `stopPropagation` |
| `SCR-USR-04` | Submit button (pristine/invalid) | Inline Validate | First invalid field | Never disabled when pristine; smooth scroll + focus invalid input |
| `SCR-USR-05` | Delete / Void button | Open Modal | `OVL-03` (`ConfirmDialog`) | Focus trap inside `z-50` modal; on confirm redirects `/[resource]` + toast |

---

## 12. Error Pages

*Note: System error pages use `ERR-01..ERR-04` (`SHELL-ERR`) outside product feature `SCR-*` parity unless customized as dedicated `SCR-ERR-*` prototype screens.*

| Route | Screen ID | Purpose | Shell ID |
|:------|:----------|:--------|:---------|
| `/404` | ERR-01 | Page not found + return to role home | `SHELL-ERR` |
| `/403` | ERR-02 | Access forbidden + contact admin / back | `SHELL-ERR` |
| `/500` | ERR-03 | Server error + retry / status | `SHELL-ERR` |
| `/maintenance` | ERR-04 | Scheduled maintenance notice | `SHELL-ERR` |

---

## 13. SEO & Meta Pages

| Route | Purpose | Index |
|:------|:--------|:-----:|
| `/sitemap.xml` | XML sitemap for search engines | ✅ |
| `/robots.txt` | Crawler directives | ✅ |
| `/rss.xml` | RSS feed (blog, if applicable) | ✅ |
| `/.well-known/security.txt` | Security disclosure | ✅ |

---

## 14. Implementation Checklist (Makro · Meso · Mikro)

- [ ] **Makro**: All routes across Public, Auth, Member, Staff, Manager, Admin defined in routing config (`app/` / `routes/` / `urls.py`) with 1-to-1 `SCOPE_STATEMENT.md` `F-xx` parity
- [ ] **Makro**: Layout shells (`SHELL-MKT`, `SHELL-AUTH`, `SHELL-APP`, `SHELL-OPS`, `SHELL-PRINT`, `SHELL-ERR`) and RBAC route guards + redirects enforced
- [ ] **Meso**: Per-role desktop navigation (Header/Sidebar) and `<768px` mobile navigation (Bottom Nav ≤5 slots / Drawer) built without leaking forbidden links
- [ ] **Meso**: All `OVL-*` modals, drawers, and tabs + screen-to-screen journeys (`FLOW-*`) wired with error/empty fallbacks
- [ ] **Mikro**: URL query params (`?page=`, `?q=`, `?tab=`, `?redirect=`) synced with Back/Refresh; breadcrumbs and unique `<title>` set per route
- [ ] **Mikro**: Active link highlighting, keyboard focus visibility (`scroll-padding-bottom >=96px`), error pages (`/404`, `/403`, `/500`), and `sitemap.xml` verified

---

## 15. Priority Legend

- **P0**: Must-have for MVP (launch blocker)
- **P1**: Important but not launch blocker
- **P2**: Nice-to-have, can defer post-launch

---

## Notes

- Replace `[resource]` with actual entity name (e.g., `documents`, `orders`, `projects`)
- Adjust routes based on framework conventions (Next.js: file-based, Laravel: route files, Django: URLconf)
- Keep navigation shallow (`≤3` levels deep) and ensure every `SCR-*` row here has a matching HTML screen in `docs/design/screens/<role>/` and row in `DESIGN_SPEC.md`

---

**Last Updated**: [YYYY-MM-DD]  
**Status**: [Draft / In Review / Approved]
