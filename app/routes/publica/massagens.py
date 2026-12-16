
# ==========================================================
# ROTAS PÚBLICAS DE MASSAGENS E EXPERIÊNCIAS
# ==========================================================

from flask import render_template

from app.routes.publica import publica_bp

# Reutiliza as funções já existentes no módulo de terapeutas.
from app.routes.publica.terapeutas import (
    carregar_catalogo_atendimentos,
    carregar_terapeutas,
)


# ==========================================================
# PÁGINA DE MASSAGENS E EXPERIÊNCIAS
# ==========================================================

@publica_bp.route("/massagens")
def massagens():

    # Carrega os tipos de atendimento cadastrados no sistema.
    catalogo_atendimentos = carregar_catalogo_atendimentos()

    # Carrega as terapeutas ativas e seus dados públicos.
    terapeutas = carregar_terapeutas()

    # Organiza as terapeutas conforme os atendimentos oferecidos.
    terapeutas_por_atendimento = {}

    for atendimento in catalogo_atendimentos:

        terapeutas_por_atendimento[atendimento] = [
            terapeuta
            for terapeuta in terapeutas
            if atendimento in (terapeuta.tipos_atendimento or [])
        ]

    # Renderiza a página de massagens e experiências.
    return render_template(
        "pages/massagens.html",
        title="Massagens e Experiências | Anavrin",
        catalogo_atendimentos=catalogo_atendimentos,
        terapeutas=terapeutas,
        outras_terapeutas=terapeutas,
        terapeutas_por_atendimento=terapeutas_por_atendimento,
    )
