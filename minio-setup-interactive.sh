#!/usr/bin/env bash

set -e

# =========================
# Prompt Input
# =========================
read -p "MinIO Endpoint (default: http://localhost:9000): " MINIO_ENDPOINT
MINIO_ENDPOINT=${MINIO_ENDPOINT:-http://localhost:9000}

read -p "Root User (default: minioadmin): " MINIO_ROOT_USER
MINIO_ROOT_USER=${MINIO_ROOT_USER:-minioadmin}

read -s -p "Root Password (default: minioadmin123): " MINIO_ROOT_PASSWORD
echo ""
MINIO_ROOT_PASSWORD=${MINIO_ROOT_PASSWORD:-minioadmin123}

read -p "Bucket name (default: attachments): " BUCKET
BUCKET=${BUCKET:-attachments}

read -p "Service user (default: svc-minio): " SERVICE_USER
SERVICE_USER=${SERVICE_USER:-svc-minio}

read -s -p "Service password (default: svc-minio-123): " SERVICE_PASSWORD
echo ""
SERVICE_PASSWORD=${SERVICE_PASSWORD:-svc-minio-123}

read -p "Make bucket public? (y/n, default: y): " PUBLIC
PUBLIC=${PUBLIC:-y}

# =========================
# Constants
# =========================
MINIO_ALIAS=local
POLICY_NAME=bucket-full-access

log() {
  echo "[$(date '+%H:%M:%S')] $1"
}

# =========================
# Wait MinIO
# =========================
log "⏳ Waiting for MinIO..."

until mc alias set $MINIO_ALIAS $MINIO_ENDPOINT $MINIO_ROOT_USER $MINIO_ROOT_PASSWORD 2>/dev/null; do
  sleep 2
done

log "✅ Connected to MinIO"

# =========================
# Create Bucket
# =========================
log "📦 Creating bucket: $BUCKET"
mc mb ${MINIO_ALIAS}/${BUCKET} || log "⚠️ Bucket already exists"

# =========================
# Create Policy
# =========================
cat <<EOF >/tmp/${POLICY_NAME}.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": ["s3:*"],
      "Resource": [
        "arn:aws:s3:::${BUCKET}",
        "arn:aws:s3:::${BUCKET}/*"
      ]
    }
  ]
}
EOF

log "🔑 Creating policy"
mc admin policy create $MINIO_ALIAS $POLICY_NAME /tmp/${POLICY_NAME}.json ||
  log "⚠️ Policy already exists"

# =========================
# Create User
# =========================
log "👤 Creating service account"
mc admin user add $MINIO_ALIAS $SERVICE_USER $SERVICE_PASSWORD ||
  log "⚠️ User already exists"

# =========================
# Attach Policy
# =========================
log "🔗 Attaching policy"
mc admin policy attach $MINIO_ALIAS $POLICY_NAME --user $SERVICE_USER

# =========================
# Public Access
# =========================
if [ "$PUBLIC" = "y" ]; then
  log "🌍 Setting public read access"
  mc anonymous set download ${MINIO_ALIAS}/${BUCKET} || true
fi

# =========================
# Summary
# =========================
echo ""
echo "=============================="
echo "✅ MinIO Setup Completed"
echo "=============================="
echo "Endpoint : $MINIO_ENDPOINT"
echo "Bucket   : $BUCKET"
echo "User     : $SERVICE_USER"
echo "Password : $SERVICE_PASSWORD"
echo "=============================="
