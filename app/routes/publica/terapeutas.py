
from pathlib import Path

from flask import (
    abort,
    current_app,
    render_template,
    send_file,
    session,
    url_for,
)
from app.extensions import db

from app.models import (
    Terapeuta,
    TerapeutaArquivada,
    AcessoTerapeuta,
    CatalogoAtendimento,
    Ensaio,
    Administrador,
    Cliente,
)

from app.routes.publica import publica_bp


# ==================================================
# CARREGAMENTO DOS TERAPEUTAS
# ==================================================

def carregar_terapeutas():
    terapeutas = (
        Terapeuta.query
        .filter_by(ativo=True)
        .order_by(Terapeuta.nome)
        .all()
    )

    acessos = {
        acesso.terapeuta_id: acesso
        for acesso in AcessoTerapeuta.query.filter(
            AcessoTerapeuta.terapeuta_id.in_(
                [terapeuta.id for terapeuta in terapeutas]
            )
        ).all()
    } if terapeutas else {}

    for terapeuta in terapeutas:
        acesso = acessos.get(terapeuta.id)
        terapeuta.presenca = acesso.presenca if acesso else "fora"

        terapeuta.foto_perfil_publica_site = (
            terapeuta.foto_perfil
            if terapeuta.foto_perfil_publica
            else None
        )

        terapeuta.foto_apresentacao_publica_site = (
            terapeuta.foto_apresentacao
            if terapeuta.foto_apresentacao_publica
            else None
        )

    return terapeutas


# ==================================================
# CATÁLOGO DE ATENDIMENTOS
# ==================================================

def carregar_catalogo_atendimentos():
    return [
        atendimento.valor
        for atendimento in (
            CatalogoAtendimento.query
            .order_by(CatalogoAtendimento.ordem)
            .all()
        )
    ]

# ==================================================
# VERIFICAÇÃO DE ACESSO ÀS FOTOS PRIVADAS
# ==================================================

# ==================================================
# VERIFICAÇÃO DE ACESSO ÀS FOTOS PRIVADAS
# ==================================================


def pode_ver_fotos_privadas(terapeuta):

    paciente_id = session.get("paciente_id")

    if not paciente_id:
        return False

    paciente = Cliente.query.filter_by(
        id=paciente_id,
        ativo=True,
    ).first()

    return paciente is not None



# ==================================================
# CARREGAMENTO DAS FOTOGRAFIAS DO ENSAIO
# ==================================================

def carregar_fotografias_ensaio(terapeuta):

    ensaios = (
        Ensaio.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(Ensaio.chave)
        .all()
    )

    pode_ver_privadas = pode_ver_fotos_privadas(terapeuta)

    fotografias_validas = []

    for ensaio in ensaios:

        for foto in ensaio.fotografias or []:

            if not isinstance(foto, dict):
                continue

            caminho = foto.get("foto", "")

            if not caminho:
                continue

            caminho_foto = Path(caminho)

            if (
                caminho_foto.is_absolute()
                or ".." in caminho_foto.parts
                or caminho_foto.parts[:4] != (
                    "img",
                    "terapeutas",
                    "cadastradas",
                    terapeuta.id,
                )
            ):
                continue

            publica = foto.get("publica", True)

            if not publica and not pode_ver_privadas:
                continue

            if publica:
                arquivo = (
                    Path(current_app.static_folder)
                    / caminho_foto
                )

                if not arquivo.is_file():
                    continue

                foto_url = url_for(
                    "static",
                    filename=caminho,
                )

            else:
                foto_url = url_for(
                    "publica.foto_ensaio_privada",
                    terapeuta_id=terapeuta.id,
                    filename=caminho_foto.name,
                )

            fotografias_validas.append({
                **foto,
                "url": foto_url,
            })

    return sorted(
        fotografias_validas,
        key=lambda foto: foto.get("ordem", 0)
    )


# ==================================================
# PÁGINA DE TODAS AS TERAPEUTAS
# ==================================================

