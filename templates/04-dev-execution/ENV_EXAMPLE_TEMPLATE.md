# ==============================================================================
# ENVIRONMENT CONFIGURATION BLUEPRINT (.env.example)
# ==============================================================================
#
# SETUP GUIDE (.env):
# 1. Copy this file to .env.local (or .env) at the project root:
#      cp .env.example .env.local
# 2. .env* files are ignored by .gitignore — NEVER commit real secrets!
# 3. Follow the "HOW TO OBTAIN" instructions in each section below for your
#    target environment (Local Development vs. Staging / Production).
# ==============================================================================

# ==============================================================================
# 1. APPLICATION CORE & SERVER
# ==============================================================================
# HOW TO OBTAIN:
# - NODE_ENV: Use 'development' locally, 'test' for automated tests, or
#   'production' on live servers.
# - NEXT_PUBLIC_APP_URL: Public base URL of your application.
#     * Local: http://localhost:3000
#     * Staging: https://staging.yourdomain.com
#     * Production: https://yourdomain.com (HTTPS required, no trailing slash)
# - PORT: Local port for Next.js / Express (default 3000).
NODE_ENV="development"
NEXT_PUBLIC_APP_URL="http://localhost:3000"
PORT=3000

# ==============================================================================
# 2. DATABASE CONFIGURATION (POSTGRESQL / PRISMA / DRIZZLE)
# ==============================================================================
# HOW TO OBTAIN:
#
# Option A: Local (PostgreSQL native / Docker)
#   Format: postgresql://<user>:<password>@<host>:<port>/<dbname>?schema=public
#   Docker example:
#     docker run --name my-postgres -e POSTGRES_PASSWORD=secret -e POSTGRES_DB=myapp_dev -p 5432:5432 -d postgres:16-alpine
#   Then DATABASE_URL="postgresql://postgres:secret@localhost:5432/myapp_dev?schema=public"
#
# Option B: Supabase (Cloud)
#   1. Open https://supabase.com -> Select your project.
#   2. Go to Project Settings -> Database -> Connection String ("URI" tab).
#   3. Use Transaction pooler (port 6543) for serverless/app queries:
#      DATABASE_URL="postgresql://postgres.[ref]:[password]@aws-0-[region].pooler.supabase.com:6543/postgres?pgbouncer=true"
#   4. Use Session pooler / Direct (port 5432) for DIRECT_URL (Prisma migrations):
#      DIRECT_URL="postgresql://postgres.[ref]:[password]@aws-0-[region].pooler.supabase.com:5432/postgres"
#
# Option C: Neon.tech (Serverless Postgres)
#   1. Open https://console.neon.tech -> Select project -> Dashboard.
#   2. Under "Connection Details", select "Prisma" or "PostgreSQL" and copy the URL.
DATABASE_URL="postgresql://postgres:postgres@localhost:5432/myapp_dev?schema=public"
# DIRECT_URL is required by Prisma when using a connection pooler (PgBouncer/Supavisor):
DIRECT_URL="postgresql://postgres:postgres@localhost:5432/myapp_dev?schema=public"

# ==============================================================================
# 3. AUTHENTICATION & SESSION KEYS (NEXTAUTH / BETTER-AUTH / CUSTOM JWT)
# ==============================================================================
# HOW TO OBTAIN:
# Keys below MUST be high-entropy random strings (minimum 32 characters).
# NEVER invent weak keys like "secret123".
#
# Generate a random key in your terminal:
#   Linux / macOS / Git Bash:
#     openssl rand -base64 32
#   Windows PowerShell / Node.js:
#     node -e "console.log(require('crypto').randomBytes(32).toString('base64'))"
NEXTAUTH_SECRET="generate-via-openssl-rand-base64-32-min-32-chars"
AUTH_SECRET="generate-via-openssl-rand-base64-32-min-32-chars"
NEXTAUTH_URL="http://localhost:3000"
JWT_SECRET="generate-via-openssl-rand-base64-32-min-32-chars"
JWT_EXPIRES_IN="7d"

# ==============================================================================
# 4. DATA ENCRYPTION AT REST (AES-256-GCM)
# ==============================================================================
# HOW TO OBTAIN:
# 32-byte (256-bit) encryption key as 64 pure hexadecimal characters.
# Used to encrypt OAuth tokens, webhook payloads, or sensitive PII in the DB.
#
# Generate in your terminal:
#   Linux / macOS / Git Bash:
#     openssl rand -hex 32
#   Node.js:
#     node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
ENCRYPTION_KEY="0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"

