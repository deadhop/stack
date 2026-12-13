# The variables are for the scripts that source this file.
# shellcheck shell=bash disable=SC2034
# Shared helpers for the local regtest development stack.
# Everything these scripts create is private to the current user.
umask 077
STACK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# Clone components here with just clone, or explicitly select their directory.
# Never source shell settings from an inferred parent directory.
ROOT="$(cd "${DEADHOP_WORKSPACE:-$STACK}" && pwd)"
COMPOSE="$STACK/dev/docker-compose.yml"
DEV_DIR="$ROOT/data/dev"
RELAY_URL="ws://127.0.0.1:7777"
ELECTRUM_ADDR="127.0.0.1:50001"

# Your local settings (gitignored), read on every run: for example
#   DEADHOP_ADMINS=npub1...        your operator key(s), comma-separated
#   DOCKER_CONTEXT=my-context       which Docker engine runs the stack
if [ -f "$ROOT/.env.local" ]; then
  set -a
  # shellcheck disable=SC1091
  . "$ROOT/.env.local"
  set +a
fi

bcli() {
  docker compose -f "$COMPOSE" exec -T bitcoind \
    bitcoin-cli -regtest -rpcuser=deadhop -rpcpassword=deadhop-dev-only "$@"
}
