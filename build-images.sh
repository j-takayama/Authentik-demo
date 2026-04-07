#!/bin/bash

# Script to build custom Docker images with MITRE root certificate

set -e

echo "Creating Keys"

./keys.sh



echo "Building custom Docker images with MITRE root certificate..."

# Build Authentik server/worker image
docker build -f dockerfiles/Dockerfile.authentik -t authentik-custom:2026.2.1 .

# Build PostgreSQL image
docker build -f dockerfiles/Dockerfile.postgres -t postgres-custom:16-alpine .

# Build Jenkins image
docker build -f dockerfiles/Dockerfile.jenkins -t jenkins-custom:lts .

# Build Arcane image
docker build -f dockerfiles/Dockerfile.arcane -t arcane-custom:latest .

# Build OwnCloud image
docker build -f dockerfiles/Dockerfile.owncloud -t owncloud-custom:latest .

# Build Uptime Kuma image
docker build -f dockerfiles/Dockerfile.uptime-kuma -t uptime-kuma-custom:1 .

# Build What's Up Docker image
docker build -f dockerfiles/Dockerfile.wud -t wud-custom:latest .

echo "All custom images built successfully!"

docker compose up -d
