#!/usr/bin/env bash
set -euo pipefail
umask 077

# The local Compose override mounts these directories into Traefik.
tls_dir="$HOME/.config/droxy-local"
domain="${1:-itnsk.my}"
if (( $# > 1 )) || [[ ! "$domain" =~ ^[a-z0-9]([a-z0-9-]*[a-z0-9])?(\.[a-z0-9]([a-z0-9-]*[a-z0-9])?)+$ ]]; then
    echo "Usage: $0 [domain]" >&2
    exit 2
fi

if ! command -v mkcert >/dev/null; then
    echo 'Install mkcert first (for example, brew install mkcert or apt install mkcert).' >&2
    exit 1
fi

mkdir -p "$tls_dir/certs" "$tls_dir/dynamic"

# mkcert checks whether its CA is already trusted and uses the host's trust stores.
mkcert -install

# Publish the configuration after both certificate files are ready.
cert_dir="$(mktemp -d "$tls_dir/certs/$domain.XXXXXXXX")"
mkcert -cert-file "$cert_dir/cert.pem" -key-file "$cert_dir/key.pem" "$domain" "*.$domain"
container_cert_dir="/certs/${cert_dir##*/}"

config_file="$tls_dir/dynamic/$domain-tls.yml"
if [[ "$domain" == itnsk.my ]]; then
    config_file="$tls_dir/dynamic/itnsk-tls.yml"
fi
staged_config="$(mktemp "$tls_dir/dynamic/.tls.XXXXXXXX")"
trap 'rm -f -- "$staged_config"' EXIT
cat > "$staged_config" <<YAML
tls:
  certificates:
    - certFile: $container_cert_dir/cert.pem
      keyFile: $container_cert_dir/key.pem
YAML
mv -f -- "$staged_config" "$config_file"

echo "Published TLS for $domain and *.$domain. Traefik reloads the file automatically."
