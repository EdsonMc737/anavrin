
from pathlib import Path
from datetime import date

from flask import (
    Blueprint,
    abort,
    current_app,
    flash,
    redirect,
    render_template,
    request,
    session,
    url_for,
)

from app.models import (
    Terapeuta,
    CatalogoAtendimento,
    Ensaio,
    AcessoTerapeuta,
    AcessoCliente,
    HistoricoPresencaTerapeuta,
    Agendamento,
)

from werkzeug.security import check_password_hash, generate_password_hash


home_bp = Blueprint("home", __name__)


# ==================================================
# CARREGAMENTO DOS DADOS PELO POSTGRESQL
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

    return terapeutas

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

    # Se existe registro no banco, verificar quais fotos existem.
    if ensaio is not None:

        fotografias = ensaio.fotografias or []
        fotografias_validas = []

        for foto in fotografias:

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
        })

    return fotografias


# ==================================================
# PÁGINA INICIAL
# ==================================================

@home_bp.route("/")
def home_index():

    terapeutas = carregar_terapeutas()

    return render_template(
        "pages/index.html",
        title="Home Page",
        terapeutas=terapeutas,
    )


# ==================================================
# PÁGINA DE TODAS AS TERAPEUTAS
# ==================================================

@home_bp.route("/terapeutas")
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

@home_bp.route("/terapeutas/<string:terapeuta_id>")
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


# ==================================================
# PÁGINA DE MASSAGENS E EXPERIÊNCIAS
# ==================================================

@home_bp.route("/massagens")
def massagens():

    catalogo_atendimentos = carregar_catalogo_atendimentos()
    terapeutas = carregar_terapeutas()

    terapeutas_por_atendimento = {}

    for atendimento in catalogo_atendimentos:

        terapeutas_por_atendimento[atendimento] = [
            terapeuta
            for terapeuta in terapeutas
            if atendimento in (terapeuta.tipos_atendimento or [])
        ]

    return render_template(
        "pages/massagens.html",
        title="Massagens e Experiências | Anavrin",
        catalogo_atendimentos=catalogo_atendimentos,
        terapeutas=terapeutas,
        outras_terapeutas=terapeutas,
        terapeutas_por_atendimento=terapeutas_por_atendimento,
        
    )


# ==================================================
# PÁGINA DE UNIDADES
# ==================================================

@home_bp.route("/unidades")
def unidades():

    outras_terapeutas = carregar_terapeutas()

    return render_template(
        "pages/unidades.html",
        title="Nossas Unidades | Anavrin",
        outras_terapeutas=outras_terapeutas,
    )

# ==================================================
# ÁREA DA TERAPEUTA
# ==================================================

@home_bp.route("/area-terapeuta", methods=["GET", "POST"])
def area_terapeuta_login():
    if request.method == "POST":
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        acesso = AcessoTerapeuta.query.filter_by(email=email).first()

        if not acesso or not check_password_hash(acesso.senha_hash, senha):
            flash("E-mail ou senha inválidos.", "danger")
            return redirect(url_for("home.area_terapeuta_login"))

        terapeuta = Terapeuta.query.filter_by(
            id=acesso.terapeuta_id,
            ativo=True
        ).first()

        if not terapeuta:
            flash("Acesso indisponível. Entre em contato com a administração.", "danger")
            return redirect(url_for("home.area_terapeuta_login"))

        session.pop("admin_id", None)
        session.pop("admin_nome", None)

        session["terapeuta_id"] = terapeuta.id
        session["terapeuta_nome"] = terapeuta.nome

        return redirect(url_for("home.area_terapeuta_painel"))

    return render_template(
        "pages/area_terapeuta_login.html",
        title="Área da Terapeuta | Anavrin",
    )
@home_bp.route("/area-terapeuta/sair")
def area_terapeuta_logout():
    session.pop("terapeuta_id", None)
    session.pop("terapeuta_nome", None)

    flash("Você saiu da sua área com segurança.", "success")

    return redirect(url_for("home.area_terapeuta_login"))

