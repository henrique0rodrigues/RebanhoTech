# Infraestrutura Docker (projetosd)

O RebanhoTech roda sobre a infraestrutura **projetosd_docker_2026** da disciplina (Sistemas Distribuídos I).

| Serviço (`docker-compose.yml`) | Função | Endereço |
|---|---|---|
| `projetosd_db` | PostgreSQL 14 (dados em `.data/pgdata`) | `localhost:15433` (dev) |
| `pgadmin` | Interface web do banco | https://adm.projetosd.local |
| `web` | Django (RebanhoTech) | https://projetosd.local, https://www.projetosd.local |
| `web` (API REST) | `/api/anuncios/`, `/api/animais/`, `/api/estatisticas/` | https://api.projetosd.local |
| `proxy` | Nginx: HTTP→HTTPS e roteamento por subdomínio | https://status.projetosd.local |
| `ssl` | Certificados (CA local em dev, Let's Encrypt em prod) | — |

As senhas **não ficam no código**. Ficam em arquivos (*Docker secrets*) no `SECRETS_DIR`, montados em `/run/secrets/` e lidos pelo `settings.py` via variáveis `*_FILE`.

---

## Servidor local

**1. Arquivo hosts.** Edite como administrador: no Windows `C:\Windows\System32\drivers\etc\hosts`, no Linux/Mac `/etc/hosts`.
```
127.0.0.1   projetosd.local
127.0.0.1   www.projetosd.local
127.0.0.1   api.projetosd.local
127.0.0.1   adm.projetosd.local
127.0.0.1   status.projetosd.local
```

**2. Subir os serviços**
```bash
cp .env.dev .env
bash infra/util/gen-dev-secrets.sh        # gera as senhas em infra/secrets/dev/
docker compose up -d --build
docker ps                                  # postgres, pgadmin, web, ssl, proxy
```
O passo `sh init_db.sh` dos slides é **automático** aqui: na primeira subida, o Postgres executa `infra/initdb/01-create-app-db.sh`, que cria o usuário e o banco `projetosd`. O `web` roda `migrate` e `collectstatic` sozinho.

**3. Banco e usuário administrador**
```bash
docker exec -it web python manage.py makemigrations   # deve dizer "No changes detected"
docker exec -it web python manage.py migrate
docker exec -it web python manage.py createsuperuser
docker exec -it web python manage.py popular_banco    # opcional: dados de exemplo (admin / admin123)
```

**4. Certificado autoassinado.** Importe `.data/ssl/certs/ca.pem` como **Autoridade** confiável:
- Chrome/Edge no Windows: `certutil -user -addstore Root .data\ssl\certs\ca.pem`, ou pelo menu Configurações → Segurança → Gerenciar certificados → Autoridades → Importar
- Firefox: Configurações → Certificados → Autoridades → Importar → "Confiar para identificar sites"

**5. pgAdmin** (https://adm.projetosd.local)
- Login: o `PGADMIN_DEFAULT_EMAIL` do `.env` + a senha em `infra/secrets/dev/pgadmin_pass`
- O servidor "RebanhoTech (projetosd_db)" já vem cadastrado. A senha do banco está em `infra/secrets/dev/pgapp_pass`.

**6. Depuração no VS Code.** Executar → Iniciar a Depuração (F5) → "Debug projetosd.local". O `debugpy` escuta na porta 3000 do container `web`.

---

## Servidor remoto (VM na nuvem)

1. Crie a VM (GCP, AWS, Azure...) e marque **permitir tráfego HTTP e HTTPS**. Instale Docker e git.
2. Gere a chave: `ssh-keygen -t rsa -f projetosd.pem -C <seu_usuario> -b 2048`. Cole o conteúdo de `projetosd.pem.pub` em *Chaves SSH* da instância. O `*.pem` fica na raiz do projeto e está no `.gitignore`.
3. Aponte o DNS do domínio do grupo (e os subdomínios `www`, `adm`, `api` e `status`) para o IP externo da VM.
4. Na VM:
```bash
ssh -i projetosd.pem <usuario>@<ip-da-vm>
git clone <url-do-repo> && cd rebanhotech       # depois: git pull
cp .env.prod .env                               # ajuste DOMAIN_NAME e os caminhos /mnt/data/...
sudo bash infra/util/gen-dev-secrets.sh /secrets
docker compose -f docker-compose.yml up -d --build
```
Use `-f docker-compose.yml` no servidor para **não** aplicar o `docker-compose.override.yml`, que expõe as portas de desenvolvimento (banco, pgAdmin, debug). Em produção (`IS_PRODUCTION=1`), o `web` usa o Gunicorn (`gunicorn-cfg.py`) e o `ssl` emite o certificado pelo Let's Encrypt.

---

## Comandos úteis

```bash
docker compose logs -f web                 # logs do Django
docker exec web python manage.py test      # testes (no PostgreSQL)
docker exec -it postgres psql -U postgres -d projetosd
docker compose down                        # para tudo (os dados continuam em .data/)
```
