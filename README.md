# 📦 MinIO Docker Deployment (Auto Init + Interactive Setup)

This project provides a **complete MinIO setup** using Docker Compose with:

- ✅ MinIO server
- ✅ Automatic bucket creation (init container)
- ✅ Service account setup
- ✅ Policy management
- ✅ Interactive setup script (run from host)
- ✅ Ready for production & integration

---

# 🚀 Features

- 🐳 Deploy MinIO via Docker Compose
- 📦 Auto-create default bucket
- 👤 Auto-create service account + policy
- 🧩 Interactive CLI setup (optional)
- 🔁 Idempotent (safe to re-run)
- 🔗 S3-compatible API (AWS CLI / SDK ready)

---

# 🧱 Project Structure

```bash
minio/
├── docker-compose.yml
├── .env
├── minio-setup.sh
├── minio-setup-interactive.sh
└── init/
    └── init.sh
```

---

# ⚙️ Configuration (`.env`)

```env
MINIO_ROOT_USER=minioadmin
MINIO_ROOT_PASSWORD=minioadmin123

MINIO_BUCKET=attachments

MINIO_SERVICE_USER=svc-minio
MINIO_SERVICE_PASSWORD=svc-minio-123

MINIO_ENDPOINT=http://minio:9000
```

---

# 🐳 Deployment

```bash
docker compose up -d
```

---

# 🌐 Access

| Service       | URL                                            |
| ------------- | ---------------------------------------------- |
| MinIO API     | [http://localhost:9000](http://localhost:9000) |
| MinIO Console | [http://localhost:9001](http://localhost:9001) |

---

# 🔐 Admin Login

```text
Username: minioadmin
Password: minioadmin123
```

---

# 🔑 Service Account (Auto Created)

```text
Access Key: svc-minio
Secret Key: svc-minio-123
Bucket: attachments
```

---

# 📦 Bucket

Default bucket will be created automatically:

```text
attachments
```

---

# ⚙️ Initialization Modes

## 🟢 Mode 1: Auto Init (Docker)

Uses `mc-init` container to automatically:

- create bucket
- create policy
- create service account
- attach policy

✔ Recommended for CI/CD and automation

---

## 🔵 Mode 2: Interactive Setup (Host)

Run manually on host (recommended for manual control)

---

# 🖥️ Interactive Setup Script

## 📜 Run script

```bash
chmod +x minio-setup-interactive.sh
./minio-setup-interactive.sh
```

---

## 💻 Example

```bash
MinIO Endpoint (default: http://localhost:9000):
Root User (default: minioadmin):
Root Password (default: minioadmin123):
Bucket name (default: attachments): files
Service user (default: svc-minio): email-worker
Service password:
Make bucket public? (y/n, default: y): n
```

---

# ⚙️ Prerequisite (Host Mode)

Install MinIO client (`mc`):

```bash
curl -O https://dl.min.io/client/mc/release/linux-amd64/mc
chmod +x mc
sudo mv mc /usr/local/bin/
```

---

# 🧪 Testing (AWS CLI)

```bash
aws configure
```

```bash
aws s3 ls --endpoint-url http://localhost:9000
```

Upload file:

```bash
aws s3 cp test.txt s3://attachments/ --endpoint-url http://localhost:9000
```

---

# ⚙️ Policy Example

```json
{
  "Effect": "Allow",
  "Action": ["s3:*"],
  "Resource": ["arn:aws:s3:::attachments", "arn:aws:s3:::attachments/*"]
}
```

---

# 🔥 Integration (Recommended Use Case)

Perfect for async email system:

```text
Upload API → MinIO → Save path → RabbitMQ → Worker → Microsoft Graph
```

Example object path:

```text
attachments/2026/03/file.pdf
```

---

# 🧩 Integration Ideas

- Go Fiber Upload API
- Presigned URL (download)
- RabbitMQ producer
- Email worker (Graph API)

---

# 🛡️ Production Recommendations

## 🔒 Security

- Change default credentials
- Disable public bucket if not needed
- Use separate policies (read/write)

## 🌐 Networking

- Use Nginx / Traefik
- Enable HTTPS (TLS)

## 📦 Scaling

- Use distributed MinIO (4+ nodes)
- Use persistent SSD storage

## 🔑 Access

- Use presigned URL instead of public access

---

# 🧯 Troubleshooting

Check logs:

```bash
docker logs minio
docker logs minio-init
```

Health check:

```bash
curl http://localhost:9000/minio/health/live
```

---

# 🧹 Cleanup

```bash
docker compose down -v
```

---

# 📌 Notes

- `mc-init` runs once (init only)
- Safe to restart MinIO anytime
- Scripts are idempotent
- Supports both automated & manual setup

---

# 🚀 Next Steps

You can extend this project with:

- Upload API (Go Fiber)
- Presigned URL service
- RabbitMQ integration
- Multi-bucket architecture
