
import uuid
from pathlib import Path

from flask import (
    current_app,
    abort,
    flash,
    redirect,
    render_template,
    request,
    url_for,
)

from sqlalchemy import func
from sqlalchemy.orm.attributes import flag_modified

from werkzeug.security import generate_password_hash
from werkzeug.utils import secure_filename

from app.extensions import db

from app.models import (
    Terapeuta,
    TerapeutaArquivada,
    CatalogoAtendimento,
    StatusEquipe,
    Ensaio,
    Unidade,
    AcessoTerapeuta,
)

from app.routes.admin.helpers import (
    login_obrigatorio,
    buscar_administrador_logado,
    verificar_acesso_terapeuta,
    verificar_acesso_terapeuta_arquivada,
    registrar_atividade,
    validar_csrf,
    consulta_terapeutas_nao_arquivadas,
)

from app.routes.admin import admin_bp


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
# ADICIONAR TERAPEUTA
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

            unidade_id = request.form.get(
                "unidade_id", ""
            ).strip()

            unidade_obj = db.session.get(
                Unidade,
                unidade_id
            )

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

        tipos_validos = {
            item.valor for item in catalogo
        }

        if (
            not tipos_atendimento
            or not set(tipos_atendimento).issubset(tipos_validos)
        ):
            flash(
                "Selecione pelo menos um atendimento válido.",
                "danger",
            )
            return exibir_formulario()

        status_validos = {
            item.valor for item in status_disponiveis
        }

        if status_equipe and status_equipe not in status_validos:
            flash(
                "Selecione um status de equipe válido.",
                "danger"
            )
            return exibir_formulario()

        terapeuta_id = "ANV-TRP-" + uuid.uuid4().hex[:8].upper()

        extensoes_permitidas = {
            ".jpg", ".jpeg", ".png", ".webp"
        }

        limite_foto = 8 * 1024 * 1024

        pasta_fotos = (
            Path(__file__).resolve().parents[2]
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

            pasta_fotos.mkdir(
                parents=True,
                exist_ok=True
            )

            pasta_ensaio = (
                pasta_fotos / terapeuta_id / "ensaio"
            )

            for arquivo, identificador in uploads:

                extensao = Path(
                    secure_filename(arquivo.filename)
                ).suffix.lower()

                nome_arquivo = uuid.uuid4().hex + extensao

                if identificador.startswith("ensaio_"):

                    pasta_ensaio.mkdir(
                        parents=True,
                        exist_ok=True
                    )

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

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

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
                Unidade,
                unidade_id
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

        tipos_validos = {
            item.valor for item in catalogo
        }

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
            Path(__file__).resolve().parents[2]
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

            campo_privacidade = (
                f"privacidade_foto_ensaio_{indice}"
            )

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

            pasta_base.mkdir(
                parents=True,
                exist_ok=True
            )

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

                    flag_modified(
                        ensaio,
                        "fotografias"
                    )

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

            print(
                "OBJETO ENSAIO:",
                ensaio.id if ensaio else None
            )

            if ensaio:

                print(
                    "ALTERADO NA SESSÃO:",
                    db.session.is_modified(
                        ensaio,
                        include_collections=True
                    )
                )

                print(
                    "TOTAL DE FOTOS:",
                    len(ensaio.fotografias or [])
                )

                for foto in ensaio.fotografias or []:
                    print(
                        "ORDEM:", foto.get("ordem"),
                        "| FOTO:", foto.get("foto"),
                        "| PUBLICA:", repr(foto.get("publica")),
                        "| TIPO:", type(foto.get("publica")).__name__
                    )

            print("===============================================")

            db.session.commit()

            print(
                "ID:",
                ensaio.id if ensaio else None
            )

            print(
                "TERAPEUTA:",
                ensaio.terapeuta_id if ensaio else None
            )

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

        # Correção: static fica dentro de app, portanto parents[2].
        pasta_static = (
            Path(__file__).resolve().parents[2] / "static"
        ).resolve()

        pasta_permitida = pasta_base.resolve()

        fotos_em_uso = set()

        def registrar_foto_em_uso(caminho):

            if not isinstance(caminho, str) or not caminho:
                return

            arquivo = (
                pasta_static / caminho
            ).resolve()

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

            arquivo = (
                pasta_static / caminho_relativo
            ).resolve()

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
# CONFIGURAR ACESSO À ÁREA DA TERAPEUTA
# ==================================================

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/acesso",
    methods=["POST"]
)
@login_obrigatorio
def configurar_acesso_terapeuta(terapeuta_id):

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)

    validar_csrf()

    email = request.form.get(
        "email", ""
    ).strip().lower()

    senha = request.form.get(
        "senha", ""
    )

    if not email:
        flash(
            "Informe o e-mail da terapeuta.",
            "danger"
        )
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

    # Uma senha é obrigatória ao criar uma conta.
    if acesso is None and not senha:
        flash(
            "Defina uma senha para criar o acesso.",
            "danger"
        )
        return redirect(url_for(
            "admin.editar_terapeuta",
            terapeuta_id=terapeuta_id
        ))

    # Validação também no servidor.
    if senha and len(senha) < 8:
        flash(
            "A senha deve possuir pelo menos 8 caracteres.",
            "danger"
        )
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

        # Senha vazia mantém a senha atual.
        if senha:
            acesso.senha_hash = generate_password_hash(senha)

    try:

        db.session.commit()

    except Exception:

        db.session.rollback()
        current_app.logger.exception(
            "Erro ao configurar o acesso da terapeuta %s",
            terapeuta_id
        )

        flash(
            "Não foi possível salvar o acesso. Verifique se o e-mail já está cadastrado.",
            "danger"
        )

        return redirect(url_for(
            "admin.editar_terapeuta",
            terapeuta_id=terapeuta_id
        ))

    flash(
        "Acesso da terapeuta salvo com sucesso.",
        "success"
    )

    return redirect(url_for(
        "admin.editar_terapeuta",
        terapeuta_id=terapeuta_id
    ))


