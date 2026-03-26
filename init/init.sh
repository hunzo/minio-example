#!/bin/sh

echo "⏳ Waiting for MinIO..."

sleep 5

mc alias set local $MINIO_ENDPOINT $MINIO_ROOT_USER $MINIO_ROOT_PASSWORD

echo "📦 Creating bucket..."
mc mb local/$MINIO_BUCKET || true

echo "🔓 Setting public policy (optional)..."
mc anonymous set download local/$MINIO_BUCKET || true

echo "👤 Creating service user..."
mc admin user add local $MINIO_SERVICE_USER $MINIO_SERVICE_PASSWORD || true

echo "🔑 Creating policy..."
cat <<EOF >/tmp/policy.json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "s3:*"
      ],
      "Effect": "Allow",
      "Resource": [
        "arn:aws:s3:::$MINIO_BUCKET",
        "arn:aws:s3:::$MINIO_BUCKET/*"
      ]
    }
  ]
}
EOF

mc admin policy create local bucket-full-access /tmp/policy.json || true

echo "🔗 Attaching policy to service user..."
mc admin policy attach local bucket-full-access --user $MINIO_SERVICE_USER

echo "✅ MinIO initialized successfully"
