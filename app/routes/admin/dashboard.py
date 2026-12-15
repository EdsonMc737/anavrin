
from flask import abort, render_template

from sqlalchemy import func

from app.models import (
    Ensaio,
    Terapeuta,
    TerapeutaArquivada,
)

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
    consulta_terapeutas_nao_arquivadas,
)

from app.routes.admin import admin_bp


@admin_bp.route("/")
@login_obrigatorio
def dashboard():
    consulta = consulta_terapeutas_nao_arquivadas()

    administrador = buscar_administrador_logado()

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    # Indicadores de terapeutas
    total = consulta.count()
    ativas = consulta.filter_by(ativo=True).count()
    inativas = consulta.filter_by(ativo=False).count()

    consulta_arquivadas = TerapeutaArquivada.query

    if administrador.perfil == "responsavel_unidade":
        consulta_arquivadas = consulta_arquivadas.filter_by(
            unidade_id=administrador.unidade_id
        )

    arquivadas = consulta_arquivadas.count()

    # Indicadores de ensaios e fotografias
    ensaios = (
        Ensaio.query
        .join(Terapeuta, Ensaio.terapeuta_id == Terapeuta.id)
        .filter(Terapeuta.unidade_id == administrador.unidade_id)
        .all()
        if administrador.perfil == "responsavel_unidade"
        else Ensaio.query.all()
    )

    total_ensaios = len(ensaios)

    total_fotografias = sum(
        len(ensaio.fotografias)
        for ensaio in ensaios
        if isinstance(ensaio.fotografias, list)
    )

    # Quantidade de terapeutas por unidade
    unidade_expr = func.coalesce(
        func.nullif(Terapeuta.unidade, ""),
        "Não informada"
    )

    terapeutas_por_unidade = (
        consulta.with_entities(
            unidade_expr.label("unidade"),
            func.count(Terapeuta.id).label("quantidade")
        )
        .group_by(unidade_expr)
        .order_by(unidade_expr)
        .all()
    )

    return render_template(
        "admin/dashboard.html",
        total=total,
        ativas=ativas,
        inativas=inativas,
        arquivadas=arquivadas,
        total_ensaios=total_ensaios,
        total_fotografias=total_fotografias,
        terapeutas_por_unidade=terapeutas_por_unidade,
    )
