# Docker Compose Services for Authentik Class

Your services have been organized into separate compose files with custom images that include the MITRE BA root certificate.

## Quick Start

To get everything up and running, simply execute:

```bash
./build-images.sh
```

This script will:
1. Build all custom Docker images with the MITRE certificate
2. Start all services with docker-compose

That's it! All services will be running with the MITRE root certificate properly installed.

## Files Structure

- **docker-compose.yml** - Main file that includes all services
- **docker-compose.authentik.yml** - Authentik authentication services (PostgreSQL, Server, Worker)
- **docker-compose.storage.yml** - Storage services (ownCloud)
- **docker-compose.ci-cd.yml** - CI/CD services (Jenkins)
- **docker-compose.monitoring.yml** - Monitoring services (Uptime Kuma, What's Up Docker)
- **docker-compose.arcane.yml** - Docker management UI (Arcane)
- **dockerfiles/** - Custom Dockerfiles with MITRE certificate

## Environment Variables

Environment variables including secrets are automatically generated and stored in:
- `.env` - For Docker Compose
- `.env.fish` - For fish shell (source with: `source .env.fish`)
- `.env.bash` - For bash/zsh (source with: `source .env.bash`)

## Manual Usage (if needed)

### Start all services:
```bash
docker-compose up -d
```

### Start specific service groups:
```bash
# Only Authentik
docker-compose -f docker-compose.authentik.yml up -d

# Only monitoring
docker-compose -f docker-compose.monitoring.yml up -d

# Authentik + monitoring
docker-compose -f docker-compose.authentik.yml -f docker-compose.monitoring.yml up -d
```

### Stop all services:
```bash
docker-compose down
```

### View logs:
```bash
docker-compose logs -f [service_name]
```

### Rebuild images after certificate update:
```bash
./build-images.sh
```

## Port Mappings

- **Authentik**: 9000 (HTTP), 9443 (HTTPS)
- **ownCloud**: 8888
- **Jenkins**: 8081 (UI), 50000 (agents)
- **Uptime Kuma**: 3001
- **What's Up Docker**: 3000
- **Arcane**: 3552

All ports can be customized via environment variables in your `.env` file.

## Custom Images with MITRE Certificate

All Docker images have been customized to include the MITRE BA root certificate. The images are built locally and will not pull from upstream registries. See [dockerfiles/README.md](dockerfiles/README.md) for technical details.
