#!/usr/bin/env bash

set -e

# =========================
# Config (อ่านจาก ENV)
# =========================
MINIO_ALIAS=${MINIO_ALIAS:-local}
MINIO_ENDPOINT=${MINIO_ENDPOINT:-http://localhost:9000}
MINIO_ROOT_USER=${MINIO_ROOT_USER:-minioadmin}
MINIO_ROOT_PASSWORD=${MINIO_ROOT_PASSWORD:-minioadmin123}

BUCKET=${MINIO_BUCKET:-attachments}

SERVICE_USER=${MINIO_SERVICE_USER:-svc-minio}
SERVICE_PASSWORD=${MINIO_SERVICE_PASSWORD:-svc-minio-123}

POLICY_NAME=${MINIO_POLICY_NAME:-bucket-full-access}

# =========================
# Functions
# =========================
log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

wait_minio() {
  log "⏳ Waiting for MinIO at $MINIO_ENDPOINT..."

  until mc alias set $MINIO_ALIAS $MINIO_ENDPOINT $MINIO_ROOT_USER $MINIO_ROOT_PASSWORD 2>/dev/null; do
    sleep 2
  done

  log "✅ MinIO is ready"
}

create_bucket() {
  log "📦 Creating bucket: $BUCKET"
  mc mb ${MINIO_ALIAS}/${BUCKET} || log "⚠️ Bucket already exists"
}

set_policy_file() {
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
}

create_policy() {
  log "🔑 Creating policy: $POLICY_NAME"
  mc admin policy create $MINIO_ALIAS $POLICY_NAME /tmp/${POLICY_NAME}.json ||
    log "⚠️ Policy already exists"
}

create_service_account() {
  log "👤 Creating service user: $SERVICE_USER"
  mc admin user add $MINIO_ALIAS $SERVICE_USER $SERVICE_PASSWORD ||
    log "⚠️ User already exists"
}

attach_policy() {
  log "🔗 Attaching policy to user"
  mc admin policy attach $MINIO_ALIAS $POLICY_NAME --user $SERVICE_USER
}

set_public_access() {
  log "🌍 Setting public read (optional)"
  mc anonymous set download ${MINIO_ALIAS}/${BUCKET} ||
    log "⚠️ Already configured"
}

summary() {
  echo ""
  echo "=============================="
  echo "✅ MinIO Setup Completed"
  echo "=============================="
  echo "Endpoint : $MINIO_ENDPOINT"
  echo "Bucket   : $BUCKET"
  echo "User     : $SERVICE_USER"
  echo "Password : $SERVICE_PASSWORD"
  echo "=============================="
}

# =========================
# Main
# =========================
wait_minio
create_bucket
set_policy_file
create_policy
create_service_account
attach_policy
set_public_access
summary
