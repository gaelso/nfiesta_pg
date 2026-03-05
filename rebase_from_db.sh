#!/usr/bin/env bash
# =============================================================================
# rebase_from_db.sh
#
# Generates a fresh base install script  nfiesta--<VERSION>.sql  by:
#   1. Creating a temporary PostgreSQL database
#   2. Setting up required roles, schemas and dependency extensions
#   3. Installing nfiesta at BASE_VERSION and upgrading to TARGET_VERSION
#   4. Detaching all extension member objects so pg_dump emits full DDL
#   5. Running pg_dump --schema-only on the nfiesta schema
#   6. Post-processing: replacing the concrete schema name with @extschema@
#      and stripping pg_dump noise (\restrict, SET ..., etc.)
#   7. Dropping the temporary database
#
# Usage:
#   ./rebase_from_db.sh
#
#   TARGET_VERSION defaults to the value of default_version in nfiesta.control
#
# Prerequisites:
#   - psql / pg_dump accessible in PATH (or set PSQL / PG_DUMP env vars)
#   - The nfiesta extension (+ deps) must already be installed via `make install`
#   - Roles adm_nfiesta, app_nfiesta, app_nfiesta_mng either exist already
#     or the current user is a superuser (the script creates them if absent)
#
# Output:
#   nfiesta--<TARGET_VERSION>.sql in the repo root
# =============================================================================

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------
PSQL=(${PSQL:-sudo -u postgres psql})
PG_DUMP=(${PG_DUMP:-sudo -u postgres pg_dump})

# Target version — read from nfiesta.control
TARGET_VERSION=$(grep -E '^default_version' "$REPO_ROOT/nfiesta.control" \
    | sed "s/.*=\s*'\(.*\)'/\1/")

TEMP_DB="nfiesta_rebase_$$"
OUTPUT="${REPO_ROOT}/nfiesta--${TARGET_VERSION}.sql"

echo "==> TARGET_VERSION: $TARGET_VERSION"
echo "==> Temp DB       : $TEMP_DB"
echo "==> Output        : $OUTPUT"
echo

# ---------------------------------------------------------------------------
# Cleanup trap
# ---------------------------------------------------------------------------
cleanup() {
    echo
    echo "==> Dropping temporary database $TEMP_DB ..."
    "${PSQL[@]}" -d postgres -c "DROP DATABASE IF EXISTS $TEMP_DB;" 2>/dev/null || true
}
trap cleanup EXIT

# ---------------------------------------------------------------------------
# 1. Create temp DB
# ---------------------------------------------------------------------------
echo "==> Creating database $TEMP_DB ..."
"${PSQL[@]}" -d postgres -c "CREATE DATABASE $TEMP_DB;"

run() {
    "${PSQL[@]}" -v ON_ERROR_STOP=1 -d "$TEMP_DB" "$@"
}

# ---------------------------------------------------------------------------
# 2. Roles, schemas, dependencies  (idempotent — same pattern as pathfinder)
# ---------------------------------------------------------------------------
echo "==> Setting up roles and schemas ..."
run <<'SQL'
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'adm_nfiesta') THEN
        CREATE ROLE adm_nfiesta NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'app_nfiesta') THEN
        CREATE ROLE app_nfiesta NOLOGIN;
    END IF;
    IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'app_nfiesta_mng') THEN
        CREATE ROLE app_nfiesta_mng NOLOGIN;
    END IF;
END $$;

GRANT app_nfiesta TO adm_nfiesta;
GRANT app_nfiesta TO app_nfiesta_mng;

CREATE SCHEMA IF NOT EXISTS sdesign AUTHORIZATION adm_nfiesta;
GRANT USAGE ON SCHEMA sdesign TO app_nfiesta;
GRANT ALL   ON SCHEMA sdesign TO adm_nfiesta;

CREATE SCHEMA IF NOT EXISTS nfiesta AUTHORIZATION adm_nfiesta;
GRANT USAGE ON SCHEMA nfiesta TO app_nfiesta;
GRANT ALL   ON SCHEMA nfiesta TO adm_nfiesta;
SQL


