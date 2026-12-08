#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

jar=build/fuentes/Acun-948.jar
state="${XDG_STATE_HOME:-$HOME/.local/state}/miceforce"
mongo=miceforce-local-mongo

if [[ ! -f "$jar" ]]; then
    printf 'Falta %s. Compila el proyecto con Maven primero.\n' "$jar" >&2
    exit 1
fi

if ! podman container exists "$mongo"; then
    printf 'No existe el contenedor local de MongoDB (%s).\n' "$mongo" >&2
    exit 1
fi
if [[ $(podman inspect --format '{{.State.Running}}' "$mongo") != true ]]; then
    podman start "$mongo"
fi

if ! mariadb-admin --no-defaults --socket="$state/mysql.sock" -uroot ping --silent >/dev/null 2>&1; then
    if ! systemctl --user is-active --quiet miceforce-mariadb.service; then
        systemd-run --user --unit=miceforce-mariadb --property=Restart=on-failure \
            /usr/bin/mariadbd --no-defaults --datadir="$state/mysql" \
            --socket="$state/mysql.sock" --pid-file="$state/mysql.pid" \
            --bind-address=127.0.0.1 --port=3306 --log-error="$state/mysql.log"
    fi
fi

for attempt in {1..20}; do
    if mariadb-admin --no-defaults --socket="$state/mysql.sock" -uroot ping --silent >/dev/null 2>&1 \
        && podman exec "$mongo" mongosh --quiet --eval 'quit(db.runCommand({ping: 1}).ok ? 0 : 1)' >/dev/null 2>&1; then
        mkdir -p logs data/state
        printf 'Arrancando MiceForce en 127.0.0.1:4747. Pulsa Ctrl+C para detenerlo.\n'
        exec java -Dmiceforce.bindAddress=127.0.0.1 -jar "$jar"
    fi
    sleep 1
done

printf 'MariaDB o MongoDB no respondieron. Revisa %s/mysql.log y podman logs %s.\n' "$state" "$mongo" >&2
exit 1
