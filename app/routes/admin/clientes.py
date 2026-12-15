
import uuid
from datetime import datetime

from flask import (
    abort,
    flash,
    redirect,
    render_template,
    request,
    url_for,
)

from sqlalchemy import or_

from app.extensions import db
from app.models import Cliente, Unidade

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
    validar_csrf,
)

from app.routes.admin import admin_bp


@admin_bp.route("/clientes")
@login_obrigatorio
def clientes():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    consulta = Cliente.query.filter_by(ativo=True)

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    busca = request.args.get("busca", "").strip()

    if busca:
        termo = f"%{busca}%"

        consulta = consulta.filter(
            or_(
                Cliente.nome.ilike(termo),
                Cliente.telefone.ilike(termo)
            )
        )

    lista_clientes = (
        consulta
        .order_by(Cliente.nome.asc())
        .all()
    )

    return render_template(
        "admin/clientes.html",
        clientes=lista_clientes,
        busca=busca,
    )


@admin_bp.route("/clientes/novo", methods=["GET", "POST"])
@login_obrigatorio
def adicionar_cliente():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    if administrador.perfil not in ("central", "responsavel_unidade"):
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
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        data_nascimento_texto = request.form.get(
            "data_nascimento", ""
        ).strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not nome or not telefone:
            flash("Preencha o nome e o telefone do cliente.", "danger")
            return redirect(url_for("admin.adicionar_cliente"))

        if email and (
            "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(url_for("admin.adicionar_cliente"))

        data_nascimento = None

        if data_nascimento_texto:
            try:
                data_nascimento = datetime.strptime(
                    data_nascimento_texto,
                    "%Y-%m-%d"
                ).date()
            except ValueError:
                flash("Informe uma data de nascimento válida.", "danger")
                return redirect(url_for("admin.adicionar_cliente"))

        if administrador.perfil == "responsavel_unidade":
            unidade_id = administrador.unidade_id

            if not unidade_id:
                abort(403)
        else:
            unidade_id = request.form.get("unidade_id", "").strip()

            unidade = db.session.get(Unidade, unidade_id)

            if unidade is None or not unidade.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(url_for("admin.adicionar_cliente"))

        cliente = Cliente(
            id=str(uuid.uuid4()),
            unidade_id=unidade_id,
            nome=nome,
            telefone=telefone,
            email=email or None,
            data_nascimento=data_nascimento,
            observacoes=observacoes or None,
            ativo=True,
        )

        db.session.add(cliente)
        db.session.commit()

        flash("Cliente cadastrado com sucesso!", "success")

        return redirect(url_for("admin.clientes"))

    return render_template(
        "admin/adicionar_cliente.html",
        unidades=unidades,
        administrador=administrador,
    )

# ==================================================
# CRM - CLIENTES ARQUIVADOS
# ==================================================

@admin_bp.route("/clientes/arquivados")
@login_obrigatorio
def clientes_arquivados():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    consulta = Cliente.query.filter_by(ativo=False)

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    lista_clientes = (
        consulta
        .order_by(Cliente.nome.asc())
        .all()
    )

    return render_template(
        "admin/clientes_arquivados.html",
        clientes=lista_clientes,
    )


# ==================================================
# CRM - REATIVAR CLIENTE
# ==================================================

@admin_bp.route(
    "/clientes/<string:cliente_id>/reativar",
    methods=["POST"]
)
@login_obrigatorio
def reativar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
        abort(403)

    validar_csrf()

    cliente.ativo = True
    db.session.commit()

    flash("Cliente reativado com sucesso!", "success")

    return redirect(url_for("admin.clientes_arquivados"))

@admin_bp.route(
    "/clientes/<string:cliente_id>/editar",
    methods=["GET", "POST"]
)
@login_obrigatorio
def editar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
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
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        data_nascimento_texto = request.form.get(
            "data_nascimento", ""
        ).strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not nome or not telefone:
            flash("Preencha o nome e o telefone.", "danger")
            return redirect(
                url_for("admin.editar_cliente", cliente_id=cliente.id)
            )

        if email and (
            "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(
                url_for("admin.editar_cliente", cliente_id=cliente.id)
            )

        data_nascimento = None

        if data_nascimento_texto:
            try:
                data_nascimento = datetime.strptime(
                    data_nascimento_texto,
                    "%Y-%m-%d"
                ).date()
            except ValueError:
                flash("Data de nascimento inválida.", "danger")
                return redirect(
                    url_for("admin.editar_cliente", cliente_id=cliente.id)
                )

        if administrador.perfil == "central":
            unidade_id = request.form.get("unidade_id", "").strip()
            unidade = db.session.get(Unidade, unidade_id)

            if unidade is None or not unidade.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(
                    url_for("admin.editar_cliente", cliente_id=cliente.id)
                )

            cliente.unidade_id = unidade.id

        cliente.nome = nome
        cliente.telefone = telefone
        cliente.email = email or None
        cliente.data_nascimento = data_nascimento
        cliente.observacoes = observacoes or None

        db.session.commit()

        flash("Cliente atualizado com sucesso!", "success")

        return redirect(url_for("admin.clientes"))

    return render_template(
        "admin/editar_cliente.html",
        cliente=cliente,
        unidades=unidades,
        administrador=administrador,
    )

# ==================================================
# CRM - ARQUIVAR CLIENTE
# ==================================================

@admin_bp.route(
    "/clientes/<string:cliente_id>/arquivar",
    methods=["POST"]
)
@login_obrigatorio
def arquivar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
        abort(403)

    validar_csrf()

    cliente.ativo = False
    db.session.commit()

    flash("Cliente arquivado com sucesso!", "success")

    return redirect(url_for("admin.clientes"))