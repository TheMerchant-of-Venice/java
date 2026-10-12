#!/bin/bash
set -euo pipefail


sudo -u postgres psql -v ON_ERROR_STOP=1 \
  -v usr="$DB_USER" -v pw="$DB_PASS" -v db="$DB_NAME" <<'SQL'
CREATE ROLE :"usr" LOGIN PASSWORD :'pw';
CREATE DATABASE :"db" OWNER :"usr";

\connect :"db"

GRANT ALL ON SCHEMA public TO :"usr";
SQL
