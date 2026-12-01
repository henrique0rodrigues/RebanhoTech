# -*- encoding: utf-8 -*-
# Configuração do Gunicorn usada em produção (IS_PRODUCTION=1).
bind = '0.0.0.0:8000'
workers = 2
threads = 4
accesslog = '-'
loglevel = 'info'
capture_output = True
enable_stdio_inheritance = True
