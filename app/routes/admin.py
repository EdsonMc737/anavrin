
import uuid
import secrets
from pathlib import Path
from functools import wraps
from datetime import datetime
from sqlalchemy.orm.attributes import flag_modified

from flask import (
    Blueprint,
    current_app,
    abort,
    flash,
    jsonify,
    redirect,
    render_template,
    request,
    session,
    url_for,
)
from sqlalchemy import func, or_
from werkzeug.security import check_password_hash, generate_password_hash
from werkzeug.utils import secure_filename

from app.extensions import db
from app.models import (
    Administrador,
    Terapeuta,
    TerapeutaArquivada,
    CatalogoAtendimento,
    StatusEquipe,
    Ensaio,
     HistoricoAtividade,
    Agendamento,
    Unidade,
    Cliente,
    AcessoTerapeuta,
)


admin_bp = Blueprint("admin", __name__, url_prefix="/admin")


# ==================================================
# AUTENTICAÇÃO
# ==================================================

def administrador_logado():
    return bool(session.get("admin_id"))


def registrar_atividade(
    acao,
    descricao,
    terapeuta_id=None,
    terapeuta_nome=None
):
    administrador = buscar_administrador_logado()

    atividade = HistoricoAtividade(
        administrador_id=administrador.id if administrador else None,
        administrador_nome=administrador.nome if administrador else "Sistema",
        acao=acao,
        descricao=descricao,
        terapeuta_id=terapeuta_id,
        terapeuta_nome=terapeuta_nome,
    )

    db.session.add(atividade)


def buscar_administrador_logado():
    admin_id = session.get("admin_id")

    if not admin_id:
        return None

    administrador = db.session.get(Administrador, admin_id)

    if administrador is None or not administrador.ativo:
        return None

    return administrador

def administrador_eh_central():

    administrador = buscar_administrador_logado()

    return (
        administrador is not None
        and administrador.perfil == "central"
    )

def verificar_acesso_terapeuta(terapeuta):
    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    if administrador.perfil == "central":
        return

    if administrador.perfil == "responsavel_unidade":
        if terapeuta.unidade_id != administrador.unidade_id:
            abort(404)

        return

    abort(403)

def verificar_acesso_terapeuta_arquivada(terapeuta):
    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    if administrador.perfil == "central":
        return

    if administrador.perfil == "responsavel_unidade":
        if terapeuta.unidade_id != administrador.unidade_id:
            abort(404)

        return

    abort(403)


def administrador_eh_responsavel():
    administrador = buscar_administrador_logado()

    return (
        administrador is not None
        and administrador.perfil == "responsavel_unidade"
        and administrador.unidade_id is not None
    )


