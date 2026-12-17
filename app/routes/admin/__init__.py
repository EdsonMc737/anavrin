
from flask import Blueprint

# Blueprint central do painel administrativo
admin_bp = Blueprint(
    "admin",
    __name__,
    url_prefix="/admin",
)

# Registro dos módulos administrativos
from app.routes.admin import helpers
from app.routes.admin import dashboard
from app.routes.admin import historico
from app.routes.admin import agendamentos
from app.routes.admin import clientes
from app.routes.admin import terapeutas
from app.routes.admin import usuarios

# Disponibiliza variáveis globais nos templates administrativos
admin_bp.context_processor(helpers.admin_context)