@home_bp.route("/area-terapeuta/painel")
def area_terapeuta_painel():
    terapeuta_id = session.get("terapeuta_id")

    if not terapeuta_id:
        return redirect(url_for("home.area_terapeuta_login"))

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True
    ).first()

    if not terapeuta:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)
        flash("Acesso indisponível. Faça login novamente.", "danger")
        return redirect(url_for("home.area_terapeuta_login"))

    acesso = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta.id
    ).first()

    if not acesso:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)
        return redirect(url_for("home.area_terapeuta_login"))

    historico_presenca = (
        HistoricoPresencaTerapeuta.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(HistoricoPresencaTerapeuta.registrado_em.desc())
        .limit(30)
        .all()
    )
    agendamentos = (
        Agendamento.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )
    hoje = date.today()

    agendamentos_hoje = [
        a for a in agendamentos
        if a.data == hoje and a.status != "cancelado"
    ]

    proximos_agendamentos = [
        a for a in agendamentos
        if a.data > hoje and a.status != "cancelado"
    ]
    print(
        "DEBUG AGENDA:",
        repr(terapeuta.id),
        Agendamento.query.filter_by(terapeuta_id=terapeuta.id).count(),
        len(agendamentos)
    )

    return render_template(
        "pages/area_terapeuta_painel.html",
        title="Meu Painel | Anavrin",
        terapeuta=terapeuta,
        acesso=acesso,
        agendamentos=agendamentos,
        agendamentos_hoje=agendamentos_hoje,
        proximos_agendamentos=proximos_agendamentos,
        historico_presenca=historico_presenca,
    )

@home_bp.route("/area-terapeuta/presenca", methods=["POST"])
def alterar_presenca():
    terapeuta_id = session.get("terapeuta_id")

    if not terapeuta_id:
        return redirect(url_for("home.area_terapeuta_login"))

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True
    ).first()

    if not terapeuta:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)
        return redirect(url_for("home.area_terapeuta_login"))

    acesso = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta.id
    ).first()

    if not acesso:
        return redirect(url_for("home.area_terapeuta_login"))

    nova_presenca = request.form.get("presenca")

    if nova_presenca not in ("dentro", "fora"):
        abort(400)

    # Não registra novamente se a presença já estiver nesse estado.
    if nova_presenca == acesso.presenca:
        flash("Sua presença já está registrada dessa forma.", "info")
        return redirect(url_for("home.area_terapeuta_painel"))

    from datetime import datetime
    from app import db

    agora = datetime.now()

    acesso.presenca = nova_presenca
    acesso.ultima_alteracao_presenca = agora

    registro = HistoricoPresencaTerapeuta(
        terapeuta_id=terapeuta.id,
        presenca=nova_presenca,
        registrado_em=agora
    )

    db.session.add(registro)
    db.session.commit()

    flash("Sua presença foi atualizada com sucesso.", "success")

    return redirect(url_for("home.area_terapeuta_painel"))

@home_bp.route("/acesso")
def acesso():
    return render_template(
        "pages/acesso.html",
        title="Acesso | Anavrin"
    )
@home_bp.route("/area-paciente")
def area_paciente():
    return render_template(
        "pages/area_paciente.html",
        title="Área do Paciente | Anavrin"
    )
@home_bp.route("/area-paciente/login", methods=["GET", "POST"])
def area_paciente_login():
    if request.method == "POST":
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        acesso = AcessoCliente.query.filter_by(email=email).first()

        if not acesso or not check_password_hash(acesso.senha_hash, senha):
            flash("E-mail ou senha inválidos.", "danger")
            return redirect(url_for("home.area_paciente_login"))

        if not acesso.email_verificado:
            flash(
                "Seu e-mail ainda não foi verificado.",
                "warning"
            )
            return redirect(url_for("home.area_paciente_login"))

        cliente = acesso.cliente

        if not cliente or not cliente.ativo:
            flash("Acesso indisponível.", "danger")
            return redirect(url_for("home.area_paciente_login"))

        session.pop("admin_id", None)
        session.pop("admin_nome", None)
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)

        session["paciente_id"] = cliente.id
        session["paciente_nome"] = cliente.nome

        return redirect(url_for("home.area_paciente"))

    return render_template(
        "pages/login_paciente.html",
        title="Login do Paciente | Anavrin"
    )