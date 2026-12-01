#!/usr/bin/env python
"""Django's command-line utility for administrative tasks."""
import os
import sys


def main():
    """Run administrative tasks."""
    os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'setup.settings')

    # Depuração remota pelo VS Code (F5 → "Debug projetosd.local"), como na infra projetosd.
    # Ativa só no container de desenvolvimento (DEBUGPY_PORT definido) e só no processo do
    # runserver que atende as requisições (RUN_MAIN é definido pelo autoreloader do Django).
    debugpy_port = os.environ.get('DEBUGPY_PORT')
    if debugpy_port and os.environ.get('RUN_MAIN') and 'runserver' in sys.argv:
        try:
            import debugpy
            debugpy.listen(('0.0.0.0', int(debugpy_port)))
            print(f'debugpy aguardando o VS Code na porta {debugpy_port}', flush=True)
        except Exception as exc:  # não impede o servidor de subir
            print(f'debugpy indisponível: {exc}', flush=True)

    try:
        from django.core.management import execute_from_command_line
    except ImportError as exc:
        raise ImportError(
            "Couldn't import Django. Are you sure it's installed and "
            "available on your PYTHONPATH environment variable? Did you "
            "forget to activate a virtual environment?"
        ) from exc
    execute_from_command_line(sys.argv)


if __name__ == '__main__':
    main()
