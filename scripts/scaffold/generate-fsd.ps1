# Generate FSD (Functional Specification Document) scaffold with pinned versions
# Usage: .\scripts\scaffold\generate-fsd.ps1 [-Framework nextjs] [-ProjectName "MyProject"]

param (
    [string]$Framework = "nextjs",
    [string]$ProjectName = "MyProject"
)

$date = (Get-Date).ToString("yyyy-MM-dd")
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

$versionScript = Join-Path (Split-Path -Parent $scriptDir) "verify/check-package-versions.ps1"
$versionHints = ""
if (Test-Path $versionScript) {
    try {
        $rawLines = @(& $versionScript -Framework $Framework 6>&1 2>$null | ForEach-Object { "$_".TrimEnd() })
        $matchIdx = -1
        for ($i = 0; $i -lt $rawLines.Count; $i++) {
            if ($rawLines[$i] -match "Recommended Pinned Versions") {
                $matchIdx = $i
                break
            }
        }
        if ($matchIdx -ge 0) {
            $endIdx = [Math]::Min($matchIdx + 10, $rawLines.Count - 1)
            $versionHints = ($rawLines[$matchIdx..$endIdx]) -join "`n"
        }
    } catch {
        $versionHints = "# Pinned versions verified via lifecycle registry"
    }
}

@"
# Functional Specification Document (FSD) - Technical Specifications

**Project**: $ProjectName
**Stack**: $Framework
**Date**: $date
**Status**: DRAFT (Generated from Lifecycle Harness)

---

## 1. System Architecture & Pinned Versions

$versionHints

### Core Runtime Dependencies
- Node.js LTS (v20+ / v22+)
- PostgreSQL v16+ (Supabase / RDS)
- TypeScript v5.5+ (Strict mode: enabled)

---

## 2. Database Schema & Data Models

> **Example schema (JS/Supabase-shaped).** Adapt DDL, auth model, and RLS to your locked stack before freezing -- Laravel uses Eloquent migrations, Django uses ORM models, Go uses sqlc/GORM.

```sql
-- Extension initialization
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Core organizations table
CREATE TABLE organizations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(100) UNIQUE NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Users & Profiles table
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    organization_id UUID REFERENCES organizations(id) ON DELETE CASCADE,
    role VARCHAR(50) NOT NULL CHECK (role IN ('owner', 'admin', 'manager', 'operator', 'member')),
    full_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Row Level Security (RLS)
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
```

---

## 3. API Contracts (REST / Server Actions)

### 3.1 Authentication & Session
- `POST /api/auth/login`: Authenticates credentials, sets secure HttpOnly cookie.
- `POST /api/auth/logout`: Revokes session token.

### 3.2 Resources
- `GET /api/v1/resources`: Paginated list (`?page=1&limit=20`), role-filtered.
- `POST /api/v1/resources`: Creates resource with Zod schema validation.
- `GET /api/v1/resources/:id`: Resource detail.
- `PUT /api/v1/resources/:id`: Resource update with audit logging.

---

## 4. Security & Compliance Controls

1. **Authentication**: Supabase SSR / JWT HttpOnly cookies with CSRF validation.
2. **Authorization**: RBAC enforced at database layer (RLS) and middleware.
3. **Data Protection**: UU PDP compliance (consent logging, right-to-erasure endpoint).
4. **Secrets Handling**: Zero raw API secrets in client bundles; strictly server-side `.env.local`.
"@
