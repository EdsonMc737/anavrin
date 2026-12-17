
FROM python:3.14-slim

WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    FLASK_DEBUG=0 \
    POETRY_VIRTUALENVS_CREATE=false \
    POETRY_NO_INTERACTION=1

# Instala o Poetry
RUN pip install --no-cache-dir poetry==2.5.3

# Copia os arquivos de dependências
COPY pyproject.toml poetry.lock ./

# Instala as dependências de produção
RUN poetry install --only main --no-root

# Copia o projeto
COPY . .

# Cria usuário sem privilégios administrativos
RUN useradd --create-home appuser \
    && chown -R appuser:appuser /app

USER appuser

EXPOSE 5000

CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--access-logfile", "-", "--error-logfile", "-", "run:app"]