def login_obrigatorio(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        administrador = buscar_administrador_logado()

        if administrador is None:
            session.clear()
            return redirect(url_for("admin.login"))

        return func(*args, **kwargs)

    return wrapper


# ==================================================
# PROTEÇÃO CSRF
# ==================================================

def validar_csrf():
    token_formulario = request.form.get("csrf_token", "")
    token_sessao = session.get("csrf_token", "")

    if (
        not token_formulario
        or not token_sessao
        or not secrets.compare_digest(token_formulario, token_sessao)
    ):
        abort(400)


@admin_bp.context_processor
def admin_context():
    if "csrf_token" not in session:
        session["csrf_token"] = secrets.token_urlsafe(32)

    return {
        "csrf_token": session["csrf_token"],
        "admin_nome": session.get("admin_nome"),
        "administrador": buscar_administrador_logado(),
    }




# ==================================================
# LOGIN
# ==================================================

@admin_bp.route("/login", methods=["GET", "POST"])
def login():
    if administrador_logado():
        if buscar_administrador_logado():
            return redirect(url_for("admin.dashboard"))

        session.clear()

    if request.method == "POST":
        validar_csrf()

        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")

        administrador = (
            Administrador.query
            .filter(func.lower(Administrador.email) == email)
            .filter_by(ativo=True)
            .first()
        )

        senha_valida = False

        if administrador and administrador.senha_hash:
            try:
                senha_valida = check_password_hash(
                    administrador.senha_hash,
                    senha,
                )
            except (ValueError, TypeError):
                senha_valida = False

        if administrador and senha_valida:
            session.clear()
            session["admin_id"] = administrador.id
            session["admin_nome"] = administrador.nome or "Administrador"
            session["csrf_token"] = secrets.token_urlsafe(32)

            return redirect(url_for("admin.dashboard"))

        flash("E-mail ou senha incorretos.", "danger")

    return render_template("admin/login.html")

# ==================================================
# GERENCIAR ADMINISTRADORES
# ==================================================

@admin_bp.route("/administradores")
@login_obrigatorio
def administradores():
    administrador = buscar_administrador_logado()

    if administrador.perfil != "central":
        abort(403)

    lista_administradores = (
        Administrador.query
        .order_by(Administrador.nome.asc())
        .all()
    )

    return render_template(
        "admin/administradores.html",
        administradores=lista_administradores,
        administrador=administrador,
    )


@admin_bp.route("/administradores/adicionar", methods=["GET", "POST"])
@login_obrigatorio
def adicionar_administrador():
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        email = request.form.get("email", "").strip().lower()
        senha = request.form.get("senha", "")
        confirmacao = request.form.get("confirmacao", "")
        perfil = request.form.get("perfil", "").strip()
        unidade_id = request.form.get("unidade_id", "").strip()

        if not nome or not email:
            flash("Preencha o nome e o e-mail.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        if "@" not in email or "." not in email.rsplit("@", 1)[-1]:
            flash("Informe um e-mail válido.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        email_existente = Administrador.query.filter(
            func.lower(Administrador.email) == email
        ).first()

        if email_existente:
            flash("Este e-mail já está cadastrado.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        if perfil not in ("central", "responsavel_unidade"):
            flash("Selecione um perfil válido.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        if len(senha) < 12 or len(senha) > 256 or not senha.strip():
            flash("A senha deve ter entre 12 e 256 caracteres.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        if senha != confirmacao:
            flash("As senhas não coincidem.", "danger")
            return redirect(url_for("admin.adicionar_administrador"))

        unidade_obj = None

        if perfil == "responsavel_unidade":
            unidade_obj = db.session.get(Unidade, unidade_id)

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(url_for("admin.adicionar_administrador"))

        novo_administrador = Administrador(
            id="ADM-" + uuid.uuid4().hex[:12].upper(),
            nome=nome,
            email=email,
            senha_hash=generate_password_hash(senha),
            perfil=perfil,
            unidade_id=unidade_obj.id if unidade_obj else None,
            ativo=True,
        )

        db.session.add(novo_administrador)
        db.session.commit()

        flash("Administrador cadastrado com sucesso!", "success")

        return redirect(url_for("admin.administradores"))

    return render_template(
        "admin/adicionar_administrador.html",
        unidades=unidades,
        administrador=administrador_logado,
    )

@admin_bp.route(
    "/administradores/<string:administrador_id>/editar",
    methods=["GET", "POST"],
)
@login_obrigatorio

def editar_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        email = request.form.get("email", "").strip().lower()
        perfil = request.form.get("perfil", "").strip()
        unidade_id = request.form.get("unidade_id", "").strip()

        destino = url_for(
            "admin.editar_administrador",
            administrador_id=alvo.id,
        )

        if not nome or not email:
            flash("Preencha o nome e o e-mail.", "danger")
            return redirect(destino)

        if "@" not in email or "." not in email.rsplit("@", 1)[-1]:
            flash("Informe um e-mail válido.", "danger")
            return redirect(destino)

        email_existente = Administrador.query.filter(
            func.lower(Administrador.email) == email,
            Administrador.id != alvo.id,
        ).first()

        if email_existente:
            flash("Este e-mail já está cadastrado.", "danger")
            return redirect(destino)

        if perfil not in ("central", "responsavel_unidade"):
            flash("Selecione um perfil válido.", "danger")
            return redirect(destino)

        if alvo.id == administrador_logado.id and perfil != "central":
            flash(
                "Você não pode retirar seu próprio perfil central.",
                "danger",
            )
            return redirect(destino)

        unidade_obj = None

        if perfil == "responsavel_unidade":
            unidade_obj = db.session.get(Unidade, unidade_id)

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(destino)

        alvo.nome = nome
        alvo.email = email
        alvo.perfil = perfil
        alvo.unidade_id = unidade_obj.id if unidade_obj else None

        db.session.commit()

        flash("Administrador atualizado com sucesso!", "success")
        return redirect(url_for("admin.administradores"))

    return render_template(
        "admin/editar_administrador.html",
        alvo=alvo,
        unidades=unidades,
        administrador=administrador_logado,
    )


@admin_bp.route(
    "/administradores/<string:administrador_id>/redefinir-senha",
    methods=["POST"],
)

@login_obrigatorio
def redefinir_senha_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    validar_csrf()

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    senha = request.form.get("senha", "")
    confirmacao = request.form.get("confirmacao", "")

    if len(senha) < 12 or len(senha) > 256:
        flash("A senha deve ter entre 12 e 256 caracteres.", "danger")
        return redirect(url_for("admin.administradores"))

    if senha != confirmacao:
        flash("As senhas não coincidem.", "danger")
        return redirect(url_for("admin.administradores"))

    alvo.senha_hash = generate_password_hash(senha)

    db.session.commit()

    flash(
        f"Senha de {alvo.nome} redefinida com sucesso.",
        "success",
    )

    return redirect(url_for("admin.administradores"))

@admin_bp.route(
    "/administradores/<string:administrador_id>/alternar-status",
    methods=["POST"],
)

@login_obrigatorio
def alternar_status_administrador(administrador_id):
    administrador_logado = buscar_administrador_logado()

    if administrador_logado.perfil != "central":
        abort(403)

    validar_csrf()

    alvo = db.session.get(Administrador, administrador_id)

    if alvo is None:
        abort(404)

    if alvo.id == administrador_logado.id:
        flash("Você não pode desativar sua própria conta.", "danger")
        return redirect(url_for("admin.administradores"))

    alvo.ativo = not alvo.ativo

    db.session.commit()

    if alvo.ativo:
        flash(
            f"Conta de {alvo.nome} reativada com sucesso!",
            "success",
        )
    else:
        flash(
            f"Conta de {alvo.nome} desativada com sucesso!",
            "success",
        )

    return redirect(url_for("admin.administradores"))
# ==================================================
# SAIR
# ==================================================

@admin_bp.route("/logout", methods=["POST"])
@login_obrigatorio
def logout():
    validar_csrf()
    session.clear()

    return redirect(url_for("admin.login"))


# ==================================================
# CONSULTAS AUXILIARES
# ==================================================

def consulta_terapeutas_nao_arquivadas():
    ids_arquivadas = db.session.query(TerapeutaArquivada.id)

    return Terapeuta.query.filter(~Terapeuta.id.in_(ids_arquivadas))


# ==================================================
# DASHBOARD
# ==================================================


@admin_bp.route("/")
@login_obrigatorio
def dashboard():
    consulta = consulta_terapeutas_nao_arquivadas()

    administrador = buscar_administrador_logado()

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    # Indicadores de terapeutas
    total = consulta.count()
    ativas = consulta.filter_by(ativo=True).count()
    inativas = consulta.filter_by(ativo=False).count()
    consulta_arquivadas = TerapeutaArquivada.query

    if administrador.perfil == "responsavel_unidade":
        consulta_arquivadas = consulta_arquivadas.filter_by(
            unidade_id=administrador.unidade_id
        )

    arquivadas = consulta_arquivadas.count()
    # Indicadores de ensaios e fotografias
    ensaios = (
    Ensaio.query
        .join(Terapeuta, Ensaio.terapeuta_id == Terapeuta.id)
        .filter(Terapeuta.unidade_id == administrador.unidade_id)
        .all()
        if administrador.perfil == "responsavel_unidade"
        else Ensaio.query.all()
    )
    total_ensaios = len(ensaios)

    total_fotografias = sum(
        len(ensaio.fotografias)
        for ensaio in ensaios
        if isinstance(ensaio.fotografias, list)
    )

    # Quantidade de terapeutas por unidade
    unidade_expr = func.coalesce(
        func.nullif(Terapeuta.unidade, ""),
        "Não informada"
    )

    terapeutas_por_unidade = (
        consulta.with_entities(
            unidade_expr.label("unidade"),
            func.count(Terapeuta.id).label("quantidade")
        )
        .group_by(unidade_expr)
        .order_by(unidade_expr)
        .all()
    )

    return render_template(
        "admin/dashboard.html",
        total=total,
        ativas=ativas,
        inativas=inativas,
        arquivadas=arquivadas,
        total_ensaios=total_ensaios,
        total_fotografias=total_fotografias,
        terapeutas_por_unidade=terapeutas_por_unidade,
    )



# ==================================================
# LISTAGEM DE TERAPEUTAS
# ==================================================

@admin_bp.route("/terapeutas")
@login_obrigatorio
def terapeutas():
    administrador = buscar_administrador_logado()

    consulta = consulta_terapeutas_nao_arquivadas()

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    lista = consulta.all()

    return render_template(
        "admin/terapeutas.html",
        terapeutas=lista,
    )


# ==================================================
# ADICIONAR NOVA TERAPEUTA
# ==================================================


@admin_bp.route("/terapeutas/adicionar", methods=["GET", "POST"])
@login_obrigatorio
def adicionar_terapeuta():

    administrador = buscar_administrador_logado()

    catalogo = CatalogoAtendimento.query.order_by(
        CatalogoAtendimento.ordem
    ).all()

    status_disponiveis = StatusEquipe.query.order_by(
        StatusEquipe.ordem
    ).all()

    unidades = Unidade.query.filter_by(
        ativo=True
    ).order_by(Unidade.nome.asc()).all()

    def exibir_formulario():
        return render_template(
        "admin/adicionar_terapeuta.html",
        catalogo=catalogo,
        status_disponiveis=status_disponiveis,
        unidades=unidades,
        administrador=administrador,
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        signo = request.form.get("signo", "").strip()
        experiencia = request.form.get("experiencia", "").strip()
        status_equipe = request.form.get("status_equipe", "").strip()

        # Define a unidade de acordo com o perfil do administrador.
        if administrador.perfil == "central":
            unidade_id = request.form.get("unidade_id", "").strip()

            unidade_obj = db.session.get(Unidade, unidade_id)

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return exibir_formulario()

        elif administrador.perfil == "responsavel_unidade":
            unidade_obj = db.session.get(
                Unidade,
                administrador.unidade_id
            )

            if unidade_obj is None or not unidade_obj.ativo:
                abort(403)

            unidade_id = unidade_obj.id

        else:
            abort(403)

        unidade = unidade_obj.nome

        idade_texto = request.form.get("idade", "").strip()
        tipos_atendimento = request.form.getlist("tipos_atendimento")
        ativo = request.form.get("ativo") == "on"

        if not nome:
            flash("O nome da terapeuta é obrigatório.", "danger")
            return exibir_formulario()

        idade = None

        if idade_texto:
            try:
                idade = int(idade_texto)

                if idade < 0 or idade > 120:
                    raise ValueError

            except ValueError:
                flash("Informe uma idade válida.", "danger")
                return exibir_formulario()

        tipos_validos = {item.valor for item in catalogo}

        if (
            not tipos_atendimento
            or not set(tipos_atendimento).issubset(tipos_validos)
        ):
            flash(
                "Selecione pelo menos um atendimento válido.",
                "danger",
            )
            return exibir_formulario()

        status_validos = {item.valor for item in status_disponiveis}

        if status_equipe and status_equipe not in status_validos:
            flash("Selecione um status de equipe válido.", "danger")
            return exibir_formulario()

        terapeuta_id = "ANV-TRP-" + uuid.uuid4().hex[:8].upper()

        extensoes_permitidas = {".jpg", ".jpeg", ".png", ".webp"}
        limite_foto = 8 * 1024 * 1024

        pasta_fotos = (
            Path(__file__).resolve().parents[1]
            / "static"
            / "img"
            / "terapeutas"
            / "cadastradas"
        )

        arquivos_salvos = []

        caminhos_fotos = {
            "foto_perfil": None,
            "foto_apresentacao": None,
        }

        fotografias_ensaio = []
        uploads = []

        for campo in ("foto_perfil", "foto_apresentacao"):
            arquivo = request.files.get(campo)

            if arquivo and arquivo.filename:
                uploads.append((arquivo, campo))

        fotos_ensaio = [
            arquivo
            for arquivo in request.files.getlist("fotos_ensaio")
            if arquivo and arquivo.filename
        ]

        for ordem, arquivo in enumerate(fotos_ensaio, start=1):
            uploads.append((arquivo, f"ensaio_{ordem}"))

        # Valida todos os arquivos antes de salvar.
        for arquivo, identificador in uploads:
            nome_seguro = secure_filename(arquivo.filename)
            extensao = Path(nome_seguro).suffix.lower()

            if extensao not in extensoes_permitidas:
                flash(
                    "As fotos devem estar em JPG, JPEG, PNG ou WEBP.",
                    "danger",
                )
                return exibir_formulario()

            arquivo.stream.seek(0, 2)
            tamanho = arquivo.stream.tell()
            arquivo.stream.seek(0)

            if tamanho > limite_foto:
                flash(
                    "Cada fotografia deve ter no máximo 8 MB.",
                    "danger",
                )
                return exibir_formulario()

        try:
            pasta_fotos.mkdir(parents=True, exist_ok=True)

            pasta_ensaio = pasta_fotos / terapeuta_id / "ensaio"

            for arquivo, identificador in uploads:
                extensao = Path(
                    secure_filename(arquivo.filename)
                ).suffix.lower()

                nome_arquivo = uuid.uuid4().hex + extensao

                if identificador.startswith("ensaio_"):
                    pasta_ensaio.mkdir(parents=True, exist_ok=True)

                    destino = pasta_ensaio / nome_arquivo

                    caminho_relativo = (
                        f"img/terapeutas/cadastradas/"
                        f"{terapeuta_id}/ensaio/{nome_arquivo}"
                    )

                    ordem = int(identificador.split("_")[1])

                    descricao = (
                        Path(secure_filename(arquivo.filename))
                        .stem
                        .replace("_", " ")
                        .replace("-", " ")
                        .strip()
                        .title()
                    )

                    fotografias_ensaio.append({
                        "foto": caminho_relativo,
                        "descricao": descricao or f"Fotografia {ordem}",
                        "ordem": ordem,
                    })

                else:
                    destino = pasta_fotos / nome_arquivo

                    caminho_relativo = (
                        f"img/terapeutas/cadastradas/{nome_arquivo}"
                    )

                    caminhos_fotos[identificador] = caminho_relativo

                arquivo.save(destino)
                arquivos_salvos.append(destino)

            terapeuta = Terapeuta(
                id=terapeuta_id,
                nome=nome,
                signo=signo or None,
                unidade=unidade,
                unidade_id=unidade_id,
                idade=idade,
                experiencia=experiencia or None,
                status_equipe=status_equipe or None,
                tipos_atendimento=tipos_atendimento,
                foto_perfil=caminhos_fotos["foto_perfil"],
                foto_apresentacao=caminhos_fotos["foto_apresentacao"],
                ativo=ativo,
            )

            db.session.add(terapeuta)
            db.session.flush()

            if fotografias_ensaio:
                ensaio = Ensaio(
                    id="ENSAIO-" + uuid.uuid4().hex[:8].upper(),
                    terapeuta_id=terapeuta_id,
                    nome=f"Ensaio {nome}"[:150],
                    fotografias=fotografias_ensaio,
                )

                db.session.add(ensaio)

            registrar_atividade(
                acao="cadastro",
                descricao=f"Cadastro da terapeuta {nome}.",
                terapeuta_id=terapeuta_id,
                terapeuta_nome=nome,
            )

            db.session.commit()

        except Exception:
            db.session.rollback()

            for caminho in arquivos_salvos:
                caminho.unlink(missing_ok=True)

            raise

        flash("Terapeuta cadastrada com sucesso!", "success")

        return redirect(url_for("admin.terapeutas"))

    return exibir_formulario()



# ==================================================
# EDITAR TERAPEUTA
# ==================================================

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/editar",
    methods=["GET", "POST"],
)
@login_obrigatorio
def editar_terapeuta(terapeuta_id):

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)

    administrador = buscar_administrador_logado()

    arquivada = TerapeutaArquivada.query.filter_by(
        id=terapeuta_id
    ).first()

    if arquivada:
        abort(404)

    catalogo = CatalogoAtendimento.query.order_by(
        CatalogoAtendimento.ordem
    ).all()

    status_disponiveis = StatusEquipe.query.order_by(
        StatusEquipe.ordem
    ).all()

    unidades = Unidade.query.filter_by(
        ativo=True
    ).order_by(Unidade.nome.asc()).all()

    ensaio = Ensaio.query.filter_by(
        terapeuta_id=terapeuta_id
    ).order_by(Ensaio.chave).first()

    fotografias = (
        list(ensaio.fotografias or [])
        if ensaio else []
    )

    # Fotos antigas sem configuração de privacidade são públicas.
    for foto in fotografias:
        if isinstance(foto, dict):
            foto.setdefault("publica", True)

    acesso_terapeuta = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta_id
    ).first()

    if request.method == "POST":

        validar_csrf()

        print(
            "CAMPOS DE PRIVACIDADE RECEBIDOS:",
            {
                chave: valor
                for chave, valor in request.form.items()
                if "privacidade_foto_ensaio" in chave
            },
            flush=True
        )

        nome = request.form.get("nome", "").strip()
        signo = request.form.get("signo", "").strip()

        # Define a unidade conforme o perfil do administrador.
        if administrador.perfil == "central":

            unidade_id = request.form.get(
                "unidade_id", ""
            ).strip()

            unidade_obj = db.session.get(
                Unidade, unidade_id
            )

            if unidade_obj is None or not unidade_obj.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(url_for(
                    "admin.editar_terapeuta",
                    terapeuta_id=terapeuta_id
                ))

        elif administrador.perfil == "responsavel_unidade":

            unidade_obj = db.session.get(
                Unidade,
                administrador.unidade_id
            )

            if unidade_obj is None or not unidade_obj.ativo:
                abort(403)

        else:
            abort(403)

        experiencia = request.form.get(
            "experiencia", ""
        ).strip()

        status_equipe = request.form.get(
            "status_equipe", ""
        ).strip()

        idade_texto = request.form.get(
            "idade", ""
        ).strip()

        tipos_atendimento = request.form.getlist(
            "tipos_atendimento"
        )

        ativo = request.form.get("ativo") == "on"

        if not nome:
            flash("O nome da terapeuta é obrigatório.", "danger")
            return redirect(url_for(
                "admin.editar_terapeuta",
                terapeuta_id=terapeuta_id
            ))

        idade = None

        if idade_texto:
            try:
                idade = int(idade_texto)

                if idade < 0 or idade > 120:
                    raise ValueError

            except ValueError:
                flash("Informe uma idade válida.", "danger")
                return redirect(url_for(
                    "admin.editar_terapeuta",
                    terapeuta_id=terapeuta_id
                ))

        tipos_validos = {item.valor for item in catalogo}

        if (
            not tipos_atendimento
            or not set(tipos_atendimento).issubset(tipos_validos)
        ):
            flash(
                "Selecione pelo menos um atendimento válido.",
                "danger",
            )
            return redirect(url_for(
                "admin.editar_terapeuta",
                terapeuta_id=terapeuta_id
            ))

        status_validos = {
            item.valor for item in status_disponiveis
        }

        if status_equipe and status_equipe not in status_validos:
            flash(
                "Selecione um status de equipe válido.",
                "danger"
            )
            return redirect(url_for(
                "admin.editar_terapeuta",
                terapeuta_id=terapeuta_id
            ))

        # -----------------------------------------
        # PRIVACIDADE DAS FOTOS DE PERFIL E APRESENTAÇÃO
        # -----------------------------------------

        if "foto_perfil_publica" in request.form:
            terapeuta.foto_perfil_publica = (
                request.form.get("foto_perfil_publica") == "publica"
            )

        if "foto_apresentacao_publica" in request.form:
            terapeuta.foto_apresentacao_publica = (
                request.form.get("foto_apresentacao_publica") == "publica"
            )

        extensoes_permitidas = {
            ".jpg", ".jpeg", ".png", ".webp"
        }

        limite_foto = 8 * 1024 * 1024
        uploads = []

        for campo in ("foto_perfil", "foto_apresentacao"):

            arquivo = request.files.get(campo)

            if arquivo and arquivo.filename:
                uploads.append((arquivo, campo))

        fotos_ensaio = [
            arquivo
            for arquivo in request.files.getlist("fotos_ensaio")
            if arquivo and arquivo.filename
        ]

        for arquivo in fotos_ensaio:
            uploads.append((arquivo, "ensaio"))

        # Validação dos arquivos.
        for arquivo, campo in uploads:

            nome_seguro = secure_filename(arquivo.filename)
            extensao = Path(nome_seguro).suffix.lower()

            if extensao not in extensoes_permitidas:
                flash(
                    "As fotos devem estar em JPG, JPEG, PNG ou WEBP.",
                    "danger",
                )
                return redirect(url_for(
                    "admin.editar_terapeuta",
                    terapeuta_id=terapeuta_id
                ))

            arquivo.stream.seek(0, 2)
            tamanho = arquivo.stream.tell()
            arquivo.stream.seek(0)

            if tamanho > limite_foto:
                flash(
                    "Cada fotografia deve ter no máximo 8 MB.",
                    "danger",
                )
                return redirect(url_for(
                    "admin.editar_terapeuta",
                    terapeuta_id=terapeuta_id
                ))

        pasta_base = (
            Path(__file__).resolve().parents[1]
            / "static"
            / "img"
            / "terapeutas"
            / "cadastradas"
        )

        arquivos_salvos = []

        fotografias_atuais = (
            list(ensaio.fotografias or [])
            if ensaio else []
        )

        # Preserva a privacidade das fotos antigas.
        for foto in fotografias_atuais:
            if isinstance(foto, dict):
                foto.setdefault("publica", True)

        print("DEBUG PRIVACIDADE - CAMPOS RECEBIDOS:")
        for chave, valor in request.form.items():
            if chave.startswith("privacidade_foto_ensaio_"):
                print(f"{chave} = {valor}")

        print("DEBUG PRIVACIDADE - FOTOS ANTES DA ATUALIZAÇÃO:")
        print(fotografias_atuais)

        # Atualiza a privacidade individual das fotos existentes.
        fotografias_atualizadas = []

        for indice, foto in enumerate(fotografias_atuais):

            if not isinstance(foto, dict):
                continue

            campo_privacidade = f"privacidade_foto_ensaio_{indice}"

            if campo_privacidade in request.form:
                foto["publica"] = (
                    request.form.get(campo_privacidade) == "publica"
                )

            fotografias_atualizadas.append(foto)

        fotografias_atuais = fotografias_atualizadas

        print("DEBUG PRIVACIDADE - FOTOS APÓS ATUALIZAÇÃO:")
        for foto in fotografias_atuais:
            print(
                foto.get("ordem"),
                foto.get("foto"),
                foto.get("publica")
            )

        # Identifica as fotos que serão removidas.
        indices_remover = {
            int(valor)
            for valor in request.form.getlist("remover_fotos")
            if valor.isdigit()
        }

        fotos_removidas = [
            foto
            for indice, foto in enumerate(
                ensaio.fotografias or [] if ensaio else []
            )
            if indice in indices_remover
        ]

        fotografias_atuais = [
            foto
            for indice, foto in enumerate(fotografias_atuais)
            if indice not in indices_remover
        ]

        try:

            pasta_base.mkdir(parents=True, exist_ok=True)

            for arquivo, campo in uploads:

                nome_seguro = secure_filename(arquivo.filename)
                extensao = Path(nome_seguro).suffix.lower()
                nome_arquivo = uuid.uuid4().hex + extensao

                if campo == "ensaio":

                    pasta_destino = (
                        pasta_base / terapeuta_id / "ensaio"
                    )

                    pasta_destino.mkdir(
                        parents=True,
                        exist_ok=True
                    )

                    destino = pasta_destino / nome_arquivo

                    caminho = (
                        f"img/terapeutas/cadastradas/"
                        f"{terapeuta_id}/ensaio/{nome_arquivo}"
                    )

                else:

                    destino = pasta_base / nome_arquivo

                    caminho = (
                        f"img/terapeutas/cadastradas/{nome_arquivo}"
                    )

                arquivo.save(destino)
                arquivos_salvos.append(destino)

                if campo == "foto_perfil":

                    terapeuta.foto_perfil = caminho

                elif campo == "foto_apresentacao":

                    terapeuta.foto_apresentacao = caminho

                else:

                    descricao = (
                        Path(nome_seguro)
                        .stem
                        .replace("_", " ")
                        .replace("-", " ")
                        .strip()
                        .title()
                    )

                    fotografias_atuais.append({
                        "foto": caminho,
                        "descricao": descricao or "Foto do ensaio",
                        "ordem": len(fotografias_atuais) + 1,
                        "publica": True,
                    })

            # Renumera as fotografias.
            for ordem, foto in enumerate(
                fotografias_atuais,
                start=1
            ):
                foto["ordem"] = ordem

            # Atualiza os dados da terapeuta.
            terapeuta.nome = nome
            terapeuta.signo = signo or None
            terapeuta.unidade_id = unidade_obj.id
            terapeuta.unidade = unidade_obj.nome
            terapeuta.idade = idade
            terapeuta.experiencia = experiencia or None
            terapeuta.status_equipe = status_equipe or None
            terapeuta.tipos_atendimento = tipos_atendimento
            terapeuta.ativo = ativo

            # Atualiza ou cria o ensaio.
            if fotografias_atuais:

                if ensaio is None:

                    ensaio = Ensaio(
                        id="ENSAIO-" + uuid.uuid4().hex[:8].upper(),
                        terapeuta_id=terapeuta_id,
                        nome=f"Ensaio {nome}"[:150],
                        fotografias=fotografias_atuais,
                    )

                    db.session.add(ensaio)

                else:

                    ensaio.nome = f"Ensaio {nome}"[:150]
                    ensaio.fotografias = fotografias_atuais

                    flag_modified(ensaio, "fotografias")

                    for foto in ensaio.fotografias:
                        print(
                            "ORDEM:", foto.get("ordem"),
                            "| PUBLICA:", foto.get("publica")
                        )

            elif ensaio is not None:

                ensaio.fotografias = []

            registrar_atividade(
                acao="edicao",
                descricao=(
                    f"Dados e/ou fotografias da terapeuta "
                    f"{nome} foram atualizados."
                ),
                terapeuta_id=terapeuta_id,
                terapeuta_nome=nome,
            )
            print("========== DEBUG JSON ANTES DO COMMIT ==========")

            print("OBJETO ENSAIO:", ensaio.id if ensaio else None)

            if ensaio:
                print("ALTERADO NA SESSÃO:",
                    db.session.is_modified(ensaio, include_collections=True))

                print("TOTAL DE FOTOS:", len(ensaio.fotografias or []))

                for foto in ensaio.fotografias or []:
                    print(
                        "ORDEM:", foto.get("ordem"),
                        "| FOTO:", foto.get("foto"),
                        "| PUBLICA:", repr(foto.get("publica")),
                        "| TIPO:", type(foto.get("publica")).__name__
                    )

            print("===============================================")
                    
            db.session.commit()

           

            print("ID:", ensaio.id if ensaio else None)
            print("TERAPEUTA:", ensaio.terapeuta_id if ensaio else None)

            if ensaio:
                for foto in ensaio.fotografias:
                    print(
                        "ORDEM:", foto.get("ordem"),
                        "| FOTO:", foto.get("foto"),
                        "| PUBLICA:", foto.get("publica")
        )

        except Exception:

            db.session.rollback()

            for caminho in arquivos_salvos:
                caminho.unlink(missing_ok=True)

            raise

        # -----------------------------------------
        # LIMPEZA SEGURA DE FOTOGRAFIAS REMOVIDAS
        # -----------------------------------------

        pasta_static = (
            Path(__file__).resolve().parents[1] / "static"
        ).resolve()

        pasta_permitida = pasta_base.resolve()

        fotos_em_uso = set()

        def registrar_foto_em_uso(caminho):

            if not isinstance(caminho, str) or not caminho:
                return

            arquivo = (pasta_static / caminho).resolve()

            try:
                arquivo.relative_to(pasta_permitida)
                fotos_em_uso.add(arquivo)

            except ValueError:
                pass

        # Fotos dos cadastros ativos.
        for registro in Terapeuta.query.all():
            registrar_foto_em_uso(registro.foto_perfil)
            registrar_foto_em_uso(registro.foto_apresentacao)

        # Fotos dos cadastros arquivados.
        for registro in TerapeutaArquivada.query.all():
            registrar_foto_em_uso(registro.foto_perfil)
            registrar_foto_em_uso(registro.foto_apresentacao)

        # Fotos de todos os ensaios.
        for registro_ensaio in Ensaio.query.all():

            for foto in registro_ensaio.fotografias or []:

                if isinstance(foto, dict):
                    registrar_foto_em_uso(foto.get("foto"))

        # Exclui apenas os arquivos que não estão mais em uso.
        arquivos_removidos = 0

        for foto in fotos_removidas:

            if not isinstance(foto, dict):
                continue

            caminho_relativo = foto.get("foto")

            if not isinstance(caminho_relativo, str):
                continue

            arquivo = (pasta_static / caminho_relativo).resolve()

            try:

                arquivo.relative_to(pasta_permitida)

                if arquivo in fotos_em_uso:
                    continue

                if arquivo.is_file():
                    arquivo.unlink()
                    arquivos_removidos += 1

            except (ValueError, OSError):

                current_app.logger.exception(
                    "Não foi possível remover a fotografia: %s",
                    caminho_relativo
                )

        flash(
            f"Dados da terapeuta atualizados com sucesso! "
            f"{arquivos_removidos} fotografia(s) removida(s).",
            "success"
        )

        return redirect(url_for("admin.terapeutas"))

    return render_template(
        "admin/editar_terapeuta.html",
        acesso_terapeuta=acesso_terapeuta,
        terapeuta=terapeuta,
        catalogo=catalogo,
        status_disponiveis=status_disponiveis,
        unidades=unidades,
        fotografias=fotografias,
        administrador=administrador,
    )


# ==================================================
# ATIVAR / DESATIVAR TERAPEUTA
# ==================================================

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/acesso",
    methods=["POST"]
)
@login_obrigatorio
def configurar_acesso_terapeuta(terapeuta_id):

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)

    validar_csrf()

    email = request.form.get("email", "").strip().lower()
    senha = request.form.get("senha", "")

    if not email:
        flash("Informe o e-mail da terapeuta.", "danger")
        return redirect(url_for(
            "admin.editar_terapeuta",
            terapeuta_id=terapeuta_id
        ))

    acesso = AcessoTerapeuta.query.filter_by(
        terapeuta_id=terapeuta_id
    ).first()

    email_existente = AcessoTerapeuta.query.filter(
        func.lower(AcessoTerapeuta.email) == email,
        AcessoTerapeuta.terapeuta_id != terapeuta_id
    ).first()

    if email_existente:
        flash(
            "Esse e-mail já está sendo utilizado por outra terapeuta.",
            "danger"
        )
        return redirect(url_for(
            "admin.editar_terapeuta",
            terapeuta_id=terapeuta_id
        ))

    if acesso is None and not senha:
        flash("Defina uma senha para criar o acesso.", "danger")
        return redirect(url_for(
            "admin.editar_terapeuta",
            terapeuta_id=terapeuta_id
        ))

    if acesso is None:
        acesso = AcessoTerapeuta(
            terapeuta_id=terapeuta_id,
            email=email,
            senha_hash=generate_password_hash(senha),
            presenca="fora",
        )
        db.session.add(acesso)

    else:
        acesso.email = email

        if senha:
            acesso.senha_hash = generate_password_hash(senha)

    db.session.commit()

    flash("Acesso da terapeuta salvo com sucesso.", "success")

    return redirect(url_for(
        "admin.editar_terapeuta",
        terapeuta_id=terapeuta_id
    ))

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/alternar",
    methods=["POST"],
)
@login_obrigatorio
def alternar_terapeuta(terapeuta_id):
    validar_csrf()

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)
    administrador = buscar_administrador_logado()

    if db.session.get(TerapeutaArquivada, terapeuta_id):
        abort(404)

    terapeuta.ativo = not terapeuta.ativo

    acao = "ativacao" if terapeuta.ativo else "desativacao"
    situacao = "ativada" if terapeuta.ativo else "desativada"

    registrar_atividade(
        acao=acao,
        descricao=f"Terapeuta {terapeuta.nome} foi {situacao}.",
        terapeuta_id=terapeuta.id,
        terapeuta_nome=terapeuta.nome,
    )

    db.session.commit()

    flash("Status da terapeuta atualizado.", "success")

    return redirect(url_for("admin.terapeutas"))


