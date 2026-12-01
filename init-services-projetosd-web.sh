#!/bin/sh
# Script de inicialização do serviço "web" (chamado pelo docker-compose).
set -e

python manage.py migrate --noinput
python manage.py collectstatic --noinput

case "$IS_PRODUCTION" in
  1|true|True|yes)
    exec gunicorn --config gunicorn-cfg.py setup.wsgi:application ;;
  *)
    exec python manage.py runserver 0.0.0.0:8000 ;;
esac
