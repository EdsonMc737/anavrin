import sys
import uuid
from pathlib import Path
from getpass import getpass

from werkzeug.security import generate_password_hash
from sqlalchemy import func

sys.path.insert(0, str(Path(__file__).resolve().parent))

from app import create_app
from app.extensions import db
from app.models import Administrador


nome = input("Nome do administrador: ").strip()
email = input("E-mail: ").strip().lower()
senha = getpass("Senha: ")
confirmacao = getpass("Confirme a senha: ")

if not nome or not email:
    raise SystemExit("Nome e e-mail são obrigatórios.")

if senha != confirmacao:
    raise SystemExit("As senhas não coincidem.")

if len(senha) < 12:
    raise SystemExit("Use uma senha com pelo menos 12 caracteres.")

app = create_app()

with app.app_context():
    existente = Administrador.query.filter(
        func.lower(Administrador.email) == email
    ).first()

    if existente:
        raise SystemExit("Este e-mail já está cadastrado.")

    administrador = Administrador(
        id="ADM-" + uuid.uuid4().hex[:8].upper(),
        nome=nome,
        email=email,
        senha_hash=generate_password_hash(senha),
        ativo=True
    )

    try:
        db.session.add(administrador)
        db.session.commit()
        print("Administrador cadastrado com sucesso!")
    except Exception:
        db.session.rollback()
        raise