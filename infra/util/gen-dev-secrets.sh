#!/usr/bin/env bash
# Gera senhas aleatórias para o ambiente de desenvolvimento em infra/secrets/dev/.
# Não sobrescreve arquivos que já existem. Os secrets NÃO vão para o git.
set -e
# Uso: gen-dev-secrets.sh            -> infra/secrets/dev
#      gen-dev-secrets.sh /secrets   -> diretório informado (servidor remoto)
case "${1:-dev}" in
  /*) DIR="$1" ;;
  *)  DIR="$(cd "$(dirname "$0")/.." && pwd)/secrets/${1:-dev}" ;;
esac
mkdir -p "$DIR"
gen() { python -c "import secrets; print(secrets.token_urlsafe($1))" 2>/dev/null || python3 -c "import secrets; print(secrets.token_urlsafe($1))"; }
for name in postgres_pass pgadmin_pass pgapp_pass email_pass; do
  [ -f "$DIR/$name" ] || { gen 18 | tr -d '\r\n' > "$DIR/$name"; echo "criado: $name"; }
done
[ -f "$DIR/django_secret_key" ] || { gen 50 | tr -d '\r\n' > "$DIR/django_secret_key"; echo "criado: django_secret_key"; }
echo "Secrets em: $DIR"
