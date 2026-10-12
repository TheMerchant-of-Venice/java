#!/bin/bash
set -euo pipefail

DB_USER='java_user'
DB_NAME='java_db'
DB_PASS='1111'

sudo -u postgres psql -v ON_ERROR_STOP=1 \
  -v usr="$DB_USER" -v pw="$DB_PASS" -v db="$DB_NAME" <<'SQL'
CREATE ROLE :"usr" LOGIN PASSWORD :'pw';
CREATE DATABASE :"db" OWNER :"usr";

\connect :"db"

GRANT ALL ON SCHEMA public TO :"usr";
SQL
