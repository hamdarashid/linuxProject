#!/usr/bin/env bash

# Build and redeploy the portfolio website using Docker.

set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

IMAGE_NAME="mysite"
IMAGE_TAG="1.2"
CONTAINER_NAME="portfolio"

# Check required files.
if [[ ! -f "$PROJECT_DIR/Dockerfile" ]]; then
    echo "ERROR: Dockerfile not found." >&2
    exit 2
fi

if [[ ! -f "$PROJECT_DIR/site/index.html" || ! -f "$PROJECT_DIR/site/health.txt" ]]; then
    echo "ERROR: Website files are missing." >&2
    exit 2
fi

if ! command -v docker >/dev/null 2>&1; then
    echo "ERROR: Docker is not installed." >&2
    exit 2
fi

if ! docker info >/dev/null 2>&1; then
    echo "ERROR: Docker daemon is unavailable." >&2
    exit 2
fi

# Build the Docker image.
echo "Building $IMAGE_NAME:$IMAGE_TAG"

if ! docker build -t "$IMAGE_NAME:$IMAGE_TAG" "$PROJECT_DIR"; then
    echo "ERROR: Docker build failed." >&2
    exit 3
fi

# Stop and remove previous container.
if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
    docker stop "$CONTAINER_NAME" || {
        echo "ERROR: Could not stop previous container." >&2
        exit 4
    }

    docker rm "$CONTAINER_NAME" || {
        echo "ERROR: Could not remove previous container." >&2
        exit 4
    }
fi

# Start the new container.
if ! docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    -p 80:80 \
    "$IMAGE_NAME:$IMAGE_TAG"; then
    echo "ERROR: Could not start container." >&2
    exit 5
fi

# Wait for Nginx and retry the health check.
for attempt in {1..10}; do
    echo "Health check attempt $attempt of 10"

    if "$SCRIPT_DIR/healthcheck.sh"; then
        echo "SUCCESS: Portfolio deployment completed."
        exit 0
    fi

    sleep 2
done

echo "ERROR: Website did not become healthy after 10 attempts." >&2
exit 6
