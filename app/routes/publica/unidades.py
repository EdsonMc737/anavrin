
# ==========================================================
# ROTAS PÚBLICAS DE UNIDADES
# ==========================================================

from flask import render_template

from app.routes.publica import publica_bp
from app.routes.publica.terapeutas import carregar_terapeutas


# ==========================================================
# PÁGINA DE UNIDADES
# ==========================================================

@publica_bp.route("/unidades")
def unidades():

    # Carrega as terapeutas para utilização no layout da página.
    outras_terapeutas = carregar_terapeutas()

    # Renderiza a página com as informações das unidades.
    return render_template(
        "pages/unidades.html",
        title="Nossas Unidades | Anavrin",
        outras_terapeutas=outras_terapeutas,
    )
