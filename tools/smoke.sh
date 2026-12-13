#!/usr/bin/env bash
# Run with Docker on Linux (including GitHub Actions). Never writes to real saves.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
name="lifecraft-smoke-$$"
image="${LUANTI_IMAGE:-ghcr.io/luanti-org/luanti:5.16.1}"
log="${LIFECRAFT_SMOKE_LOG:-$root/smoke.log}"
cleanup() {
    docker rm -f "$name" >/dev/null 2>&1 || true
    rm -rf "$tmp"
}
trap cleanup EXIT
mkdir -p "$tmp/data/.minetest/games/lifecraft" "$tmp/data/.minetest/worlds/smoke" "$tmp/config"
game="$tmp/data/.minetest/games/lifecraft"
cp "$root/game.conf" "$root/minetest.conf" "$game/"
cp -a "$root/mods" "$game/mods"
cp -a "$root/tools/smoke_mod" "$game/mods/lifecraft_smoke"
cat "$root/minetest.conf" > "$tmp/config/minetest.conf"
printf '\nserver_announce = false\nport = 30000\nmax_users = 1\n' >> "$tmp/config/minetest.conf"
printf 'gameid = lifecraft\nbackend = sqlite3\nplayer_backend = sqlite3\nauth_backend = sqlite3\nmod_storage_backend = sqlite3\n' > "$tmp/data/.minetest/worlds/smoke/world.mt"
# A numeric caller UID may not exist in the image's passwd database.
# Explicitly select the mounted home and data paths instead of relying on
# account lookup; this also keeps the temporary world removable by the caller.
chmod 755 "$tmp" "$tmp/config"
test -w "$tmp/data/.minetest"
test -w "$tmp/data/.minetest/worlds/smoke"
docker pull "$image"
# Run the same disposable world twice; the second boot verifies saved data.
: > "$log"
run_engine() {
    local phase="$1" status
    echo "=== Luanti smoke: $phase ===" | tee -a "$log"
    set +e
    timeout 180s docker run --name "$name" --rm --user "$(id -u):$(id -g)" \
        --network none -e HOME=/var/lib/minetest -e LUANTI_USER_PATH=/var/lib/minetest/.minetest \
        -v "$tmp/data:/var/lib/minetest" -v "$tmp/config:/etc/minetest:ro" \
        "$image" --verbose --config /etc/minetest/minetest.conf --gameid lifecraft --world /var/lib/minetest/.minetest/worlds/smoke 2>&1 | tee -a "$log"
    status=${PIPESTATUS[0]}
    set -e
    if [ "$status" -ne 0 ]; then echo "Luanti exited with status $status"; exit "$status"; fi
    if grep -Eq 'ERROR\[|LIFECRAFT_SMOKE:|AsyncErr:|ModError:' "$log"; then
        echo "Engine reported an error; inspect $log"; exit 1
    fi
}
run_engine "new world"
grep -q 'LIFECRAFT_SMOKE_PASS' "$log" || { echo "First smoke test did not reach completion"; exit 1; }
run_engine "reopen world"
grep -q 'LIFECRAFT_SMOKE_PERSISTENCE_PASS' "$log" || { echo "Persistence checks did not reach completion"; exit 1; }
