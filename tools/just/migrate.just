set positional-arguments
set shell := ["bash", "-cue"]

root_dir := `git rev-parse --show-toplevel`
backend_dir := root_dir / "components/backend"
migrations_dir := backend_dir / "internal/db/migrations"

default:
    just --list --unsorted -f "{{source_file()}}"

# Show usage examples for migrate commands.
[group('migrate')]
help:
    #!/usr/bin/env bash
    bold="\033[1m"
    dim="\033[2m"
    cyan="\033[36m"
    reset="\033[0m"

    echo ""
    echo -e "  ${bold}Migration Commands${reset}"
    echo -e "  ${dim}Need an empty database: ATLAS_DEV_URL if set, else a temporary${reset}"
    echo -e "  ${dim}Postgres server started for the run (no running stack needed)${reset}"
    echo ""
    echo -e "  ${cyan}just migrate::diff${reset} <name>"
    echo -e "  ${dim}Write a new migration for the changes in db/schema${reset}"
    echo -e "  ${dim}e.g. just migrate::diff add_team_size${reset}"
    echo ""
    echo -e "  ${cyan}just migrate::hash${reset}"
    echo -e "  ${dim}Rewrite atlas.sum after editing a migration by hand${reset}"
    echo ""
    echo -e "  ${cyan}just migrate::check${reset}"
    echo -e "  ${dim}Fail if a migration is missing or atlas.sum is wrong; changes no file${reset}"
    echo ""

# Write a new migration for the changes in db schema, e.g. `just migrate::diff add_team_size`.
[group('migrate')]
diff name:
    "{{just_executable()}}" --justfile "{{source_file()}}" write "{{migrations_dir}}" "{{name}}"

# Rewrite `atlas.sum` after editing a migration by hand.
[group('migrate')]
hash:
    cd "{{backend_dir}}" && go run ./cmd/migrations hash -dir "{{migrations_dir}}"

# Fail if a migration is missing or `atlas.sum` is wrong.
[group('migrate')]
check:
    #!/usr/bin/env bash
    set -euo pipefail
    copy=$(mktemp -d)
    trap 'rm -rf "$copy"' EXIT
    if [ -d "{{migrations_dir}}" ]; then
        cp -R "{{migrations_dir}}/." "$copy/"
    fi

    before=$(ls -A "$copy")

    "{{just_executable()}}" --justfile "{{source_file()}}" write "$copy" ci_check
    if [ "$(ls -A "$copy")" != "$before" ]; then
        echo "ERROR: A migration is missing. Run 'just migrate::diff <name>'." >&2
        exit 1
    fi

# Write a migration named `name` into `dir`. Uses the empty database at
# `ATLAS_DEV_URL`, or else starts a temporary Postgres server that listens only
# on a Unix socket in a temporary folder, and deletes it afterwards.
[private]
write dir name:
    #!/usr/bin/env bash
    set -euo pipefail
    dir="$1"
    name="$2"
    mkdir -p "$dir"
    write_migration() {
        (cd "{{backend_dir}}" && go run ./cmd/migrations diff -schema ./db/schema -dir "$dir" -dev-url "$1" "$name")
    }

    if [ -n "${ATLAS_DEV_URL:-}" ]; then
        write_migration "$ATLAS_DEV_URL"
        exit
    fi

    tmp=$(mktemp -d)
    trap 'pg_ctl stop --pgdata "$tmp/data" --mode immediate --silent >/dev/null 2>&1 || true; rm -rf "$tmp"' EXIT

    initdb --pgdata "$tmp/data" --username postgres --auth trust \
        --encoding UTF8 --locale C --no-sync >/dev/null
    # -h '': no TCP listener. -k: socket in the temporary folder. -F: no fsync.
    if ! pg_ctl start --pgdata "$tmp/data" --wait --silent --log "$tmp/server.log" \
        --options "-h '' -k '$tmp' -F"; then
        cat "$tmp/server.log" >&2
        exit 1
    fi

    write_migration "postgres://postgres@/postgres?host=$tmp&sslmode=disable&search_path=public"