# ==============================================================================
# 5. OAUTH SOCIAL PROVIDERS (GOOGLE / GITHUB)
# ==============================================================================
# HOW TO OBTAIN GOOGLE OAUTH:
# 1. Open https://console.cloud.google.com/apis/credentials
# 2. Configure "OAuth consent screen" -> "Create Credentials" -> "OAuth Client ID" (Web application).
# 3. Authorized JavaScript origins: http://localhost:3000
# 4. Authorized redirect URIs: http://localhost:3000/api/auth/callback/google
GOOGLE_CLIENT_ID="your-client-id.apps.googleusercontent.com"
GOOGLE_CLIENT_SECRET="GOCSPX-your-client-secret"

# HOW TO OBTAIN GITHUB OAUTH:
# 1. Open https://github.com/settings/developers -> "OAuth Apps" -> "New OAuth App".
# 2. Homepage URL: http://localhost:3000
# 3. Authorization callback URL: http://localhost:3000/api/auth/callback/github
GITHUB_CLIENT_ID="your-github-client-id"
GITHUB_CLIENT_SECRET="your-github-client-secret"

# ==============================================================================
# 6. OBJECT STORAGE (CLOUDFLARE R2 / AWS S3)
# ==============================================================================
# HOW TO OBTAIN CLOUDFLARE R2 (Recommended for Solo Dev: $0 Egress):
# 1. Open https://dash.cloudflare.com -> "R2 Object Storage" -> "Create bucket".
# 2. Go to "Manage R2 API Tokens" -> "Create API Token" (Admin Read & Write).
# 3. Copy Access Key ID, Secret Access Key, and S3 Endpoint URL.
# 4. Enable "Custom Domain" or "R2.dev subdomain" in bucket settings for public reads.
STORAGE_BUCKET_NAME="myapp-assets-dev"
STORAGE_ACCESS_KEY="your-r2-access-key-id"
STORAGE_SECRET_KEY="your-r2-secret-access-key"
STORAGE_ENDPOINT="https://<account_id>.r2.cloudflarestorage.com"
STORAGE_REGION="auto"
STORAGE_PUBLIC_URL="https://pub-xxxxxx.r2.dev"

# ==============================================================================
# 7. TRANSACTIONAL EMAIL (RESEND)
# ==============================================================================
# HOW TO OBTAIN:
# 1. Sign in at https://resend.com -> "API Keys" -> "Create API Key".
# 2. Development mode: EMAIL_FROM must use "onboarding@resend.dev".
# 3. Production mode: Verify your domain (DKIM, SPF, MX) and update EMAIL_FROM.
RESEND_API_KEY="re_your_resend_api_key_here"
EMAIL_FROM="MyApp Notification <onboarding@resend.dev>"

# ==============================================================================
# 8. PAYMENT GATEWAY (MIDTRANS / STRIPE / XENDIT)
# ==============================================================================
# HOW TO OBTAIN MIDTRANS (Indonesia Payment Gateway):
# 1. Sign up at https://dashboard.midtrans.com (keep SANDBOX mode for dev).
# 2. Go to Settings -> Access Keys to copy Client Key and Server Key.
# 3. Set Payment Notification URL in Settings -> Configuration:
#      - Local: https://<tunnel>.ngrok-free.app/api/webhooks/midtrans
#      - Production: https://yourdomain.com/api/webhooks/midtrans
MIDTRANS_IS_PRODUCTION="false"
MIDTRANS_CLIENT_KEY="SB-Mid-client-your-client-key"
MIDTRANS_SERVER_KEY="SB-Mid-server-your-server-key"

# HOW TO OBTAIN STRIPE (Global Cards / SaaS Subscriptions):
# 1. Open https://dashboard.stripe.com/test/apikeys for Publishable & Secret keys.
# 2. Developers -> Webhooks -> Add endpoint for Signing Secret (whsec_...).
STRIPE_PUBLISHABLE_KEY="pk_test_your_publishable_key_here"
STRIPE_SECRET_KEY="sk_test_your_secret_key_here"
STRIPE_WEBHOOK_SECRET="whsec_your_webhook_secret_here"

# ==============================================================================
# 9. WHATSAPP GATEWAY / NOTIFICATIONS (FONNTE / TWILIO)
# ==============================================================================
# HOW TO OBTAIN FONNTE:
# 1. Sign up at https://fonnte.com -> "Device" -> Add device & scan WhatsApp QR.
FONNTE_API_TOKEN="your-fonnte-device-token"

# ==============================================================================
# 10. CACHING & RATE LIMITING (UPSTASH REDIS / LOCAL REDIS)
# ==============================================================================
# HOW TO OBTAIN UPSTASH REDIS:
# 1. Open https://console.upstash.com -> Create Database (select nearest region).
# 2. Copy UPSTASH_REDIS_REST_URL and UPSTASH_REDIS_REST_TOKEN from the REST API tab.
UPSTASH_REDIS_REST_URL="https://your-upstash-redis-url.upstash.io"
UPSTASH_REDIS_REST_TOKEN="your-upstash-redis-rest-token"
