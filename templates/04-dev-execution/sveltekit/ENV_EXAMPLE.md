# .env.example - SvelteKit Project

# ==============================================================================
# APPLICATION
# ==============================================================================
NODE_ENV="development"
ORIGIN="http://localhost:5173"
PUBLIC_APP_URL="http://localhost:5173"
PORT=5173

# ==============================================================================
# DATABASE (Drizzle / PostgreSQL)
# ==============================================================================
DATABASE_URL="postgresql://user:password@localhost:5432/dbname"

# ==============================================================================
# AUTHENTICATION & SESSION
# ==============================================================================
# Generate with: openssl rand -base64 32
SESSION_SECRET="replace-with-random-secret-min-32-chars"
SESSION_TTL_SECONDS=604800

# ==============================================================================
# STORAGE & EXTERNAL SERVICES
# ==============================================================================
S3_BUCKET_NAME="your-bucket"
S3_ACCESS_KEY="your-access-key"
S3_SECRET_KEY="your-secret-key"
S3_REGION="ap-southeast-3"
EMAIL_FROM="App <noreply@yourdomain.com>"
EMAIL_API_KEY="your-email-api-key"
