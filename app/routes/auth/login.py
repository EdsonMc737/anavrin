from flask import current_app
from datetime import date, datetime

from flask import (
    abort,
    current_app,
    flash,
    redirect,
    render_template,
    request,
    session,
    url_for,
)

from itsdangerous import (
    URLSafeTimedSerializer,
    SignatureExpired,
    BadSignature,
)

from flask_mail import Message

from werkzeug.security import (
    check_password_hash,
    generate_password_hash,
)

from app.extensions import db, mail

from app.models import (
    Cliente,
    AcessoCliente,
    AcessoTerapeuta,
    Terapeuta,
    Agendamento,
    HistoricoPresencaTerapeuta,
)

from app.routes.auth import auth_bp


# ==================================================
# LOGIN DA TERAPEUTA
# ==================================================

@auth_bp.route("/area-terapeuta", methods=["GET", "POST"])
def area_terapeuta_login():

    if request.method == "POST":
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        acesso = AcessoTerapeuta.query.filter_by(
            email=email
        ).first()

        if not acesso or not check_password_hash(
            acesso.senha_hash,
            senha
        ):
            flash("E-mail ou senha inválidos.", "danger")
            return redirect(url_for("auth.area_terapeuta_login"))

        terapeuta = Terapeuta.query.filter_by(
            id=acesso.terapeuta_id,
            ativo=True
        ).first()

        if not terapeuta:
            flash(
                "Acesso indisponível. Entre em contato com a administração.",
                "danger"
            )
            return redirect(url_for("auth.area_terapeuta_login"))

        session.pop("admin_id", None)
        session.pop("admin_nome", None)

        session["terapeuta_id"] = terapeuta.id
        session["terapeuta_nome"] = terapeuta.nome

        return redirect(
            url_for("auth.area_terapeuta_painel")
        )

    return render_template(
        "pages/area_terapeuta_login.html",
        title="Área da Terapeuta | Anavrin",
    )


# ==================================================
# LOGOUT DA TERAPEUTA
# ==================================================

@auth_bp.route("/area-terapeuta/sair")
def area_terapeuta_logout():

    session.pop("terapeuta_id", None)
    session.pop("terapeuta_nome", None)

    flash(
        "Você saiu da sua área com segurança.",
        "success"
    )

    return redirect(
        url_for("auth.area_terapeuta_login")
    )


# ==================================================
# PÁGINA DE ACESSO
# ==================================================

@auth_bp.route("/acesso")
def acesso():
    return render_template(
        "pages/acesso.html",
        title="Acesso | Anavrin"
    )


# ==================================================
# ENTRADA DA ÁREA DO PACIENTE
# ==================================================

@auth_bp.route("/area-paciente")
def area_paciente():
    return render_template(
        "pages/area_paciente.html",
        title="Área do Paciente | Anavrin"
    )


# ==================================================
# CONFIRMAÇÃO DE E-MAIL DO PACIENTE
# ==================================================

def gerar_token_confirmacao(email):
    serializer = URLSafeTimedSerializer(
        current_app.config["SECRET_KEY"]
    )

    return serializer.dumps(
        email,
        salt="confirmacao-email-paciente"
    )


def enviar_email_confirmacao(email):
    token = gerar_token_confirmacao(email)

    link = url_for(
        "auth.confirmar_email_paciente",
        token=token,
        _external=True
    )

    mensagem = Message(
        subject="Confirme seu e-mail | Anavrin",
        recipients=[email]
    )

    mensagem.body = (
        "Olá!\n\n"
        "Para confirmar seu e-mail e liberar seu acesso à "
        "Área do Paciente Anavrin, clique no link abaixo:\n\n"
        f"{link}\n\n"
        "Este link é válido por 30 minutos.\n\n"
        "Se você não realizou esse cadastro, ignore esta mensagem.\n\n"
        "Anavrin Spa & Bem-Estar"
    )

    mail.send(mensagem)