# ==================================================
# ARQUIVAR TERAPEUTA
# ==================================================
@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/arquivar",
    methods=["POST"],
)
@login_obrigatorio
def arquivar_terapeuta(terapeuta_id):
    validar_csrf()

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)

    if db.session.get(TerapeutaArquivada, terapeuta_id):
        abort(409)

    dados = {
        coluna.name: getattr(terapeuta, coluna.name)
        for coluna in Terapeuta.__table__.columns
    }

    arquivada = TerapeutaArquivada(**dados)
    arquivada.ativo = False

    try:
        db.session.add(arquivada)
        terapeuta.ativo = False

        registrar_atividade(
            acao="arquivamento",
            descricao=f"Terapeuta {terapeuta.nome} foi arquivada.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

    except Exception:
        db.session.rollback()
        raise

    flash("Terapeuta arquivada com sucesso.", "success")

    return redirect(url_for("admin.terapeutas"))



# ==================================================
# EXCLUIR TERAPEUTA DEFINITIVAMENTE
# ==================================================


@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/excluir",
    methods=["POST"],
)
@login_obrigatorio
def excluir_terapeuta(terapeuta_id):

    validar_csrf()

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    arquivada = db.session.get(
        TerapeutaArquivada,
        terapeuta_id
    )

    ensaios = Ensaio.query.filter_by(
        terapeuta_id=terapeuta_id
    ).all()

    if terapeuta is None and arquivada is None:
        abort(404)

    if terapeuta is not None:
        verificar_acesso_terapeuta(terapeuta)

    if arquivada is not None:
        verificar_acesso_terapeuta_arquivada(arquivada)

    nome_excluido = (
        terapeuta.nome if terapeuta is not None
        else arquivada.nome
    )

    # Pasta principal de arquivos estáticos.
    pasta_static = (
        Path(__file__).resolve().parents[1] / "static"
    ).resolve()

    # Reúne os caminhos das fotos do cadastro.
    fotos_para_excluir = set()

    def adicionar_foto(caminho):

        if not isinstance(caminho, str) or not caminho:
            return

        arquivo = (pasta_static / caminho).resolve()

        try:
            arquivo.relative_to(pasta_static)
        except ValueError:
            return

        fotos_para_excluir.add(arquivo)

    # Fotos de perfil e apresentação.
    for registro in (terapeuta, arquivada):

        if registro is not None:
            adicionar_foto(registro.foto_perfil)
            adicionar_foto(registro.foto_apresentacao)

    # Fotografias de todos os ensaios.
    for ensaio in ensaios:

        for foto in ensaio.fotografias or []:

            if isinstance(foto, dict):
                adicionar_foto(foto.get("foto"))

    # Identifica arquivos usados por outros cadastros.
    fotos_compartilhadas = set()

    outros_terapeutas = Terapeuta.query.filter(
        Terapeuta.id != terapeuta_id
    ).all()

    outras_arquivadas = TerapeutaArquivada.query.filter(
        TerapeutaArquivada.id != terapeuta_id
    ).all()

    outros_ensaios = Ensaio.query.filter(
        Ensaio.terapeuta_id != terapeuta_id
    ).all()

    for registro in outros_terapeutas + outras_arquivadas:

        for campo in ("foto_perfil", "foto_apresentacao"):

            caminho = getattr(registro, campo, None)

            if isinstance(caminho, str) and caminho:
                arquivo = (pasta_static / caminho).resolve()
                fotos_compartilhadas.add(arquivo)

    for ensaio in outros_ensaios:

        for foto in ensaio.fotografias or []:

            if isinstance(foto, dict):
                caminho = foto.get("foto")

                if isinstance(caminho, str) and caminho:
                    arquivo = (pasta_static / caminho).resolve()
                    fotos_compartilhadas.add(arquivo)

    try:

        # Exclui os ensaios associados.
        for ensaio in ensaios:
            db.session.delete(ensaio)

        # Exclui o cadastro original.
        if terapeuta is not None:
            db.session.delete(terapeuta)

        # Exclui também o cadastro arquivado.
        if arquivada is not None:
            db.session.delete(arquivada)

        # Registra a exclusão no histórico.
        registrar_atividade(
            acao="exclusao",
            descricao=f"Terapeuta {nome_excluido} foi excluída definitivamente.",
            terapeuta_id=terapeuta_id,
            terapeuta_nome=nome_excluido,
        )

        db.session.commit()

    except Exception:
        db.session.rollback()
        raise

    # Exclui os arquivos exclusivos depois do commit.
    arquivos_removidos = 0

    for arquivo in fotos_para_excluir:

        if arquivo in fotos_compartilhadas:
            continue

        try:

            if arquivo.is_file():
                arquivo.unlink()
                arquivos_removidos += 1

            pasta = arquivo.parent

            while (
                pasta != pasta_static
                and pasta != pasta_static / "img" / "terapeutas"
            ):

                try:
                    pasta.rmdir()
                except OSError:
                    break

                pasta = pasta.parent

        except OSError:
            current_app.logger.exception(
                "Não foi possível excluir o arquivo: %s",
                arquivo
            )

    flash(
        f"Terapeuta excluída definitivamente. "
        f"{arquivos_removidos} arquivo(s) removido(s).",
        "success",
    )

    return redirect(url_for("admin.terapeutas"))


