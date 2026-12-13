# deadhop stack: production compose file, regtest development stack, dev scripts.
# Run `just` to list the tasks.
default:
    @just --list

# Clone the components next to these files, for a standalone development stack
clone:
    for r in server js lnaddr wallet relay; do [ -d "$r" ] || git clone "https://github.com/deadhop/$r.git" "$r"; done

# Start the isolated regtest stack (bitcoind, Fulcrum, private relay) and its two wallets
up:
    scripts/dev-up.sh

# Stop the regtest stack and delete its chain data
down:
    docker compose -f dev/docker-compose.yml down -v

# Build and run the payment service against the regtest stack (needs server/ and js/)
server:
    scripts/dev-server.sh

# Install the JavaScript workspace in js/ (after `just clone`)
install:
    cd js && just install

# Build the dashboard and serve it at http://127.0.0.1:4173 (after `just server` wrote its config)
dashboard:
    cd js && just dashboard

# End-to-end payments on regtest (needs `just up` and `just server` running)
e2e:
    cd js && just e2e

# Pay a regtest invoice: just pay <address> <sats> [blocks]
pay address sats blocks="1":
    scripts/dev-pay.sh {{address}} {{sats}} {{blocks}}

# Both compose files are valid; the scripts pass shellcheck
check:
    docker compose -f compose.yaml config -q
    docker compose -f dev/docker-compose.yml config -q
    shellcheck -x scripts/*.sh

# The prose gate CI runs (needs qc: cargo install --locked --git https://github.com/deadhop/qc --tag v0.1.0)
prose:
    qc prose
