# Custom Docker Images with MITRE Root Certificate

This directory contains Dockerfiles for building custom images with the MITRE BA root certificate installed.

## Quick Start

Simply run from the project root:

```bash
./build-images.sh
```

This will build all custom images with the MITRE certificate and start all services.

## Images

All images have been configured to include the MITRE root certificate and necessary tools:

1. **Authentik** (`Dockerfile.authentik`) - Identity provider
   - Base: `ghcr.io/goauthentik/server:2026.2.1`
   - Custom tag: `authentik-custom:2026.2.1`

2. **PostgreSQL** (`Dockerfile.postgres`) - Database
   - Base: `postgres:16-alpine`
   - Custom tag: `postgres-custom:16-alpine`
   - Note: Alpine-based, no Java/keytool

3. **Jenkins** (`Dockerfile.jenkins`) - CI/CD
   - Base: `jenkins/jenkins:lts`
   - Custom tag: `jenkins-custom:lts`
   - Includes Java keystore update

4. **Arcane** (`Dockerfile.arcane`) - Development tool
   - Base: `ghcr.io/getarcaneapp/arcane:latest`
   - Custom tag: `arcane-custom:latest`

5. **OwnCloud** (`Dockerfile.owncloud`) - File storage
   - Base: `owncloud/server:latest`
   - Custom tag: `owncloud-custom:latest`

6. **Uptime Kuma** (`Dockerfile.uptime-kuma`) - Monitoring
   - Base: `louislam/uptime-kuma:1`
   - Custom tag: `uptime-kuma-custom:1`

7. **What's Up Docker** (`Dockerfile.wud`) - Container monitoring
   - Base: `fmartinou/whats-up-docker:latest`
   - Custom tag: `wud-custom:latest`
   - Note: Alpine-based, no Java/keytool

## Manual Build (Advanced)

If you need to build individual images manually:

```bash
docker build -f dockerfiles/Dockerfile.authentik -t authentik-custom:2026.2.1 .
docker build -f dockerfiles/Dockerfile.postgres -t postgres-custom:16-alpine .
docker build -f dockerfiles/Dockerfile.jenkins -t jenkins-custom:lts .
docker build -f dockerfiles/Dockerfile.arcane -t arcane-custom:latest .
docker build -f dockerfiles/Dockerfile.owncloud -t owncloud-custom:latest .
docker build -f dockerfiles/Dockerfile.uptime-kuma -t uptime-kuma-custom:1 .
docker build -f dockerfiles/Dockerfile.wud -t wud-custom:latest .
```

## Certificate Installation

Each Dockerfile:
1. Copies `MITRE_BA_ROOT.crt` to `/usr/local/share/ca-certificates/corp-root-ca.crt`
2. Installs: `ca-certificates`, `openssl`, `curl`, `git`
3. Updates CA certificates with `update-ca-certificates`
4. For Java-based images (Jenkins): Imports cert into Java keystore

## Important Notes

- All docker-compose files are configured with `pull_policy: never` to ensure only local images are used
- Images will not be pulled from upstream registries
- You must run `./build-images.sh` before starting services
- Rebuild images when the MITRE certificate is updated by running `./build-images.sh` again
- **Alpine-based images** (PostgreSQL, WUD) don't include Java, so the keytool command is skipped
- All custom images switch to `root` user for installation, then switch back to the service user
