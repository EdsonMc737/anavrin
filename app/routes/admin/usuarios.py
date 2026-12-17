
import uuid
import secrets

from flask import (
    abort,
    flash,
    redirect,
    render_template,
    request,
    url_for,
    session,
)

from sqlalchemy import func

from werkzeug.security import (
    generate_password_hash,
    check_password_hash,
)

from app.extensions import db

from app.models import (
    Administrador,
    Unidade,
    Terapeuta,
    AcessoTerapeuta,
)

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
    validar_csrf,
    administrador_logado,
)

from app.routes.admin import admin_bp


# ============================================================
# GERENCIAMENTO DE ADMINISTRADORES
# ============================================================

@admin_bp.route("/administradores")
@login_obrigatorio
def administradores():
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    lista_administradores = (
        Administrador.query
        .order_by(Administrador.nome.asc())
        .all()
    )

    return render_template(
        "admin/administradores.html",
        administradores=lista_administradores,
        administrador=administrador,
    )


@admin_bp.route("/administradores/adicionar", methods=["GET", "POST"])
@login_obrigatorio
def adicionar_administrador():
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")
        confirmacao = request.form.get("confirmacao", "")
        perfil = request.form.get("perfil", "").strip()
        unidade_id = request.form.get("unidade_id", "").strip()

        destino = url_for("admin.adicionar_administrador")

        if not nome or not email:
            flash("Preencha o nome e o e-mail.", "danger")
            return redirect(destino)

        if len(email) > 255 or "@" not in email or "." not in email.rsplit("@", 1)[-1]:
            flash("Informe um e-mail válido.", "danger")
            return redirect(destino)

        email_existente = Administrador.query.filter(
            func.lower(Administrador.email) == email
        ).first()

        if email_existente:
            flash("Este e-mail já está cadastrado.", "danger")
            return redirect(destino)

        if perfil not in ("central", "responsavel_unidade"):
            flash("Selecione um perfil válido.", "danger")
            return redirect(destino)

        if len(senha) < 12 or len(senha) > 256 or not senha.strip():
            flash("A senha deve ter entre 12 e 256 caracteres.", "danger")
            return redirect(destino)

        if senha != confirmacao:
            flash("As senhas não coincidem.", "danger")
            return redirect(destino)

        unidade_obj = None

        if perfil == "responsavel_unidade":
            unidade_obj = db.session.get(Unidade, unidade_id)

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(destino)

        novo_administrador = Administrador(
            id="ADM-" + uuid.uuid4().hex[:12].upper(),
            nome=nome,
            email=email,
            senha_hash=generate_password_hash(senha),
            perfil=perfil,
            unidade_id=unidade_obj.id if unidade_obj else None,
            ativo=True,
        )

        db.session.add(novo_administrador)
        db.session.commit()

        flash("Administrador cadastrado com sucesso!", "success")

        return redirect(url_for("admin.administradores"))

    return render_template(
        "admin/adicionar_administrador.html",
        unidades=unidades,
        administrador=administrador_logado,
    )


@admin_bp.route(
    "/administradores/<string:administrador_id>/editar",
    methods=["GET", "POST"],
)
@login_obrigatorio
def editar_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        email = request.form.get("email", "").strip().lower()
        perfil = request.form.get("perfil", "").strip()
        unidade_id = request.form.get("unidade_id", "").strip()

        destino = url_for(
            "admin.editar_administrador",
            administrador_id=alvo.id,
        )

        if not nome or not email:
            flash("Preencha o nome e o e-mail.", "danger")
            return redirect(destino)

        if len(email) > 255 or "@" not in email or "." not in email.rsplit("@", 1)[-1]:
            flash("Informe um e-mail válido.", "danger")
            return redirect(destino)

        email_existente = Administrador.query.filter(
            func.lower(Administrador.email) == email,
            Administrador.id != alvo.id,
        ).first()

        if email_existente:
            flash("Este e-mail já está cadastrado.", "danger")
            return redirect(destino)

        if perfil not in ("central", "responsavel_unidade"):
            flash("Selecione um perfil válido.", "danger")
            return redirect(destino)

        if alvo.id == administrador_logado.id and perfil != "central":
            flash(
                "Você não pode retirar seu próprio perfil central.",
                "danger",
            )
            return redirect(destino)

        unidade_obj = None

        if perfil == "responsavel_unidade":
            unidade_obj = db.session.get(Unidade, unidade_id)

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(destino)

        alvo.nome = nome
        alvo.email = email
        alvo.perfil = perfil
        alvo.unidade_id = unidade_obj.id if unidade_obj else None

        db.session.commit()

        flash("Administrador atualizado com sucesso!", "success")

        return redirect(url_for("admin.administradores"))

    return render_template(
        "admin/editar_administrador.html",
        alvo=alvo,
        unidades=unidades,
        administrador=administrador_logado,
    )


