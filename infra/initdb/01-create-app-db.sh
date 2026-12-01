#!/bin/bash
# Executado pelo container do PostgreSQL apenas na PRIMEIRA inicialização
# (quando o diretório de dados está vazio). Cria o usuário e o banco da aplicação
# usando a senha guardada no Docker secret pgapp_pass.
set -e

APP_PASS="$(cat "$PG_APP_PASSWORD_FILE")"

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" <<-EOSQL
	CREATE USER ${PG_APP_USER} WITH PASSWORD '${APP_PASS}' CREATEDB;
	CREATE DATABASE ${PG_APP_DB} OWNER ${PG_APP_USER};
	GRANT ALL PRIVILEGES ON DATABASE ${PG_APP_DB} TO ${PG_APP_USER};
EOSQL

echo "Banco '${PG_APP_DB}' e usuário '${PG_APP_USER}' criados."
