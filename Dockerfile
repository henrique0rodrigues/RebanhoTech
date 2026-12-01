# Imagem oficial leve do Python
FROM python:3.11-slim

# Evita geração de arquivos .pyc e ativa logs em tempo real
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080

WORKDIR /app

# Instala dependências do sistema necessárias para PostgreSQL (caso precise)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq5 \
    && rm -rf /var/lib/apt/lists/*

# Instala dependências Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copia o código do projeto
COPY . .

# Coleta arquivos estáticos para o WhiteNoise servir em produção
RUN python manage.py collectstatic --noinput

# Expõe a porta padrão do Cloud Run
EXPOSE 8080

# Executa migrações (se banco configurado) e inicia o servidor Gunicorn na porta $PORT
CMD ["sh", "-c", "python manage.py migrate --noinput && exec gunicorn --bind :$PORT --workers 2 --threads 4 --timeout 0 setup.wsgi:application"]
