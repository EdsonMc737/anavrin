
import os
import re
import getpass
from pathlib import Path

import psycopg
from werkzeug.security import generate_password_hash

BACKUP = Path("/app/backup_banco_antes_recuperacao_20261112.sql")

if not BACKUP.exists():
    raise SystemExit("Arquivo de backup não encontrado.")

linhas = BACKUP.read_text(encoding="utf-8").splitlines()

inicio = next(
    (i for i, linha in enumerate(linhas)
     if linha.startswith("COPY public.administradores ")),
    None
)

if inicio is None:
    raise SystemExit("Seção administradores não encontrada.")

registros = []

for linha in linhas[inicio + 1:]:
    if linha == r"\.":
        break
    campos = re.split(r"\t+", linha)
    if len(campos) != 5:
        raise SystemExit("Registro inesperado. Nenhuma alteração realizada.")
    registros.append(campos)

if len(registros) != 4:
    raise SystemExit(
        f"Esperados 4 administradores; encontrados {len(registros)}."
    )

senha = getpass.getpass("Nova senha do Administrador Principal: ")
confirmacao = getpass.getpass("Confirme a nova senha: ")

if len(senha) < 12 or senha != confirmacao:
    raise SystemExit("Senhas diferentes ou com menos de 12 caracteres.")

# O primeiro registro contém HASH_DA_SENHA no backup.
registros[0][3] = generate_password_hash(senha)

for registro in registros:
    if registro[3] == "HASH_DA_SENHA" or not registro[3].startswith("scrypt:"):
        raise SystemExit("Hash inválido. Nenhuma alteração realizada.")

conexao = psycopg.connect(
    host=os.environ.get("POSTGRES_HOST", "db"),
    port=os.environ.get("POSTGRES_PORT", "5432"),
    dbname=os.environ.get("POSTGRES_DB", "anavrin"),
    user=os.environ.get("POSTGRES_USER", "anavrin"),
    password=os.environ["POSTGRES_PASSWORD"],
)

try:
    with conexao:
        with conexao.cursor() as cursor:
            cursor.execute("SELECT COUNT(*) FROM administradores")
            if cursor.fetchone()[0] != 0:
                raise RuntimeError(
                    "A tabela não está vazia. Operação cancelada."
                )

            for id_, nome, email, senha_hash, ativo in registros:
                cursor.execute(
                    """
                    INSERT INTO administradores
                    (id, nome, email, senha_hash, ativo, perfil, unidade_id)
                    VALUES (%s, %s, %s, %s, %s, 'central', NULL)
                    """,
                    (id_, nome, email, senha_hash, ativo == "t"),
                )

    print("Quatro administradores restaurados com sucesso.")

finally:
    conexao.close()
