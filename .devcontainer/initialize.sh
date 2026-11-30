#!/usr/bin/env bash
set -euo pipefail

# Ensure we have the root .env file
test -f .env || cp sample-env.txt .env

# Ensure we have the docker-compose customisation file
test -f .devcontainer/docker-compose.personal.yml || cp .devcontainer/docker-compose.personal.template.yml .devcontainer/docker-compose.personal.yml

env_file=.devcontainer/.env
touch "$env_file"

# Expose different ports for each container
if ! grep -q '^DEVSERVER_PORT=' "$env_file"; then
  # Collect ports already claimed by the other worktrees
  used=$(git worktree list --porcelain \
    | sed -n 's/^worktree //p' \
    | while read -r d; do grep -hs '^DEVSERVER_PORT=' "$d/.devcontainer/.env" || true; done \
    | cut -d= -f2)
  port=8001
  while grep -qx "$port" <<<"$used"; do port=$((port + 1)); done
  {
    echo "DEVSERVER_PORT=$port"
    echo "INSTANCE_NAME=$(basename "$PWD")"
  } >> "$env_file"
fi

# Determine the root worktree directory
sed -i '/^WORKTREES_ROOT=/d' "$env_file"
main=$(git worktree list --porcelain | sed -n '1s/^worktree //p')
echo "WORKTREES_ROOT=${WORKTREE_ROOT:-$(dirname "$main")}" >> "$env_file"

sed -i '/^WORKTREE_DIR=/d;/^GIT_COMMON_DIR=/d' "$env_file"
{
  echo "WORKTREE_DIR=$PWD"
  echo "GIT_COMMON_DIR=$(git rev-parse --path-format=absolute --git-common-dir)"
} >> "$env_file"


# Locate the optional personal Tailscale key. HOME may be unset (for example
# in Codespaces), so never dereference it directly under 'set -u'.
config_home="${XDG_CONFIG_HOME:-${HOME:+$HOME/.config}}"
key_file=""
if [ -n "$config_home" ]; then
  key_file="$config_home/devcontainer/tailscale.env"
fi

# --- Opt-in: Tailscale + Caddy -------------------------------------------
if [ -z "$key_file" ] || [ ! -f "$key_file" ] || [ "${DEVCONTAINER_TAILSCALE:-}" = "0" ]; then
  echo "Tailscale not configured, using the plain stack."
  exit 0
fi


# From here on the developer has opted in, so missing pieces are real errors.
suffix="${TS_TAILNET_SUFFIX:-}"
if [ -z "$suffix" ]; then
  if ! command -v tailscale >/dev/null || ! command -v jq >/dev/null; then
    echo "init.sh: need 'tailscale' and 'jq' on the host, or set TS_TAILNET_SUFFIX" >&2
    exit 1
  fi
  suffix="$(tailscale status --json \
    | jq -r '.CurrentTailnet.MagicDNSSuffix // .MagicDNSSuffix')"
fi

# Per-worktree identity, derived from the directory name
name="$(printf '%s' "$(basename "$PWD")" \
  | tr '[:upper:]' '[:lower:]' \
  | tr -cs 'a-z0-9' '-' \
  | sed 's/^-//; s/-$//' \
  | cut -c1-40)"

cat >> "$env_file" <<EOF
TS_HOSTNAME=dev-${name}
TS_FQDN=dev-${name}.${suffix}
EOF

install -m 600 "$key_file" .devcontainer/tailscale.env
# cp .devcontainer/docker-compose.tailscale.yml "$override"
echo "Tailscale enabled at https://dev-${name}.${suffix}"