@publica_bp.route("/terapeutas")
def terapeutas_pro():

    terapeutas = carregar_terapeutas()
    catalogo_atendimentos = carregar_catalogo_atendimentos()

    return render_template(
        "pages/profissionais.html",
        title="Nossas Profissionais",
        terapeutas=terapeutas,
        catalogo_atendimentos=catalogo_atendimentos,
    )


# ==================================================
# PERFIL INDIVIDUAL DA TERAPEUTA
# ==================================================

@publica_bp.route("/terapeutas/<string:terapeuta_id>")
def perfil_terapeuta(terapeuta_id):

   # Buscar terapeuta ativa
    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True,
    ).first()

# Se não estiver ativa, buscar entre as arquivadas
    if terapeuta is None:
        terapeuta = db.session.get(
        TerapeutaArquivada,
        terapeuta_id,
    )

    if terapeuta is None:
        abort(404)

    ensaio = (
        Ensaio.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(Ensaio.chave)
        .first()
    )

    fotografias = carregar_fotografias_ensaio(terapeuta)

    outras_terapeutas = [
        item
        for item in carregar_terapeutas()
        if item.id != terapeuta_id
    ]

    return render_template(
        "pages/perfil_terapeuta.html",
        title=terapeuta.get(
            "nome",
            "Perfil da terapeuta",
        ),
        terapeuta=terapeuta,
        ensaio=ensaio,
        fotografias=fotografias,
        outras_terapeutas=outras_terapeutas,
        catalogo_atendimentos=carregar_catalogo_atendimentos(),
    )

# ==================================================
# ACESSO PROTEGIDO ÀS FOTOS PRIVADAS
# ==================================================

@publica_bp.route(
    "/fotos-exclusivas/<string:terapeuta_id>/<string:filename>"
)
def foto_ensaio_privada(terapeuta_id, filename):

    # Acesso de paciente
    paciente_id = session.get("paciente_id")
    paciente = None

    if paciente_id:
        paciente = Cliente.query.filter_by(
            id=paciente_id,
            ativo=True,
        ).first()

    # Acesso administrativo
    admin_id = session.get("admin_id")
    administrador = None

    if admin_id:
        administrador = db.session.get(
            Administrador,
            admin_id,
        )

        if administrador and not administrador.ativo:
            administrador = None

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True,
    ).first()

    if terapeuta is None:
        abort(404)

    # Validar autorização
    autorizado = paciente is not None

    if administrador is not None:

        if administrador.perfil == "central":
            autorizado = True

        elif (
            administrador.perfil == "responsavel_unidade"
            and administrador.unidade_id == terapeuta.unidade_id
        ):
            autorizado = True

    if not autorizado:
        abort(403)

    # Validar o nome do arquivo
    if filename in ("", ".", ".."):
        abort(404)

    ensaios = Ensaio.query.filter_by(
        terapeuta_id=terapeuta.id
    ).all()

    foto_cadastrada = False

    for ensaio in ensaios:

        for foto in ensaio.fotografias or []:

            if not isinstance(foto, dict):
                continue

            caminho = foto.get("foto", "")

            if (
                not foto.get("publica", True)
                and Path(caminho).name == filename
                and Path(caminho).parts[:4] == (
                    "img",
                    "terapeutas",
                    "cadastradas",
                    terapeuta_id,
                )
            ):
                foto_cadastrada = True
                break

        if foto_cadastrada:
            break

    if not foto_cadastrada:
        abort(404)

    # Localização segura da cópia privada
    pasta_privada = (
        Path(current_app.root_path)
        / "fotos_exclusivas"
        / terapeuta_id
    ).resolve()

    arquivo = (pasta_privada / filename).resolve()

    if (
        arquivo.parent != pasta_privada
        or not arquivo.is_file()
    ):
        abort(404)

    return send_file(
        arquivo,
        mimetype="image/jpeg",
        conditional=True,
    )
