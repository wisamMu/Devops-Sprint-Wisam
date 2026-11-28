#!/bin/bash
# Runs ON THE EC2 through SSM Run Command.  Usage: deploy.sh <registry>/day13:<sha>
set -euo pipefail

IMAGE="$1"
REGISTRY="${IMAGE%%/*}"

# 1. Log in to ECR (uses the EC2's own role)
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin "$REGISTRY"

# 2. Remember the image that is running now, for rollback
OLD=$(docker inspect --format '{{.Config.Image}}' app 2>/dev/null || true)

# Start one container named "app" from the given image, logs -> CloudWatch
start() {
  docker rm -f app > /dev/null 2>&1 || true
  docker run -d --name app --restart unless-stopped -p 8000:8000 \
    -e APP_VERSION="${1##*:}" \
    --log-driver awslogs \
    --log-opt awslogs-region=us-east-1 \
    --log-opt awslogs-group=/day13/app \
    "$1"
}

# 3. Pull the new SHA and restart
docker pull "$IMAGE"
start "$IMAGE"

# 4. Smoke test; 5. roll back if it fails
if curl -fsS --retry 10 --retry-delay 3 --retry-all-errors localhost:8000/health; then
  echo "deployed $IMAGE"
else
  echo "smoke test FAILED"
  if [ -n "$OLD" ]; then
    start "$OLD"
    echo "rolled back to $OLD"
  fi
  exit 1
fi
