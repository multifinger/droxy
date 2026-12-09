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

## Trusted local HTTPS (Linux and macOS)

1. Install [mkcert](https://github.com/FiloSottile/mkcert#installation) (`brew install mkcert` on macOS, or `sudo apt install mkcert` on Debian/Ubuntu). Run the script as your regular user:

   ```bash
   ./renew-local-tls.sh myproject.my
   ```

2. For one-time Traefik setup, copy `traefik.yml` to `~/.config/droxy-local/traefik.yml`. Add the file provider under the existing `providers:` key, alongside `docker:`:

   ```yaml
   file:
     directory: /dynamic
     watch: true
   ```

3. Add these mounts to `docker-compose.override.yml` and run `docker compose up -d`:

   ```yaml
   services:
     traefik:
       volumes:
         - "${HOME}/.config/droxy-local/traefik.yml:/traefik.yml:ro"
         - "${HOME}/.config/droxy-local/dynamic:/dynamic:ro"
         - "${HOME}/.config/droxy-local/certs:/certs:ro"
   ```

The script installs the local mkcert CA and issues a certificate for the domain and its first-level subdomains. To renew it or add another domain, rerun the script with that domain. Traefik reloads the certificate automatically.

## Dashboard

Traefik dashboard is available at `http://localhost:8080` while the proxy is running. Use it to inspect active routers, services, and middleware.

## Commands

```bash
docker-compose up -d      # start in background
docker-compose down       # stop
docker-compose logs -f    # tail logs
```
