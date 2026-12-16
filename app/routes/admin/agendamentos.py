from datetime import datetime

from flask import (
    abort,
    current_app,
    flash,
    jsonify,
    redirect,
    render_template,
    request,
    url_for,
)

from app.extensions import db
from app.models import Agendamento, Cliente, Terapeuta

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
    validar_csrf,
    verificar_acesso_terapeuta,
    registrar_atividade,
)

from app.routes.admin import admin_bp


@admin_bp.route("/agenda")
@login_obrigatorio
def agenda():

    administrador = buscar_administrador_logado()

    consulta_terapeutas = (
        Terapeuta.query
        .filter_by(ativo=True)
    )

    consulta_agendamentos = Agendamento.query

    if administrador.perfil == "responsavel_unidade":
        consulta_terapeutas = consulta_terapeutas.filter_by(
            unidade_id=administrador.unidade_id
        )

        consulta_agendamentos = (
            consulta_agendamentos
            .join(
                Terapeuta,
                Agendamento.terapeuta_id == Terapeuta.id
            )
            .filter(
                Terapeuta.unidade_id == administrador.unidade_id
            )
        )

    elif administrador.perfil != "central":
        abort(403)

    terapeutas = (
        consulta_terapeutas
        .order_by(Terapeuta.nome.asc())
        .all()
    )

    consulta_clientes = Cliente.query.filter_by(ativo=True)

    if administrador.perfil == "responsavel_unidade":
        consulta_clientes = consulta_clientes.filter_by(
            unidade_id=administrador.unidade_id
        )

    clientes = (
        consulta_clientes
        .order_by(Cliente.nome.asc())
        .all()
    )

    agendamentos = (
        consulta_agendamentos
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    return render_template(
        "admin/agenda.html",
        terapeutas=terapeutas,
        agendamentos=agendamentos,
        clientes=clientes,
    )

# ==================================================
# CADASTRAR AGENDAMENTO
# ==================================================

@admin_bp.route("/agenda/novo", methods=["POST"])
@login_obrigatorio
def novo_agendamento():

    validar_csrf()

    try:
        terapeuta_id = request.form.get("terapeuta_id", "").strip()
        cliente_id = request.form.get("cliente_id", "").strip()
        tipo_atendimento = request.form.get("tipo_atendimento", "").strip()

        data = datetime.strptime(
            request.form.get("data", ""),
            "%Y-%m-%d"
        ).date()

        hora_inicio = datetime.strptime(
            request.form.get("hora_inicio", ""),
            "%H:%M"
        ).time()

        hora_fim = datetime.strptime(
            request.form.get("hora_fim", ""),
            "%H:%M"
        ).time()

        status = request.form.get("status", "agendado").strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not all([terapeuta_id, cliente_id, tipo_atendimento]):
            raise ValueError("Preencha todos os campos obrigatórios.")

        if hora_fim <= hora_inicio:
            raise ValueError("O horário final deve ser posterior ao inicial.")

        terapeuta = db.session.get(Terapeuta, terapeuta_id)

        if terapeuta is None or not terapeuta.ativo:
            raise ValueError("Selecione uma terapeuta ativa.")

        verificar_acesso_terapeuta(terapeuta)

        cliente = db.session.get(Cliente, cliente_id)

        if cliente is None or not cliente.ativo:
            raise ValueError("Selecione uma cliente cadastrada e ativa.")

        administrador = buscar_administrador_logado()

        if (
            administrador.perfil == "responsavel_unidade"
            and cliente.unidade_id != administrador.unidade_id
        ):
            abort(403)

        if status not in [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]:
            raise ValueError("Status inválido.")

        agendamento = Agendamento(
            terapeuta_id=terapeuta_id,
            cliente_id=cliente.id,
            cliente_nome=cliente.nome,
            cliente_telefone=cliente.telefone,
            tipo_atendimento=tipo_atendimento,
            data=data,
            hora_inicio=hora_inicio,
            hora_fim=hora_fim,
            status=status,
            observacoes=observacoes or None,
        )

        db.session.add(agendamento)

        registrar_atividade(
            acao="cadastro",
            descricao=f"Agendamento de {cliente.nome} com {terapeuta.nome} cadastrado.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Agendamento cadastrado com sucesso!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception("Erro ao cadastrar agendamento.")
        flash("Não foi possível cadastrar o agendamento.", "danger")

    return redirect(url_for("admin.agenda"))

# ==================================================
# EVENTOS DA AGENDA
# ==================================================

@admin_bp.route("/agenda/eventos")
@login_obrigatorio
def eventos_agenda():

    administrador = buscar_administrador_logado()

    terapeuta_id = request.args.get("terapeuta_id", "").strip()

    consulta = (
        Agendamento.query
        .join(
            Terapeuta,
            Agendamento.terapeuta_id == Terapeuta.id
        )
    )

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter(
            Terapeuta.unidade_id == administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    if terapeuta_id:
        consulta = consulta.filter(
            Agendamento.terapeuta_id == terapeuta_id
        )

    agendamentos = (
        consulta
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    eventos = []

    for agendamento in agendamentos:
        terapeuta = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        eventos.append({
            "id": agendamento.id,
            "title": (
                f"{agendamento.cliente_nome} - "
                f"{terapeuta.nome if terapeuta else 'Terapeuta'}"
            ),
            "start": (
                f"{agendamento.data.isoformat()}T"
                f"{agendamento.hora_inicio.strftime('%H:%M:%S')}"
            ),
            "end": (
                f"{agendamento.data.isoformat()}T"
                f"{agendamento.hora_fim.strftime('%H:%M:%S')}"
            ),
            "color": {
                "agendado": "#3788d8",
                "confirmado": "#198754",
                "realizado": "#6c757d",
                "cancelado": "#dc3545"
            }.get(agendamento.status, "#3788d8"),
            "extendedProps": {
                "cliente_nome": agendamento.cliente_nome,
                "terapeuta": terapeuta.nome if terapeuta else "",
                "terapeuta_id": agendamento.terapeuta_id,
                "telefone": agendamento.cliente_telefone or "",
                "tipo": agendamento.tipo_atendimento,
                "status": agendamento.status,
                "observacoes": agendamento.observacoes or ""
            }
        })

    return jsonify(eventos)

# ==================================================
# EDITAR AGENDAMENTO
# ==================================================

@admin_bp.route("/agenda/<string:agendamento_id>/editar", methods=["POST"])
@login_obrigatorio
def editar_agendamento(agendamento_id):

    validar_csrf()

    try:
        agendamento = db.session.get(Agendamento, agendamento_id)

        if agendamento is None:
            flash("Agendamento não encontrado.", "danger")
            return redirect(url_for("admin.agenda"))

        terapeuta_original = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        if terapeuta_original is None:
            abort(404)

        verificar_acesso_terapeuta(terapeuta_original)

        terapeuta_id = request.form.get("terapeuta_id", "").strip()
        cliente_id = request.form.get("cliente_id", "").strip()
        tipo_atendimento = request.form.get("tipo_atendimento", "").strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not all([terapeuta_id, cliente_id, tipo_atendimento]):
            raise ValueError("Preencha todos os campos obrigatórios.")

        terapeuta = db.session.get(Terapeuta, terapeuta_id)

        if terapeuta is None or not terapeuta.ativo:
            raise ValueError("Selecione uma terapeuta ativa.")

        verificar_acesso_terapeuta(terapeuta)

        cliente = db.session.get(Cliente, cliente_id)

        if cliente is None or not cliente.ativo:
            raise ValueError("Selecione uma cliente cadastrada e ativa.")

        administrador = buscar_administrador_logado()

        if (
            administrador.perfil == "responsavel_unidade"
            and cliente.unidade_id != administrador.unidade_id
        ):
            raise ValueError(
                "Você não tem autorização para selecionar esta cliente."
            )

        data = datetime.strptime(
            request.form.get("data", ""),
            "%Y-%m-%d"
        ).date()

        hora_inicio = datetime.strptime(
            request.form.get("hora_inicio", ""),
            "%H:%M"
        ).time()

        hora_fim = datetime.strptime(
            request.form.get("hora_fim", ""),
            "%H:%M"
        ).time()

        if hora_fim <= hora_inicio:
            raise ValueError("O horário final deve ser posterior ao inicial.")

        status = request.form.get("status", "agendado").strip()

        if status not in [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]:
            raise ValueError("Status inválido.")

        agendamento.terapeuta_id = terapeuta_id
        agendamento.cliente_id = cliente.id
        agendamento.cliente_nome = cliente.nome
        agendamento.cliente_telefone = cliente.telefone
        agendamento.tipo_atendimento = tipo_atendimento
        agendamento.data = data
        agendamento.hora_inicio = hora_inicio
        agendamento.hora_fim = hora_fim
        agendamento.status = status
        agendamento.observacoes = observacoes or None

        registrar_atividade(
            acao="edicao",
            descricao=f"Agendamento de {cliente.nome} com {terapeuta.nome} atualizado.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Agendamento atualizado com sucesso!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception("Erro ao editar agendamento.")
        flash("Não foi possível atualizar o agendamento.", "danger")

    return redirect(url_for("admin.agenda"))

# ==================================================
# ALTERAR STATUS DO AGENDAMENTO
# ==================================================

@admin_bp.route("/agenda/<string:agendamento_id>/status", methods=["POST"])
@login_obrigatorio
def alterar_status_agendamento(agendamento_id):

    validar_csrf()

    try:
        agendamento = db.session.get(Agendamento, agendamento_id)

        if agendamento is None:
            flash("Agendamento não encontrado.", "danger")
            return redirect(url_for("admin.agenda"))

        terapeuta = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        if terapeuta is None:
            abort(404)

        verificar_acesso_terapeuta(terapeuta)

        novo_status = request.form.get("status", "").strip()

        status_validos = [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]

        if novo_status not in status_validos:
            raise ValueError("Status inválido.")

        status_anterior = agendamento.status
        agendamento.status = novo_status

        registrar_atividade(
            acao="edicao",
            descricao=(
                f"Status do agendamento de {agendamento.cliente_nome} "
                f"alterado de {status_anterior} para {novo_status}."
            ),
            terapeuta_id=agendamento.terapeuta_id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Status do agendamento atualizado!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception(
            "Erro ao alterar status do agendamento."
        )
        flash("Não foi possível alterar o status.", "danger")

    return redirect(url_for("admin.agenda"))