# ==================================================
# ATIVAR / DESATIVAR TERAPEUTA
# ==================================================

@admin_bp.route(
    "/terapeutas/<string:terapeuta_id>/alternar",
    methods=["POST"],
)
@login_obrigatorio
def alternar_terapeuta(terapeuta_id):

    validar_csrf()

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

    if terapeuta is None:
        abort(404)

    verificar_acesso_terapeuta(terapeuta)

    administrador = buscar_administrador_logado()

    if db.session.get(TerapeutaArquivada, terapeuta_id):
        abort(404)

    terapeuta.ativo = not terapeuta.ativo

    acao = (
        "ativacao" if terapeuta.ativo
        else "desativacao"
    )

    situacao = (
        "ativada" if terapeuta.ativo
        else "desativada"
    )

    registrar_atividade(
        acao=acao,
        descricao=f"Terapeuta {terapeuta.nome} foi {situacao}.",
        terapeuta_id=terapeuta.id,
        terapeuta_nome=terapeuta.nome,
    )

    db.session.commit()

    flash(
        "Status da terapeuta atualizado.",
        "success"
    )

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

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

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

    flash(
        "Terapeuta arquivada com sucesso.",
        "success"
    )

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

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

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
    # Correção: static fica dentro de app, portanto parents[2].
    pasta_static = (
        Path(__file__).resolve().parents[2] / "static"
    ).resolve()

    # Reúne os caminhos das fotos do cadastro.
    fotos_para_excluir = set()

    def adicionar_foto(caminho):

        if not isinstance(caminho, str) or not caminho:
            return

        arquivo = (
            pasta_static / caminho
        ).resolve()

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

            caminho = getattr(
                registro,
                campo,
                None
            )

            if isinstance(caminho, str) and caminho:

                arquivo = (
                    pasta_static / caminho
                ).resolve()

                fotos_compartilhadas.add(arquivo)

    for ensaio in outros_ensaios:

        for foto in ensaio.fotografias or []:

            if isinstance(foto, dict):

                caminho = foto.get("foto")

                if isinstance(caminho, str) and caminho:

                    arquivo = (
                        pasta_static / caminho
                    ).resolve()

                    fotos_compartilhadas.add(arquivo)

    try:

        # Exclui os ensaios associados.
        for ensaio in ensaios:
            db.session.delete(ensaio)

        # IMPORTANTE:
        # Remove a conta de acesso antes da terapeuta.
        # AcessoTerapeuta possui chave estrangeira para Terapeuta.
        acesso = AcessoTerapeuta.query.filter_by(
            terapeuta_id=terapeuta_id
        ).first()

        if acesso is not None:
            db.session.delete(acesso)

        # Exclui o cadastro original.
        if terapeuta is not None:
            db.session.delete(terapeuta)

        # Exclui também o cadastro arquivado.
        if arquivada is not None:
            db.session.delete(arquivada)

        # Registra a exclusão no histórico.
        registrar_atividade(
            acao="exclusao",
            descricao=(
                f"Terapeuta {nome_excluido} "
                f"foi excluída definitivamente."
            ),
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

    arquivada = db.session.get(
        TerapeutaArquivada,
        terapeuta_id
    )

    if arquivada is None:
        abort(404)

    verificar_acesso_terapeuta_arquivada(arquivada)

    terapeuta = db.session.get(
        Terapeuta,
        terapeuta_id
    )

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

    flash(
        "Terapeuta reativada com sucesso!",
        "success"
    )

    return redirect(url_for("admin.terapeutas_arquivadas"))
