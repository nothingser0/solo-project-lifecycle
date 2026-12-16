# .env.example - FastAPI Project

# ==============================================================================
# APPLICATION
# ==============================================================================
APP_NAME="FastAPI Service"
APP_ENV=development
DEBUG=false
PORT=8000
LOG_LEVEL=INFO
ALLOWED_ORIGINS="http://localhost:3000,http://localhost:8000"

# ==============================================================================
# DATABASE (Async SQLAlchemy / Alembic)
# ==============================================================================
DATABASE_URL="postgresql+asyncpg://user:password@localhost:5432/dbname"
DATABASE_POOL_SIZE=10
DATABASE_MAX_OVERFLOW=20

# ==============================================================================
# AUTHENTICATION & SECURITY
# ==============================================================================
# Generate with: openssl rand -hex 32
SECRET_KEY="replace-with-64-char-hex-secret"
JWT_ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=15
REFRESH_TOKEN_EXPIRE_DAYS=7

# ==============================================================================
# CACHE & BACKGROUND QUEUE
# ==============================================================================
REDIS_URL="redis://localhost:6379/0"

# ==============================================================================
# STORAGE & EXTERNAL SERVICES
# ==============================================================================
S3_BUCKET_NAME="your-bucket"
S3_ACCESS_KEY="your-access-key"
S3_SECRET_KEY="your-secret-key"
S3_REGION="ap-southeast-3"
SMTP_HOST="smtp.yourdomain.com"
SMTP_PORT=587
SMTP_USER="noreply@yourdomain.com"
SMTP_PASSWORD="your-smtp-password"
