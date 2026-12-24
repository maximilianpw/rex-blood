#!/bin/sh
# Runs a Rex server apart from the one you work in, to try rex-blood on. Ctrl+C stops it and deletes what it wrote.
set -eu
command -v rex > /dev/null || { echo "test-server.sh needs the rex command." >&2; exit 1; }

dir=$(mktemp -d /tmp/rex-test.XXXXXX)
server=
stop() {
  trap '' INT TERM HUP
  { kill "$server"; wait "$server"; } 2> /dev/null || :
  rm -rf "$dir"
}
trap stop EXIT
trap exit INT TERM HUP

mkdir -p "$dir/home" "$dir/run/rex"
address=unix://$dir/run/rex/server.sock
# Without REX_RUNTIME_DIR a Rex server uses /run/user/UID/rex, whatever XDG_RUNTIME_DIR says.
env -i PATH="$PATH" HOME="$dir/home" XDG_RUNTIME_DIR="$dir/run" REX_RUNTIME_DIR="$dir/run/rex" REX_SERVER="$address" \
  LANG=C.UTF-8 rex server run --listen "$address" --log-level warn &
server=$!
until [ -S "$dir/run/rex/server.sock" ]; do kill -0 "$server"; sleep 0.1; done

cat << END
A test server runs at $address until you press Ctrl+C.
To open a window on it, run this in another terminal, in the shell of nix develop:

  XDG_CONFIG_HOME=$dir/config XDG_STATE_HOME=$dir/state XDG_DATA_HOME=$dir/data \\
    blood run --dev rex.app.main -- --server $address

END
wait "$server"
