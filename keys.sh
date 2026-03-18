#!/bin/bash

# Generate random keys
PG_PASS=$(openssl rand -base64 36 | tr -d '\n')
AUTHENTIK_SECRET_KEY=$(openssl rand -base64 60 | tr -d '\n')
ARCANE_ENCRYPTION_KEY=$(openssl rand -hex 32)
ARCANE_JWT_SECRET_KEY=$(openssl rand -hex 32)

TIMESTAMP=$(date)

# Write .env file (standard KEY=value format for docker-compose)
cat > .env << EOF
# Generated keys - $TIMESTAMP
# Use .env.fish or .env.bash to source variables in your shell

PG_PASS=$PG_PASS
AUTHENTIK_SECRET_KEY=$AUTHENTIK_SECRET_KEY
ARCANE_ENCRYPTION_KEY=$ARCANE_ENCRYPTION_KEY
ARCANE_JWT_SECRET_KEY=$ARCANE_JWT_SECRET_KEY

# Custom Docker images with MITRE certificate
# Comment out to use original upstream images
POSTGRES_IMAGE=postgres-custom:16-alpine
AUTHENTIK_IMAGE=authentik-custom
AUTHENTIK_TAG=2026.2.1
JENKINS_IMAGE=jenkins-custom:lts
ARCANE_IMAGE=arcane-custom:latest
OWNCLOUD_IMAGE=owncloud-custom:latest
UPTIME_KUMA_IMAGE=uptime-kuma-custom:1
WUD_IMAGE=wud-custom:latest
EOF

echo "Keys generated successfully!"
echo "  - .env        (for docker-compose)"