@admin_bp.route(
    "/administradores/<string:administrador_id>/redefinir-senha",
    methods=["POST"],
)
@login_obrigatorio
def redefinir_senha_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    validar_csrf()

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    senha = request.form.get("senha", "")
    confirmacao = request.form.get("confirmacao", "")

    if len(senha) < 12 or len(senha) > 256 or not senha.strip():
        flash("A senha deve ter entre 12 e 256 caracteres.", "danger")
        return redirect(url_for("admin.administradores"))

    if senha != confirmacao:
        flash("As senhas não coincidem.", "danger")
        return redirect(url_for("admin.administradores"))

    alvo.senha_hash = generate_password_hash(senha)

    db.session.commit()

    flash(
        f"Senha de {alvo.nome} redefinida com sucesso.",
        "success",
    )

    return redirect(url_for("admin.administradores"))


@admin_bp.route(
    "/administradores/<string:administrador_id>/alternar-status",
    methods=["POST"],
)
@login_obrigatorio
def alternar_status_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    validar_csrf()

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    if alvo.id == administrador_logado.id:
        flash(
            "Você não pode desativar sua própria conta.",
            "danger",
        )
        return redirect(url_for("admin.administradores"))

    alvo.ativo = not alvo.ativo

    db.session.commit()

    if alvo.ativo:
        flash(
            f"Conta de {alvo.nome} reativada com sucesso!",
            "success",
        )
    else:
        flash(
            f"Conta de {alvo.nome} desativada com sucesso!",
            "success",
        )

    return redirect(url_for("admin.administradores"))


# ============================================================
# GERENCIAMENTO DE ACESSOS DAS TERAPEUTAS
# ============================================================

@admin_bp.route("/terapeutas/acessos")
@login_obrigatorio
def terapeutas_acessos():
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    registros = (
        db.session.query(Terapeuta, AcessoTerapeuta)
        .outerjoin(
            AcessoTerapeuta,
            AcessoTerapeuta.terapeuta_id == Terapeuta.id,
        )
        .order_by(Terapeuta.nome.asc())
        .all()
    )

    return render_template(
        "admin/terapeutas_acessos.html",
        registros=registros,
        administrador=administrador,
    )


@admin_bp.route(
    "/terapeutas/acessos/adicionar",
    methods=["GET", "POST"],
)