# ---------------------------------------------------------------------------
# 3. Dependency extensions
# ---------------------------------------------------------------------------
echo "==> Installing dependency extensions ..."
run <<'SQL'
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS plpython3u;
CREATE EXTENSION IF NOT EXISTS htc SCHEMA public;
CREATE EXTENSION IF NOT EXISTS nfiesta_sdesign SCHEMA sdesign;
SQL

# ---------------------------------------------------------------------------
# 4. Install nfiesta at TARGET_VERSION
# ---------------------------------------------------------------------------
echo "==> Installing nfiesta $TARGET_VERSION ..."
run -c "CREATE EXTENSION nfiesta SCHEMA nfiesta VERSION '$TARGET_VERSION';"

# ---------------------------------------------------------------------------
# 5. Detach all member objects from the extension
#    (so pg_dump emits CREATE TABLE / CREATE FUNCTION / ... instead of
#     just CREATE EXTENSION)
# ---------------------------------------------------------------------------
echo "==> Detaching extension member objects from pg_catalog ..."
run <<'SQL'
DO $$
DECLARE
    r record;
    ext_oid oid;
BEGIN
    SELECT oid INTO ext_oid FROM pg_extension WHERE extname = 'nfiesta';

    FOR r IN
        SELECT classid, objid, objsubid
        FROM   pg_depend
        WHERE  deptype    = 'e'
          AND  refobjid   = ext_oid
    LOOP
        DELETE FROM pg_depend
        WHERE  classid  = r.classid
          AND  objid    = r.objid
          AND  objsubid = r.objsubid
          AND  deptype  = 'e'
          AND  refobjid = ext_oid;
    END LOOP;

    -- Remove extension record itself so pg_dump doesn't emit CREATE EXTENSION
    DELETE FROM pg_extension WHERE oid = ext_oid;
END $$;
SQL

# ---------------------------------------------------------------------------
# 6. pg_dump — full schema-only DDL, piped directly into post-processing
# ---------------------------------------------------------------------------
echo "==> Running pg_dump and post-processing SQL ..."
"${PG_DUMP[@]}" \
    -d "$TEMP_DB" \
    -n nfiesta \
    --schema-only \
| sed \
    -e 's/\\restrict[[:space:]][^[:space:]]*//' \
    -e 's/\\unrestrict[[:space:]][^[:space:]]*//' \
    -e '/^-- Dumped from database/d' \
    -e '/^-- Dumped by pg_dump/d' \
    -e '/^SET statement_timeout/d' \
    -e '/^SET lock_timeout/d' \
    -e '/^SET idle_in_transaction/d' \
    -e '/^SET client_encoding/d' \
    -e '/^SET standard_conforming/d' \
    -e '/^SELECT pg_catalog.set_config/d' \
    -e '/^SET check_function_bodies/d' \
    -e '/^SET xmloption/d' \
    -e '/^SET client_min_messages/d' \
    -e '/^SET row_security/d' \
    > "$OUTPUT"

# ---------------------------------------------------------------------------
# 6b. Append static data (číselníky) — c_phase_estimate_type, c_estimate_type
# ---------------------------------------------------------------------------
echo "==> Appending static data ..."
cat >> "$OUTPUT" <<'COMMENT'

-- insert static data 
COMMENT

"${PSQL[@]}" -d "$TEMP_DB" -At <<'SQL' >> "$OUTPUT"
SELECT
    'INSERT INTO nfiesta.c_phase_estimate_type (id, label, description) VALUES' || E'\n' ||
    string_agg(
        format('(%s, %L, %L)', id, label, description),
        ',' || E'\n'
        ORDER BY id
    ) || ';'
FROM nfiesta.c_phase_estimate_type;
SQL

printf '\n' >> "$OUTPUT"

"${PSQL[@]}" -d "$TEMP_DB" -At <<'SQL' >> "$OUTPUT"
SELECT
    'INSERT INTO nfiesta.c_estimate_type (id, label, description) VALUES' || E'\n' ||
    string_agg(
        format('(%s, %L, %L)', id, label, description),
        ',' || E'\n'
        ORDER BY id
    ) || ';'
FROM nfiesta.c_estimate_type;
SQL

printf '\n' >> "$OUTPUT"

# ---------------------------------------------------------------------------
# 7. Drop temporary database
# ---------------------------------------------------------------------------
cleanup

echo
echo "==> Done: $OUTPUT"
