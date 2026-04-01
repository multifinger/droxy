# Proxy

Traefik-based reverse proxy for local development. Routes HTTPS traffic to Docker containers using domain-based rules configured entirely via Docker labels on each project.

## Setup

**1. Create the shared Docker network** (once, system-wide):
```bash
docker network create proxy
```

**2. Start the proxy:**
```bash
docker-compose up -d
```

**3. Add local DNS entries** to `/etc/hosts` for each project domain:
```
127.0.0.1 myproject.my
```

## Connecting a project

In the project's `docker-compose.yml`, attach the container to the `proxy` network and add Traefik labels:

```yaml
services:
  nginx:
    networks:
      - proxy
    labels:
      - "traefik.enable=true"
      - "traefik.http.routers.myproject.rule=Host(`myproject.my`)"
      - "traefik.http.routers.myproject.entrypoints=websecure"
      - "traefik.http.routers.myproject.tls=true"
      - "traefik.http.services.myproject.loadbalancer.server.port=80"

networks:
  proxy:
    external: true
```

Replace `myproject` with a unique name and `myproject.my` with the desired domain. Traefik picks up the container automatically — no changes to this repo required.

> **TLS:** Traefik uses a built-in self-signed certificate. Browsers will show a security warning on first visit — add a permanent exception to proceed.

## Dashboard

Traefik dashboard is available at `http://localhost:8080` while the proxy is running. Use it to inspect active routers, services, and middleware.

## Commands

```bash
docker-compose up -d      # start in background
docker-compose down       # stop
docker-compose logs -f    # tail logs
```