@login_obrigatorio
def adicionar_acesso_terapeuta():
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    terapeutas = (
        Terapeuta.query
        .filter_by(ativo=True)
        .order_by(Terapeuta.nome.asc())
        .all()
    )

    # Permite receber a terapeuta pela URL.
    terapeuta_id_selecionada = request.args.get(
        "terapeuta_id", ""
    ).strip()

    if request.method == "POST":
        validar_csrf()

        terapeuta_id = request.form.get(
            "terapeuta_id", ""
        ).strip()

        terapeuta_id_selecionada = terapeuta_id

        destino = url_for(
            "admin.adicionar_acesso_terapeuta",
            terapeuta_id=terapeuta_id
        )

        email = request.form.get(
            "email", ""
        ).strip().lower()

        senha = request.form.get("senha", "")
        confirmacao = request.form.get("confirmacao", "")

        terapeuta = db.session.get(Terapeuta, terapeuta_id)

        if terapeuta is None or not terapeuta.ativo:
            flash("Selecione uma terapeuta ativa.", "danger")
            return redirect(destino)

        acesso_existente = db.session.get(
            AcessoTerapeuta,
            terapeuta_id,
        )

        if acesso_existente:
            flash(
                "Esta terapeuta já possui acesso cadastrado.",
                "danger",
            )
            return redirect(destino)

        if (
            not email
            or len(email) > 255
            or "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(destino)

        email_existente = AcessoTerapeuta.query.filter(
            func.lower(AcessoTerapeuta.email) == email
        ).first()

        if email_existente:
            flash(
                "Esse e-mail já está sendo utilizado por outra terapeuta.",
                "danger",
            )
            return redirect(destino)

        if len(senha) < 12 or len(senha) > 256 or not senha.strip():
            flash(
                "A senha deve ter entre 12 e 256 caracteres.",
                "danger",
            )
            return redirect(destino)

        if senha != confirmacao:
            flash("As senhas não coincidem.", "danger")
            return redirect(destino)

        novo_acesso = AcessoTerapeuta(
            terapeuta_id=terapeuta.id,
            email=email,
            senha_hash=generate_password_hash(senha),
            presenca="fora",
        )

        db.session.add(novo_acesso)
        db.session.commit()

        flash(
            f"Acesso de {terapeuta.nome} criado com sucesso!",
            "success",
        )

        return redirect(url_for("admin.terapeutas_acessos"))

    # Só mantém a seleção se a terapeuta estiver na lista de ativas.
    ids_terapeutas_ativas = {
        terapeuta.id for terapeuta in terapeutas
    }

    if terapeuta_id_selecionada not in ids_terapeutas_ativas:
        terapeuta_id_selecionada = ""

    return render_template(
        "admin/adicionar_acesso_terapeuta.html",
        terapeutas=terapeutas,
        administrador=administrador,
        terapeuta_id_selecionada=terapeuta_id_selecionada,
    )


@admin_bp.route(
    "/terapeutas/acessos/<string:terapeuta_id>/editar",
    methods=["GET", "POST"],
)
@login_obrigatorio
def editar_acesso_terapeuta(terapeuta_id):
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    acesso = db.session.get(AcessoTerapeuta, terapeuta_id)

    if acesso is None:
        abort(404)

    if request.method == "POST":
        validar_csrf()

        email = request.form.get("email", "").strip().lower()

        destino = url_for(
            "admin.editar_acesso_terapeuta",
            terapeuta_id=terapeuta_id,
        )

        if (
            not email
            or len(email) > 255
            or "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(destino)

        email_existente = AcessoTerapeuta.query.filter(
            func.lower(AcessoTerapeuta.email) == email,
            AcessoTerapeuta.terapeuta_id != terapeuta_id,
        ).first()

        if email_existente:
            flash(
                "Esse e-mail já está sendo utilizado por outra terapeuta.",
                "danger",
            )
            return redirect(destino)

        acesso.email = email

        db.session.commit()

        flash(
            f"E-mail de acesso de {terapeuta.nome} atualizado com sucesso!",
            "success",
        )

        return redirect(url_for("admin.terapeutas_acessos"))

    return render_template(
        "admin/editar_acesso_terapeuta.html",
        terapeuta=terapeuta,
        acesso=acesso,
        administrador=administrador,
    )


@admin_bp.route(
    "/terapeutas/acessos/<string:terapeuta_id>/redefinir-senha",
    methods=["POST"],
)
@login_obrigatorio
def redefinir_senha_acesso_terapeuta(terapeuta_id):
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    validar_csrf()

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    acesso = db.session.get(AcessoTerapeuta, terapeuta_id)

    if acesso is None:
        abort(404)

    senha = request.form.get("senha", "")
    confirmacao = request.form.get("confirmacao", "")

    if len(senha) < 12 or len(senha) > 256 or not senha.strip():
        flash(
            "A senha deve ter entre 12 e 256 caracteres.",
            "danger",
        )
        return redirect(url_for("admin.terapeutas_acessos"))

    if senha != confirmacao:
        flash("As senhas não coincidem.", "danger")
        return redirect(url_for("admin.terapeutas_acessos"))

    acesso.senha_hash = generate_password_hash(senha)

    db.session.commit()

    flash(
        f"Senha de acesso de {terapeuta.nome} redefinida com sucesso.",
        "success",
    )

    return redirect(url_for("admin.terapeutas_acessos"))


# ============================================================
# LOGIN ADMINISTRATIVO
# ============================================================

@admin_bp.route("/login", methods=["GET", "POST"])
def login():
    if administrador_logado():
        if buscar_administrador_logado():
            return redirect(url_for("admin.dashboard"))

        session.clear()

    if request.method == "POST":
        validar_csrf()

        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        administrador = (
            Administrador.query
            .filter(func.lower(Administrador.email) == email)
            .filter_by(ativo=True)
            .first()
        )

        senha_valida = False

        if administrador and administrador.senha_hash:
            try:
                senha_valida = check_password_hash(
                    administrador.senha_hash,
                    senha,
                )
            except (ValueError, TypeError):
                senha_valida = False

        if administrador and senha_valida:
            session.clear()
            session["admin_id"] = administrador.id
            session["admin_nome"] = administrador.nome or "Administrador"
            session["csrf_token"] = secrets.token_urlsafe(32)

            return redirect(url_for("admin.dashboard"))

        flash("E-mail ou senha incorretos.", "danger")

    return render_template("admin/login.html")


# ============================================================
# LOGOUT ADMINISTRATIVO
# ============================================================

@admin_bp.route("/logout", methods=["POST"])
@login_obrigatorio
def logout():
    validar_csrf()
    session.clear()

    return redirect(url_for("publica.home_index"))
