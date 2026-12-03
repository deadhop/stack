#!/usr/bin/env bash
# Run the payment service against the local regtest stack. Creates a dev
# operator key on first use and writes the dashboard's config.json.
set -euo pipefail
# shellcheck source=scripts/lib.sh
source "$(dirname "$0")/lib.sh"
[ -s "$DEV_DIR/xpub" ] || { echo "run scripts/dev-up.sh first" >&2; exit 1; }

if [ ! -s "$DEV_DIR/operator.nsec" ]; then
  (cd "$ROOT/js/dashboard" && node scripts/keygen.mjs "$DEV_DIR/operator")
fi

# DEADHOP_E2E_ANSWERS=1 builds the test-only feature that writes each puzzle's
# answer to the data directory, for the browser end-to-end tests. Never for real use.
(cd "$ROOT/server" && cargo build --release ${DEADHOP_E2E_ANSWERS:+--features e2e-answers})

# The dashboard learns the server's key once the server has written it.
(
  for _ in $(seq 1 100); do [ -s "$DEV_DIR/server/server.pubkey" ] && break; sleep 0.2; done
  for _ in $(seq 1 100); do [ -s "$DEV_DIR/server/admin.pubkey" ] && break; sleep 0.2; done
  printf '{\n  "serverPubkey": "%s",\n  "adminPubkey": "%s",\n  "relays": ["%s"]\n}\n' \
    "$(cat "$DEV_DIR/server/server.pubkey")" "$(cat "$DEV_DIR/server/admin.pubkey")" "$RELAY_URL" \
    > "$ROOT/js/dashboard/public/config.json"
) &

export DEADHOP_NAME="${DEADHOP_NAME:-deadhop (regtest)}"
export DEADHOP_RELAYS="$RELAY_URL"
export DEADHOP_ELECTRUM="$ELECTRUM_ADDR"
export DEADHOP_NETWORK=regtest
DEADHOP_XPUB="$(cat "$DEV_DIR/xpub")"
export DEADHOP_XPUB
# Operators: the dev key, plus any keys you set in DEADHOP_ADMINS (hex, npub or nprofile).
DEADHOP_ADMINS="$(cat "$DEV_DIR/operator.pubkey")${DEADHOP_ADMINS:+,$DEADHOP_ADMINS}"
export DEADHOP_ADMINS
export DEADHOP_PUBLIC_INVOICING=true
export DEADHOP_POW_BITS="${DEADHOP_POW_BITS:-16}"
export DEADHOP_POLL_SECS="${DEADHOP_POLL_SECS:-2}"
export DEADHOP_DATA_DIR="$DEV_DIR/server"
exec "$ROOT/server/target/release/deadhop"
