
from flask import render_template

from app.routes.publica import publica_bp
from app.routes.publica.terapeutas import carregar_terapeutas


@publica_bp.route("/")
def home_index():
    terapeutas = carregar_terapeutas()

    return render_template(
        "pages/index.html",
        title="Home Page",
        terapeutas=terapeutas,
    )
