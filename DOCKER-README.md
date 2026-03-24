# Authentik Docker Workspace

This repository runs a multi-service local stack with custom local images that include your MITRE's root certificate.

## One Command Setup

From the project root, run:

```bash
./build-images.sh
```

This command will:
1. Generate secrets and image variables into `.env`
2. Build all local custom images from `dockerfiles/`
3. Start the full stack with Docker Compose

**Note:** This can take a while before all images are built and services are healthy.

## Full File Documentation

### Root Files

- **`docker-compose.yml`**
	- Main entrypoint compose file
	- Uses `include:` to load all stack files

- **`docker-compose.authentik.yml`**
	- Authentik identity stack:
		- `postgresql`
		- `server`
		- `worker`
	- Uses `.env` for credentials
	- Uses local-only images (`pull_policy: never`)

- **`docker-compose.storage.yml`**
	- ownCloud service
	- Uses named volume `owncloud_data` mounted at `/mnt/data`
	- Uses local-only image (`pull_policy: never`)

- **`docker-compose.ci-cd.yml`**
	- Jenkins service
	- Uses named volume `jenkins_home`
	- Uses local-only image (`pull_policy: never`)

- **`docker-compose.monitoring.yml`**
	- Monitoring services:
		- Uptime Kuma
		- What's Up Docker
	- Uses local-only images (`pull_policy: never`)

- **`docker-compose.arcane.yml`**
	- Arcane service
	- Uses `.env` secrets for encryption and JWT
	- Uses named volume `arcane_data`
	- Uses local-only image (`pull_policy: never`)

- **`build-images.sh`**
	- Primary automation script
	- Runs `./keys.sh`
	- Builds all custom images with the MITRE certificate
	- Starts all services with `docker compose up -d`

- **`keys.sh`**
	- Generates random secrets:
		- `PG_PASS`
		- `AUTHENTIK_SECRET_KEY`
		- `ARCANE_ENCRYPTION_KEY`
		- `ARCANE_JWT_SECRET_KEY`
	- Writes `.env` with secrets and custom image variables

- **`.env`**
	- Runtime environment for Docker Compose
	- Generated/overwritten by `keys.sh`
	- Includes image names/tags and service secrets

- **`MITRE_BA_ROOT.crt`**
	- Corporate root CA certificate
	- Copied into all custom images during build

- **`DOCKER-README.md`**
	- Operational quick guide for compose usage

- **`.gitignore`**
	- Git ignore rules

### Directories

- **`dockerfiles/`**
	- Custom Dockerfiles for each service image
	- Each Dockerfile adds certificate trust and required tools

- **`certs/`**
	- TLS or service certificate assets used by stack services

- **`custom-templates/`**
	- Authentik custom template overrides

- **`data/`**
	- Authentik data bind mount (`./data:/data`)

- **`projects/`**
	- Host project directory mounted into Arcane

- **`.git/`**
	- Git repository metadata

### dockerfiles Directory Contents

- **`dockerfiles/Dockerfile.authentik`**
	- Custom Authentik image
- **`dockerfiles/Dockerfile.postgres`**
	- Custom PostgreSQL image
- **`dockerfiles/Dockerfile.jenkins`**
	- Custom Jenkins image (includes Java keystore import)
- **`dockerfiles/Dockerfile.arcane`**
	- Custom Arcane image
- **`dockerfiles/Dockerfile.owncloud`**
	- Custom ownCloud image
- **`dockerfiles/Dockerfile.uptime-kuma`**
	- Custom Uptime Kuma image
- **`dockerfiles/Dockerfile.wud`**
	- Custom What's Up Docker image
- **`dockerfiles/README.md`**
	- Detailed custom image build notes

## How to Operate

### Start or rebuild everything

```bash
./build-images.sh
```

### Stop everything

```bash
docker compose down
```

### Check service status

```bash
docker compose ps
```

### Tail logs

```bash
docker compose logs -f
```

## Notes

- All services are configured to use local images only (`pull_policy: never`).
- If an image tag is missing locally, compose will fail until you run `./build-images.sh`.
- Re-run `./build-images.sh` after any certificate or Dockerfile change.