@auth_bp.route("/area-paciente/confirmar-email/<token>")
def confirmar_email_paciente(token):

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
        return redirect(url_for("auth.area_paciente_login"))

    except BadSignature:
        flash(
            "Link de confirmação inválido.",
            "danger"
        )
        return redirect(url_for("auth.area_paciente_login"))

    acesso = AcessoCliente.query.filter_by(
        email=email
    ).first()

    if not acesso:
        flash("Conta não encontrada.", "danger")
        return redirect(url_for("auth.area_paciente_cadastro"))

    if not acesso.email_verificado:
        acesso.email_verificado = True
        db.session.commit()

    flash(
        "E-mail confirmado com sucesso! Você já pode entrar.",
        "success"
    )

    return redirect(url_for("auth.area_paciente_login"))


# ==================================================
# CADASTRO DO PACIENTE
# ==================================================

@auth_bp.route(
    "/area-paciente/cadastro",
    methods=["GET", "POST"]
)
def area_paciente_cadastro():

    if request.method == "POST":

        nome = request.form.get("nome", "").strip()
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")
        confirmar_senha = request.form.get("confirmar_senha", "")

        if not nome or not telefone or not email or not senha:
            flash("Preencha todos os campos.", "danger")
            return redirect(url_for("auth.area_paciente_cadastro"))

        if senha != confirmar_senha:
            flash("As senhas não coincidem.", "danger")
            return redirect(url_for("auth.area_paciente_cadastro"))

        if len(senha) < 8:
            flash(
                "A senha deve ter pelo menos 8 caracteres.",
                "danger"
            )
            return redirect(url_for("auth.area_paciente_cadastro"))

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
                url_for("auth.area_paciente_cadastro")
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
                url_for("auth.area_paciente_cadastro")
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

            return redirect(
                url_for("auth.area_paciente_login")
            )

        flash(
            "Cadastro criado! Enviamos um link de confirmação "
            "para seu e-mail. Verifique também a caixa de spam.",
            "success"
        )

        return redirect(
            url_for("auth.area_paciente_login")
        )

    return render_template(
        "pages/cadastro_paciente.html",
        title="Cadastro do Paciente | Anavrin"
    )


# ==================================================
# LOGIN DO PACIENTE
# ==================================================

@auth_bp.route(
    "/area-paciente/login",
    methods=["GET", "POST"]
)
def area_paciente_login():

    if request.method == "POST":
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        acesso = AcessoCliente.query.filter_by(
            email=email
        ).first()

        if not acesso or not check_password_hash(
            acesso.senha_hash,
            senha
        ):
            flash("E-mail ou senha inválidos.", "danger")
            return redirect(
                url_for("auth.area_paciente_login")
            )

        if not acesso.email_verificado:
            flash(
                "Seu e-mail ainda não foi verificado.",
                "warning"
            )
            return redirect(
                url_for("auth.area_paciente_login")
            )

        cliente = acesso.cliente

        if not cliente or not cliente.ativo:
            flash("Acesso indisponível.", "danger")
            return redirect(
                url_for("auth.area_paciente_login")
            )

        session.pop("admin_id", None)
        session.pop("admin_nome", None)
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)

        session["paciente_id"] = cliente.id
        session["paciente_nome"] = cliente.nome

        return redirect(
            url_for("auth.painel_paciente")
        )

    return render_template(
        "pages/login_paciente.html",
        title="Login do Paciente | Anavrin"
    )

# ==================================================
# PAINEL DA TERAPEUTA
# ==================================================

