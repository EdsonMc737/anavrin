
from pathlib import Path
from datetime import date
from flask_mail import Message
from app.extensions import mail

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

from itsdangerous import URLSafeTimedSerializer, BadSignature, SignatureExpired

from app.models import (
    Cliente,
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

        # Imagens autorizadas para exibição no site público.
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


def carregar_catalogo_atendimentos():
    return [
        atendimento.valor
        for atendimento in (
            CatalogoAtendimento.query
            .order_by(CatalogoAtendimento.ordem)
            .all()
        )
    ]


def carregar_fotografias_ensaio(terapeuta):

    ensaio = (
        Ensaio.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(Ensaio.chave)
        .first()
    )

    # Se existe registro no banco, exibe apenas fotos públicas.
    if ensaio is not None:

        fotografias = ensaio.fotografias or []
        fotografias_validas = []

        for foto in fotografias:

            if not isinstance(foto, dict):
                continue

            # Fotos antigas sem a chave "publica" continuam públicas.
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
    # Usa os caminhos originais, mesmo que a foto não seja pública,
    # apenas para localizar a pasta antiga do ensaio.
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
# CARREGAMENTO DAS FOTOGRAFIAS DO ENSAIO
# ==================================================


def carregar_fotografias_ensaio(terapeuta):

    ensaio = (
        Ensaio.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(Ensaio.chave)
        .first()
    )

    # Se existe registro no banco, exibe apenas fotos públicas.
    if ensaio is not None:

        fotografias = ensaio.fotografias or []
        fotografias_validas = []

        for foto in fotografias:

            if not isinstance(foto, dict):
                continue

            # Fotos antigas sem a chave "publica" continuam públicas.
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

def gerar_token_confirmacao(email):
    serializer = URLSafeTimedSerializer(
        current_app.config["SECRET_KEY"]
    )
    return serializer.dumps(email, salt="confirmacao-email-paciente")

def enviar_email_confirmacao(email):
    token = gerar_token_confirmacao(email)

    link = url_for(
        "home.confirmar_email_paciente",
        token=token,
        _external=True
    )

    mensagem = Message(
        subject="Confirme seu e-mail | Anavrin",
        recipients=[email]
    )

    mensagem.body = (
        "Olá!\n\n"
        "Para confirmar seu e-mail e liberar seu acesso à Área do Paciente "
        "Anavrin, clique no link abaixo:\n\n"
        f"{link}\n\n"
        "Este link é válido por 30 minutos.\n\n"
        "Se você não realizou esse cadastro, ignore esta mensagem.\n\n"
        "Anavrin Spa & Bem-Estar"
    )
    

    mail.send(mensagem)

@home_bp.route("/area-paciente/confirmar-email/<token>")
def confirmar_email_paciente(token):
    from app import db

    serializer = URLSafeTimedSerializer(
        current_app.config["SECRET_KEY"]
    )

    try:
        email = serializer.loads(
            token,
            salt="confirmacao-email-paciente",
            max_age=1800
        )
    except SignatureExpired:
        flash(
            "O link de confirmação expirou. Solicite um novo.",
            "warning"
        )
        return redirect(url_for("home.area_paciente_login"))
    except BadSignature:
        flash(
            "Link de confirmação inválido.",
            "danger"
        )
        return redirect(url_for("home.area_paciente_login"))

    acesso = AcessoCliente.query.filter_by(email=email).first()

    if not acesso:
        flash("Conta não encontrada.", "danger")
        return redirect(url_for("home.area_paciente_cadastro"))

    if not acesso.email_verificado:
        acesso.email_verificado = True
        db.session.commit()

    flash(
        "E-mail confirmado com sucesso! Você já pode entrar.",
        "success"
    )
    return redirect(url_for("home.area_paciente_login"))

@home_bp.route("/area-paciente/cadastro", methods=["GET", "POST"])
def area_paciente_cadastro():
    from app import db

    if request.method == "POST":
        nome = request.form.get("nome", "").strip()
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")
        confirmar_senha = request.form.get("confirmar_senha", "")

        if not nome or not telefone or not email or not senha:
            flash("Preencha todos os campos.", "danger")
            return redirect(url_for("home.area_paciente_cadastro"))

        if senha != confirmar_senha:
            flash("As senhas não coincidem.", "danger")
            return redirect(url_for("home.area_paciente_cadastro"))

            if len(senha) < 8:
                flash("A senha deve ter pelo menos 8 caracteres.", "danger")
            return redirect(url_for("home.area_paciente_cadastro"))

        acesso_existente = AcessoCliente.query.filter_by(
            email=email
        ).first()

        cliente_existente = Cliente.query.filter(
            db.func.lower(Cliente.email) == email
        ).first()

        if acesso_existente or cliente_existente:
            flash(
                "Este e-mail já está cadastrado. "
                "Se você já é cliente, entre em contato com a Anavrin "
                "para liberar seu acesso com segurança.",
                "danger"
            )
            return redirect(
                url_for("home.area_paciente_cadastro")
            )

        cliente = Cliente(
            nome=nome,
            telefone=telefone,
            email=email,
            ativo=True
        )

        try:
            db.session.add(cliente)
            db.session.flush()

            acesso = AcessoCliente(
                cliente_id=cliente.id,
                email=email,
                senha_hash=generate_password_hash(senha),
                email_verificado=False
            )

            db.session.add(acesso)
            db.session.commit()

        except Exception:
            db.session.rollback()
            current_app.logger.exception(
                "Erro ao criar cadastro de paciente"
            )
            flash(
                "Não foi possível concluir o cadastro. Tente novamente.",
                "danger"
            )
            return redirect(
                url_for("home.area_paciente_cadastro")
            )

        try:
            enviar_email_confirmacao(email)
        except Exception:
            current_app.logger.exception(
                "Erro ao enviar e-mail de confirmação do paciente"
            )
            flash(
                "Cadastro criado, mas não foi possível enviar o e-mail. "
                "Entre em contato com a Anavrin.",
                "warning"
            )
            return redirect(url_for("home.area_paciente_login"))

        flash(
            "Cadastro criado! Enviamos um link de confirmação para seu e-mail. "
            "Verifique também a caixa de spam.",
            "success"
        )

        return redirect(url_for("home.area_paciente_login"))

    return render_template(
        "pages/cadastro_paciente.html",
        title="Cadastro do Paciente | Anavrin"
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

        return redirect(url_for("home.painel_paciente"))

    return render_template(
        "pages/login_paciente.html",
        title="Login do Paciente | Anavrin"
    )


@home_bp.route("/area-paciente/painel")
def painel_paciente():
    paciente_id = session.get("paciente_id")

    if not paciente_id:
        flash("Faça login para acessar sua área.", "warning")
        return redirect(url_for("home.area_paciente_login"))

    paciente = Cliente.query.filter_by(
        id=paciente_id,
        ativo=True
    ).first()

    if not paciente:
        session.pop("paciente_id", None)
        session.pop("paciente_nome", None)
        flash("Acesso indisponível. Faça login novamente.", "warning")
        return redirect(url_for("home.area_paciente_login"))

    agendamentos = (
        Agendamento.query
        .filter_by(cliente_id=paciente.id)
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    terapeutas_ids = {
        agendamento.terapeuta_id
        for agendamento in agendamentos
    }

    terapeutas = (
        Terapeuta.query
        .filter(Terapeuta.id.in_(terapeutas_ids))
        .all()
        if terapeutas_ids else []
    )

    terapeutas_por_id = {
        terapeuta.id: terapeuta
        for terapeuta in terapeutas
    }

    return render_template(
        "pages/painel_paciente.html",
        title="Minha Área | Anavrin",
        paciente=paciente,
        agendamentos=agendamentos,
        terapeutas_por_id=terapeutas_por_id
    )
