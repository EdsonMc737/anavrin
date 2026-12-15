from flask import Blueprint

# Blueprint responsável pelas páginas públicas do Anavrin.
publica_bp = Blueprint("publica", __name__)

# Importa os módulos de rotas públicas.
from app.routes.publica import (
    home,
    terapeutas,
    contato,
    massagens,
    unidades,
)