# ==================================================
# LISTAGEM DE TERAPEUTAS ARQUIVADAS
# ==================================================

@admin_bp.route("/terapeutas/arquivadas")
@login_obrigatorio
def terapeutas_arquivadas():
    administrador = buscar_administrador_logado()

    consulta = TerapeutaArquivada.query

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    arquivadas = consulta.all()

    return render_template(
        "admin/terapeutas_arquivadas.html",
        terapeutas=arquivadas,
    )


# ==================================================
# REATIVAR TERAPEUTA ARQUIVADA
# ==================================================

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/reativar",
    methods=["POST"],
)
@login_obrigatorio
def reativar_terapeuta(terapeuta_id):
    validar_csrf()

    arquivada = db.session.get(TerapeutaArquivada, terapeuta_id)

    if arquivada is None:
        abort(404)

    verificar_acesso_terapeuta_arquivada(arquivada)

    terapeuta = db.session.get(Terapeuta, terapeuta_id)

    if terapeuta is None:
        dados = {
            coluna.name: getattr(arquivada, coluna.name)
            for coluna in TerapeutaArquivada.__table__.columns
        }

        terapeuta = Terapeuta(**dados)
        db.session.add(terapeuta)
        db.session.flush()

    terapeuta.ativo = True

    try:
        registrar_atividade(
            acao="reativacao",
            descricao=f"Terapeuta {terapeuta.nome} foi reativada.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.delete(arquivada)
        db.session.commit()

    except Exception:
        db.session.rollback()
        raise

    flash("Terapeuta reativada com sucesso!", "success")

    return redirect(url_for("admin.terapeutas_arquivadas"))


# ==================================================
# HISTÓRICO DE ATIVIDADES
# ==================================================

@admin_bp.route("/historico")
@login_obrigatorio
def historico_atividades():
    administrador = buscar_administrador_logado()

    consulta = HistoricoAtividade.query

    if administrador.perfil == "responsavel_unidade":

        ids_ativas = db.session.query(
            Terapeuta.id
        ).filter_by(
            unidade_id=administrador.unidade_id
        )

        ids_arquivadas = db.session.query(
            TerapeutaArquivada.id
        ).filter_by(
            unidade_id=administrador.unidade_id
        )

        consulta = consulta.filter(
            HistoricoAtividade.terapeuta_id.in_(ids_ativas)
            |
            HistoricoAtividade.terapeuta_id.in_(ids_arquivadas)
        )

    elif administrador.perfil != "central":
        abort(403)

    atividades = (
        consulta
        .order_by(HistoricoAtividade.data_hora.desc())
        .limit(200)
        .all()
    )

    return render_template(
        "admin/historico.html",
        atividades=atividades,
    )



# ==================================================
# AGENDA
# ==================================================

@admin_bp.route("/agenda")
@login_obrigatorio
def agenda():

    administrador = buscar_administrador_logado()

    consulta_terapeutas = (
        Terapeuta.query
        .filter_by(ativo=True)
    )

    consulta_agendamentos = Agendamento.query

    if administrador.perfil == "responsavel_unidade":
        consulta_terapeutas = consulta_terapeutas.filter_by(
            unidade_id=administrador.unidade_id
        )

        consulta_agendamentos = (
            consulta_agendamentos
            .join(
                Terapeuta,
                Agendamento.terapeuta_id == Terapeuta.id
            )
            .filter(
                Terapeuta.unidade_id == administrador.unidade_id
            )
        )

    elif administrador.perfil != "central":
        abort(403)

    terapeutas = (
        consulta_terapeutas
        .order_by(Terapeuta.nome.asc())
        .all()
    )

    consulta_clientes = Cliente.query.filter_by(ativo=True)

    if administrador.perfil == "responsavel_unidade":
        consulta_clientes = consulta_clientes.filter_by(
            unidade_id=administrador.unidade_id
        )

    clientes = (
        consulta_clientes
        .order_by(Cliente.nome.asc())
        .all()
    )

    agendamentos = (
        consulta_agendamentos
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    return render_template(
        "admin/agenda.html",
        terapeutas=terapeutas,
        agendamentos=agendamentos,
        clientes=clientes,
    )

# ==================================================
# CRM - LISTAGEM DE CLIENTES
# ==================================================

@admin_bp.route("/clientes")
@login_obrigatorio
def clientes():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    consulta = Cliente.query.filter_by(ativo=True)

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    busca = request.args.get("busca", "").strip()

    if busca:
        termo = f"%{busca}%"

        consulta = consulta.filter(
            or_(
                Cliente.nome.ilike(termo),
                Cliente.telefone.ilike(termo)
            )
        )

    lista_clientes = (
        consulta
        .order_by(Cliente.nome.asc())
        .all()
    )

    return render_template(
        "admin/clientes.html",
        clientes=lista_clientes,
        busca=busca,
    )

# ==================================================
# CRM - CADASTRAR CLIENTE
# ==================================================

@admin_bp.route("/clientes/novo", methods=["GET", "POST"])
@login_obrigatorio
def adicionar_cliente():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    if administrador.perfil not in ("central", "responsavel_unidade"):
        abort(403)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        data_nascimento_texto = request.form.get(
            "data_nascimento", ""
        ).strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not nome or not telefone:
            flash("Preencha o nome e o telefone do cliente.", "danger")
            return redirect(url_for("admin.adicionar_cliente"))

        if email and (
            "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(url_for("admin.adicionar_cliente"))

        data_nascimento = None

        if data_nascimento_texto:
            try:
                data_nascimento = datetime.strptime(
                    data_nascimento_texto,
                    "%Y-%m-%d"
                ).date()
            except ValueError:
                flash("Informe uma data de nascimento válida.", "danger")
                return redirect(url_for("admin.adicionar_cliente"))

        if administrador.perfil == "responsavel_unidade":
            unidade_id = administrador.unidade_id

            if not unidade_id:
                abort(403)
        else:
            unidade_id = request.form.get("unidade_id", "").strip()

            unidade = db.session.get(Unidade, unidade_id)

            if unidade is None or not unidade.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(url_for("admin.adicionar_cliente"))

        cliente = Cliente(
            id=str(uuid.uuid4()),
            unidade_id=unidade_id,
            nome=nome,
            telefone=telefone,
            email=email or None,
            data_nascimento=data_nascimento,
            observacoes=observacoes or None,
            ativo=True,
        )

        db.session.add(cliente)
        db.session.commit()

        flash("Cliente cadastrado com sucesso!", "success")

        return redirect(url_for("admin.clientes"))

    return render_template(
        "admin/adicionar_cliente.html",
        unidades=unidades,
        administrador=administrador,
    )

# ==================================================
# CRM - CLIENTES ARQUIVADOS
# ==================================================

@admin_bp.route("/clientes/arquivados")
@login_obrigatorio
def clientes_arquivados():

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    consulta = Cliente.query.filter_by(ativo=False)

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter_by(
            unidade_id=administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    lista_clientes = (
        consulta
        .order_by(Cliente.nome.asc())
        .all()
    )

    return render_template(
        "admin/clientes_arquivados.html",
        clientes=lista_clientes,
    )
# ==================================================
# CRM - REATIVAR CLIENTE
# ==================================================

@admin_bp.route(
    "/clientes/<string:cliente_id>/reativar",
    methods=["POST"]
)
@login_obrigatorio
def reativar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
        abort(403)

    validar_csrf()

    cliente.ativo = True
    db.session.commit()

    flash("Cliente reativado com sucesso!", "success")

    return redirect(url_for("admin.clientes_arquivados"))

# ==================================================
# CRM - EDITAR CLIENTE
# ==================================================

@admin_bp.route(
    "/clientes/<string:cliente_id>/editar",
    methods=["GET", "POST"]
)
@login_obrigatorio
def editar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
        abort(403)

    unidades = (
        Unidade.query
        .filter_by(ativo=True)
        .order_by(Unidade.nome.asc())
        .all()
    )

    if request.method == "POST":
        validar_csrf()

        nome = request.form.get("nome", "").strip()
        telefone = request.form.get("telefone", "").strip()
        email = request.form.get("email", "").strip().lower()
        data_nascimento_texto = request.form.get(
            "data_nascimento", ""
        ).strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not nome or not telefone:
            flash("Preencha o nome e o telefone.", "danger")
            return redirect(
                url_for("admin.editar_cliente", cliente_id=cliente.id)
            )

        if email and (
            "@" not in email
            or "." not in email.rsplit("@", 1)[-1]
        ):
            flash("Informe um e-mail válido.", "danger")
            return redirect(
                url_for("admin.editar_cliente", cliente_id=cliente.id)
            )

        data_nascimento = None

        if data_nascimento_texto:
            try:
                data_nascimento = datetime.strptime(
                    data_nascimento_texto,
                    "%Y-%m-%d"
                ).date()
            except ValueError:
                flash("Data de nascimento inválida.", "danger")
                return redirect(
                    url_for("admin.editar_cliente", cliente_id=cliente.id)
                )

        if administrador.perfil == "central":
            unidade_id = request.form.get("unidade_id", "").strip()
            unidade = db.session.get(Unidade, unidade_id)

            if unidade is None or not unidade.ativo:
                flash("Selecione uma unidade válida.", "danger")
                return redirect(
                    url_for("admin.editar_cliente", cliente_id=cliente.id)
                )

            cliente.unidade_id = unidade.id

        cliente.nome = nome
        cliente.telefone = telefone
        cliente.email = email or None
        cliente.data_nascimento = data_nascimento
        cliente.observacoes = observacoes or None

        db.session.commit()

        flash("Cliente atualizado com sucesso!", "success")

        return redirect(url_for("admin.clientes"))

    return render_template(
        "admin/editar_cliente.html",
        cliente=cliente,
        unidades=unidades,
        administrador=administrador,
    )

# ==================================================
# CRM - ARQUIVAR CLIENTE
# ==================================================

@admin_bp.route(
    "/clientes/<string:cliente_id>/arquivar",
    methods=["POST"]
)
@login_obrigatorio
def arquivar_cliente(cliente_id):

    administrador = buscar_administrador_logado()

    if administrador is None:
        abort(403)

    cliente = db.session.get(Cliente, cliente_id)

    if cliente is None:
        abort(404)

    if administrador.perfil == "responsavel_unidade":
        if cliente.unidade_id != administrador.unidade_id:
            abort(404)

    elif administrador.perfil != "central":
        abort(403)

    validar_csrf()

    cliente.ativo = False
    db.session.commit()

    flash("Cliente arquivado com sucesso!", "success")

    return redirect(url_for("admin.clientes"))

# ==================================================
# CADASTRAR AGENDAMENTO
# ==================================================

@admin_bp.route("/agenda/novo", methods=["POST"])
@login_obrigatorio
def novo_agendamento():

    validar_csrf()

    try:
        terapeuta_id = request.form.get("terapeuta_id", "").strip()
        cliente_id = request.form.get("cliente_id", "").strip()
        tipo_atendimento = request.form.get("tipo_atendimento", "").strip()

        data = datetime.strptime(
            request.form.get("data", ""),
            "%Y-%m-%d"
        ).date()

        hora_inicio = datetime.strptime(
            request.form.get("hora_inicio", ""),
            "%H:%M"
        ).time()

        hora_fim = datetime.strptime(
            request.form.get("hora_fim", ""),
            "%H:%M"
        ).time()

        status = request.form.get("status", "agendado").strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not all([terapeuta_id, cliente_id, tipo_atendimento]):
            raise ValueError("Preencha todos os campos obrigatórios.")

        if hora_fim <= hora_inicio:
            raise ValueError("O horário final deve ser posterior ao inicial.")

        terapeuta = db.session.get(Terapeuta, terapeuta_id)

        if terapeuta is None or not terapeuta.ativo:
            raise ValueError("Selecione uma terapeuta ativa.")

        verificar_acesso_terapeuta(terapeuta)

        cliente = db.session.get(Cliente, cliente_id)

        if cliente is None or not cliente.ativo:
            raise ValueError("Selecione uma cliente cadastrada e ativa.")

        administrador = buscar_administrador_logado()

        if (
            administrador.perfil == "responsavel_unidade"
            and cliente.unidade_id != administrador.unidade_id
        ):
            abort(403)

        if status not in [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]:
            raise ValueError("Status inválido.")

        agendamento = Agendamento(
            terapeuta_id=terapeuta_id,
            cliente_id=cliente.id,
            cliente_nome=cliente.nome,
            cliente_telefone=cliente.telefone,
            tipo_atendimento=tipo_atendimento,
            data=data,
            hora_inicio=hora_inicio,
            hora_fim=hora_fim,
            status=status,
            observacoes=observacoes or None,
        )

        db.session.add(agendamento)

        registrar_atividade(
            acao="cadastro",
            descricao=f"Agendamento de {cliente.nome} com {terapeuta.nome} cadastrado.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Agendamento cadastrado com sucesso!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception("Erro ao cadastrar agendamento.")
        flash("Não foi possível cadastrar o agendamento.", "danger")

    return redirect(url_for("admin.agenda"))

# ==================================================
# EVENTOS DA AGENDA
# ==================================================


@admin_bp.route("/agenda/eventos")
@login_obrigatorio
def eventos_agenda():
    administrador = buscar_administrador_logado()

    terapeuta_id = request.args.get("terapeuta_id", "").strip()

    consulta = (
        Agendamento.query
        .join(
            Terapeuta,
            Agendamento.terapeuta_id == Terapeuta.id
        )
    )

    if administrador.perfil == "responsavel_unidade":
        consulta = consulta.filter(
            Terapeuta.unidade_id == administrador.unidade_id
        )

    elif administrador.perfil != "central":
        abort(403)

    if terapeuta_id:
        consulta = consulta.filter(
            Agendamento.terapeuta_id == terapeuta_id
        )

    agendamentos = (
        consulta
        .order_by(
            Agendamento.data.asc(),
            Agendamento.hora_inicio.asc()
        )
        .all()
    )

    eventos = []

    for agendamento in agendamentos:
        terapeuta = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        eventos.append({
            "id": agendamento.id,
            "title": (
                f"{agendamento.cliente_nome} - "
                f"{terapeuta.nome if terapeuta else 'Terapeuta'}"
            ),
            "start": (
                f"{agendamento.data.isoformat()}T"
                f"{agendamento.hora_inicio.strftime('%H:%M:%S')}"
            ),
            "end": (
                f"{agendamento.data.isoformat()}T"
                f"{agendamento.hora_fim.strftime('%H:%M:%S')}"
            ),
            "color": {
                "agendado": "#3788d8",
                "confirmado": "#198754",
                "realizado": "#6c757d",
                "cancelado": "#dc3545"
            }.get(agendamento.status, "#3788d8"),
            "extendedProps": {
                "cliente_nome": agendamento.cliente_nome,
                "terapeuta": terapeuta.nome if terapeuta else "",
                "terapeuta_id": agendamento.terapeuta_id,
                "telefone": agendamento.cliente_telefone or "",
                "tipo": agendamento.tipo_atendimento,
                "status": agendamento.status,
                "observacoes": agendamento.observacoes or ""
            }
        })

    return jsonify(eventos)


# ==================================================
# EDITAR AGENDAMENTO
# ==================================================


@admin_bp.route("/agenda/<string:agendamento_id>/editar", methods=["POST"])
@login_obrigatorio
def editar_agendamento(agendamento_id):

    validar_csrf()

    try:
        agendamento = db.session.get(Agendamento, agendamento_id)

        if agendamento is None:
            flash("Agendamento não encontrado.", "danger")
            return redirect(url_for("admin.agenda"))

        terapeuta_original = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        if terapeuta_original is None:
            abort(404)

        verificar_acesso_terapeuta(terapeuta_original)

        terapeuta_id = request.form.get("terapeuta_id", "").strip()
        cliente_id = request.form.get("cliente_id", "").strip()
        tipo_atendimento = request.form.get("tipo_atendimento", "").strip()
        observacoes = request.form.get("observacoes", "").strip()

        if not all([terapeuta_id, cliente_id, tipo_atendimento]):
            raise ValueError("Preencha todos os campos obrigatórios.")

        terapeuta = db.session.get(Terapeuta, terapeuta_id)

        if terapeuta is None or not terapeuta.ativo:
            raise ValueError("Selecione uma terapeuta ativa.")

        verificar_acesso_terapeuta(terapeuta)

        cliente = db.session.get(Cliente, cliente_id)

        if cliente is None or not cliente.ativo:
            raise ValueError("Selecione uma cliente cadastrada e ativa.")

        administrador = buscar_administrador_logado()

        if (
            administrador.perfil == "responsavel_unidade"
            and cliente.unidade_id != administrador.unidade_id
        ):
            raise ValueError("Você não tem autorização para selecionar esta cliente.")

        data = datetime.strptime(
            request.form.get("data", ""),
            "%Y-%m-%d"
        ).date()

        hora_inicio = datetime.strptime(
            request.form.get("hora_inicio", ""),
            "%H:%M"
        ).time()

        hora_fim = datetime.strptime(
            request.form.get("hora_fim", ""),
            "%H:%M"
        ).time()

        if hora_fim <= hora_inicio:
            raise ValueError("O horário final deve ser posterior ao inicial.")

        status = request.form.get("status", "agendado").strip()

        if status not in [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]:
            raise ValueError("Status inválido.")

        agendamento.terapeuta_id = terapeuta_id
        agendamento.cliente_id = cliente.id
        agendamento.cliente_nome = cliente.nome
        agendamento.cliente_telefone = cliente.telefone
        agendamento.tipo_atendimento = tipo_atendimento
        agendamento.data = data
        agendamento.hora_inicio = hora_inicio
        agendamento.hora_fim = hora_fim
        agendamento.status = status
        agendamento.observacoes = observacoes or None

        registrar_atividade(
            acao="edicao",
            descricao=f"Agendamento de {cliente.nome} com {terapeuta.nome} atualizado.",
            terapeuta_id=terapeuta.id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Agendamento atualizado com sucesso!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception("Erro ao editar agendamento.")
        flash("Não foi possível atualizar o agendamento.", "danger")

    return redirect(url_for("admin.agenda"))


# ==================================================
# ALTERAR STATUS DO AGENDAMENTO
# ==================================================

@admin_bp.route("/agenda/<string:agendamento_id>/status", methods=["POST"])
@login_obrigatorio
def alterar_status_agendamento(agendamento_id):

    validar_csrf()

    try:
        agendamento = db.session.get(Agendamento, agendamento_id)

        if agendamento is None:
            flash("Agendamento não encontrado.", "danger")
            return redirect(url_for("admin.agenda"))

        terapeuta = db.session.get(
            Terapeuta,
            agendamento.terapeuta_id
        )

        if terapeuta is None:
            abort(404)

        # Impede alterações em agendamentos de outra unidade
        verificar_acesso_terapeuta(terapeuta)

        novo_status = request.form.get("status", "").strip()

        status_validos = [
            "agendado",
            "confirmado",
            "realizado",
            "cancelado"
        ]

        if novo_status not in status_validos:
            raise ValueError("Status inválido.")

        status_anterior = agendamento.status
        agendamento.status = novo_status

        registrar_atividade(
            acao="edicao",
            descricao=(
                f"Status do agendamento de {agendamento.cliente_nome} "
                f"alterado de {status_anterior} para {novo_status}."
            ),
            terapeuta_id=agendamento.terapeuta_id,
            terapeuta_nome=terapeuta.nome,
        )

        db.session.commit()

        flash("Status do agendamento atualizado!", "success")

    except ValueError as erro:
        db.session.rollback()
        flash(str(erro), "danger")

    except Exception:
        db.session.rollback()
        current_app.logger.exception(
            "Erro ao alterar status do agendamento."
        )
        flash("Não foi possível alterar o status.", "danger")

    return redirect(url_for("admin.agenda"))