@auth_bp.route("/area-terapeuta/painel")
def area_terapeuta_painel():

    terapeuta_id = session.get("terapeuta_id")

    if not terapeuta_id:
        return redirect(url_for("auth.area_terapeuta_login"))

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True
    ).first()

    if not terapeuta:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)

        flash(
            "Acesso indisponível. Faça login novamente.",
            "danger"
        )

        return redirect(url_for("auth.area_terapeuta_login"))

    acesso = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta.id
    ).first()

    if not acesso:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)

        return redirect(url_for("auth.area_terapeuta_login"))

    historico_presenca = (
        HistoricoPresencaTerapeuta.query
        .filter_by(terapeuta_id=terapeuta.id)
        .order_by(
            HistoricoPresencaTerapeuta.registrado_em.desc()
        )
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


# ==================================================
# ALTERAR PRESENÇA DA TERAPEUTA
# ==================================================

@auth_bp.route(
    "/area-terapeuta/presenca",
    methods=["POST"]
)
def alterar_presenca():

    terapeuta_id = session.get("terapeuta_id")

    if not terapeuta_id:
        return redirect(url_for("auth.area_terapeuta_login"))

    terapeuta = Terapeuta.query.filter_by(
        id=terapeuta_id,
        ativo=True
    ).first()

    if not terapeuta:
        session.pop("terapeuta_id", None)
        session.pop("terapeuta_nome", None)

        return redirect(url_for("auth.area_terapeuta_login"))

    acesso = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta.id
    ).first()

    if not acesso:
        return redirect(url_for("auth.area_terapeuta_login"))

    nova_presenca = request.form.get("presenca")

    if nova_presenca not in ("dentro", "fora"):
        abort(400)

    if nova_presenca == acesso.presenca:
        flash(
            "Sua presença já está registrada dessa forma.",
            "info"
        )

        return redirect(
            url_for("auth.area_terapeuta_painel")
        )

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

    flash(
        "Sua presença foi atualizada com sucesso.",
        "success"
    )

    return redirect(
        url_for("auth.area_terapeuta_painel")
    )


# ==========================================================
# PAINEL DO PACIENTE
# ==========================================================
# Exibe os dados do paciente autenticado e seus agendamentos.
# ==========================================================

@auth_bp.route("/area-paciente/painel")
def painel_paciente():

    # Recupera o ID do paciente armazenado na sessão após o login.
    paciente_id = session.get("paciente_id")

    # Se não existir um paciente autenticado, redireciona para o login.
    if not paciente_id:
        flash("Faça login para acessar sua área.", "warning")
        return redirect(url_for("auth.area_paciente_login"))

    # Busca o paciente no banco de dados.
    # O filtro ativo=True impede o acesso de contas inativas.
    paciente = Cliente.query.filter_by(
        id=paciente_id,
        ativo=True
    ).first()

    # Se o paciente não for encontrado ou estiver inativo,
    # remove os dados da sessão e solicita um novo login.
    if not paciente:
        session.pop("paciente_id", None)
        session.pop("paciente_nome", None)

        flash(
            "Acesso indisponível. Faça login novamente.",
            "warning"
        )

        return redirect(url_for("auth.area_paciente_login"))

    # Busca todos os agendamentos vinculados ao paciente.
    # Os resultados são organizados por data e horário.
    agendamentos = (
        Agendamento.query
        .filter_by(cliente_id=paciente.id)
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    # Monta um conjunto com os IDs das terapeutas
    # relacionadas aos agendamentos encontrados.
    # O conjunto evita IDs duplicados.
    terapeutas_ids = {
        agendamento.terapeuta_id
        for agendamento in agendamentos
    }

    # Busca no banco somente as terapeutas necessárias.
    # Se não houver agendamentos, utiliza uma lista vazia.
    terapeutas = (
        Terapeuta.query
        .filter(Terapeuta.id.in_(terapeutas_ids))
        .all()
        if terapeutas_ids else []
    )

    # Cria um dicionário para localizar rapidamente
    # uma terapeuta pelo seu ID.
    terapeutas_por_id = {
        terapeuta.id: terapeuta
        for terapeuta in terapeutas
    }

    # Renderiza o template do painel do paciente,
    # enviando os dados necessários para a página.
    return render_template(
        "pages/painel_paciente.html",
        title="Minha Área | Anavrin",
        paciente=paciente,
        agendamentos=agendamentos,
        terapeutas_por_id=terapeutas_por_id
    )




