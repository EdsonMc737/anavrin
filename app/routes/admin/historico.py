
from flask import abort, render_template

from app.extensions import db

from app.models import (
    HistoricoAtividade,
    Terapeuta,
    TerapeutaArquivada,
)

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
)

from app.routes.admin import admin_bp


@admin_bp.route("/historico")
@login_obrigatorio
def historico_atividades():
    administrador = buscar_administrador_logado()

    consulta = HistoricoAtividade.query

    if administrador.perfil == "responsavel_unidade":

        ids_ativas = db.session.query(
            Terapeuta.id
        ).filter_by(
            unidade_id=administrador.unidade_id
        )

        ids_arquivadas = db.session.query(
            TerapeutaArquivada.id
        ).filter_by(
            unidade_id=administrador.unidade_id
        )

        consulta = consulta.filter(
            HistoricoAtividade.terapeuta_id.in_(ids_ativas)
            |
            HistoricoAtividade.terapeuta_id.in_(ids_arquivadas)
        )

    elif administrador.perfil != "central":
        abort(403)

    atividades = (
        consulta
        .order_by(HistoricoAtividade.data_hora.desc())
        .limit(200)
        .all()
    )

    return render_template(
        "admin/historico.html",
        atividades=atividades,
    )
