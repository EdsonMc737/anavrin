
import secrets
from functools import wraps

from flask import abort, redirect, request, session, url_for


from app.extensions import db
from app.models import (
    Administrador,
    HistoricoAtividade,
    Terapeuta,
    TerapeutaArquivada,
)


def administrador_logado():
    return bool(session.get("admin_id"))


def buscar_administrador_logado():
    admin_id = session.get("admin_id")

    if not admin_id:
        return None

    administrador = db.session.get(Administrador, admin_id)

    if administrador is None or not administrador.ativo:
        return None

    return administrador


def registrar_atividade(
    acao,
    descricao,
    terapeuta_id=None,
    terapeuta_nome=None,
):
    administrador = buscar_administrador_logado()

    atividade = HistoricoAtividade(
        administrador_id=administrador.id if administrador else None,
        administrador_nome=administrador.nome if administrador else "Sistema",
        acao=acao,
        descricao=descricao,
        terapeuta_id=terapeuta_id,
        terapeuta_nome=terapeuta_nome,
    )

    db.session.add(atividade)


def administrador_eh_central():
    administrador = buscar_administrador_logado()

    return (
        administrador is not None
        and administrador.perfil == "central"
    )


def administrador_eh_responsavel():
    administrador = buscar_administrador_logado()

    return (
        administrador is not None
        and administrador.perfil == "responsavel_unidade"
        and administrador.unidade_id is not None
    )


def verificar_acesso_terapeuta(terapeuta):
    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    if administrador.perfil == "central":
        return

    if administrador.perfil == "responsavel_unidade":
        if terapeuta.unidade_id != administrador.unidade_id:
            abort(404)
        return

    abort(403)


def verificar_acesso_terapeuta_arquivada(terapeuta):
    verificar_acesso_terapeuta(terapeuta)


def login_obrigatorio(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        administrador = buscar_administrador_logado()

        if administrador is None:
            session.clear()
            return redirect(url_for("admin.login"))

        return func(*args, **kwargs)

    return wrapper


def validar_csrf():
    token_formulario = request.form.get("csrf_token", "")
    token_sessao = session.get("csrf_token", "")

    if (
        not token_formulario
        or not token_sessao
        or not secrets.compare_digest(token_formulario, token_sessao)
    ):
        abort(400)


def consulta_terapeutas_nao_arquivadas():
    ids_arquivadas = db.session.query(TerapeutaArquivada.id)

    return Terapeuta.query.filter(~Terapeuta.id.in_(ids_arquivadas))

def admin_context():
    if "csrf_token" not in session:
        session["csrf_token"] = secrets.token_urlsafe(32)

    return {
        "csrf_token": session["csrf_token"],
        "admin_nome": session.get("admin_nome"),
        "administrador": buscar_administrador_logado(),
    }
