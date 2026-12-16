
from pathlib import Path

from flask import (
    abort,
    current_app,
    render_template,
)

from app.models import (
    Terapeuta,
    AcessoTerapeuta,
    CatalogoAtendimento,
    Ensaio,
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
# CARREGAMENTO DAS FOTOGRAFIAS DO ENSAIO
# ==================================================

def carregar_fotografias_ensaio(terapeuta):

    ensaio = (
        Ensaio.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(Ensaio.chave)
        .first()
    )

    if ensaio is not None:

        fotografias = ensaio.fotografias or []
        fotografias_validas = []

        for foto in fotografias:

            if not isinstance(foto, dict):
                continue

            if not foto.get("publica", True):
                continue

            caminho = foto.get("foto", "")

            if not caminho:
                continue

            arquivo = Path(current_app.static_folder) / caminho

            if arquivo.is_file():
                fotografias_validas.append(foto)

        return sorted(
            fotografias_validas,
            key=lambda foto: foto.get("ordem", 0)
        )

    # Compatibilidade com terapeutas sem registro de ensaio.
    foto_principal = (
        terapeuta.get("foto_perfil")
        or terapeuta.get("foto_apresentacao")
        or ""
    )

    if not foto_principal:
        return []

    caminho_foto = Path(foto_principal)
    partes = caminho_foto.parts

    if (
        len(partes) < 3
        or partes[0] != "img"
        or partes[1] != "terapeutas"
    ):
        return []

    pasta_terapeuta = partes[2]

    pasta_ensaio = (
        Path(current_app.static_folder)
        / "img"
        / "terapeutas"
        / pasta_terapeuta
        / "ensaio"
    )

    if not pasta_ensaio.exists() or not pasta_ensaio.is_dir():
        return []

    extensoes = {".jpg", ".jpeg", ".png", ".webp"}

    arquivos = sorted(
        [
            arquivo
            for arquivo in pasta_ensaio.iterdir()
            if (
                arquivo.is_file()
                and arquivo.suffix.lower() in extensoes
            )
        ],
        key=lambda arquivo: arquivo.name.lower(),
    )

    fotografias = []

    for ordem, arquivo in enumerate(arquivos, start=1):

        fotografias.append({
            "foto": (
                f"img/terapeutas/{pasta_terapeuta}"
                f"/ensaio/{arquivo.name}"
            ),
            "descricao": (
                arquivo.stem
                .replace("_", " ")
                .replace("-", " ")
                .title()
            ),
            "ordem": ordem,
            "publica": True,
        })

    return fotografias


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

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True,
    ).first()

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
