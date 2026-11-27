
from app.extensions import db


class Terapeuta(db.Model):
    __tablename__ = "terapeutas"

    id = db.Column(db.String(50), primary_key=True)
    status_equipe = db.Column(db.String(100), nullable=True)
    foto_apresentacao = db.Column(db.String(255), nullable=True)
    foto_perfil = db.Column(db.String(255), nullable=True)
    nome = db.Column(db.String(150), nullable=False)
    signo = db.Column(db.String(50), nullable=True)
    unidade = db.Column(db.String(100), nullable=True)
    idade = db.Column(db.Integer, nullable=True)
    experiencia = db.Column(db.String(100), nullable=True)
    tipos_atendimento = db.Column(db.JSON, nullable=False)
    ativo = db.Column(db.Boolean, nullable=False, default=True)

    def get(self, chave, padrao=None):
        return getattr(self, chave, padrao)


class Administrador(db.Model):
    __tablename__ = "administradores"

    id = db.Column(db.String(50), primary_key=True)
    nome = db.Column(db.String(150), nullable=False)
    email = db.Column(db.String(255), nullable=False, unique=True)
    senha_hash = db.Column(db.Text, nullable=False)
    ativo = db.Column(db.Boolean, nullable=False, default=True)

    def get(self, chave, padrao=None):
        return getattr(self, chave, padrao)


class TerapeutaArquivada(db.Model):
    __tablename__ = "terapeutas_arquivadas"

    id = db.Column(db.String(50), primary_key=True)
    status_equipe = db.Column(db.String(100), nullable=True)
    foto_apresentacao = db.Column(db.String(255), nullable=True)
    foto_perfil = db.Column(db.String(255), nullable=True)
    nome = db.Column(db.String(150), nullable=False)
    signo = db.Column(db.String(50), nullable=True)
    unidade = db.Column(db.String(100), nullable=True)
    idade = db.Column(db.Integer, nullable=True)
    experiencia = db.Column(db.String(100), nullable=True)
    tipos_atendimento = db.Column(db.JSON, nullable=False)
    ativo = db.Column(db.Boolean, nullable=False, default=False)

    def get(self, chave, padrao=None):
        return getattr(self, chave, padrao)


class Ensaio(db.Model):
    __tablename__ = "ensaios"

    chave = db.Column(db.Integer, primary_key=True, autoincrement=True)
    id = db.Column(db.String(50), nullable=False)
    terapeuta_id = db.Column(
        db.String(50),
        db.ForeignKey("terapeutas.id"),
        nullable=False
    )
    nome = db.Column(db.String(150), nullable=False)
    fotografias = db.Column(db.JSON, nullable=False)


class CatalogoAtendimento(db.Model):
    __tablename__ = "catalogo_atendimentos"

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    ordem = db.Column(db.Integer, nullable=False, unique=True)
    valor = db.Column(db.String(150), nullable=False, unique=True)


class StatusEquipe(db.Model):
    __tablename__ = "status_equipe"

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)
    ordem = db.Column(db.Integer, nullable=False, unique=True)
    valor = db.Column(db.String(100), nullable=False, unique=True)


class HistoricoAtividade(db.Model):
    __tablename__ = "historico_atividades"

    id = db.Column(db.Integer, primary_key=True, autoincrement=True)

    administrador_id = db.Column(
        db.String(50),
        db.ForeignKey("administradores.id", ondelete="SET NULL"),
        nullable=True
    )

    administrador_nome = db.Column(db.String(150), nullable=True)

    acao = db.Column(db.String(50), nullable=False)

    descricao = db.Column(db.Text, nullable=False)

    terapeuta_id = db.Column(db.String(50), nullable=True)

    terapeuta_nome = db.Column(db.String(150), nullable=True)

    data_hora = db.Column(
        db.DateTime(timezone=True),
        nullable=False,
        server_default=db.func.now()
    )


class Agendamento(db.Model):
    __tablename__ = "agendamentos"

    id = db.Column(db.String(50), primary_key=True, default=lambda: str(__import__("uuid").uuid4()))

    terapeuta_id = db.Column(
        db.String(50),
        db.ForeignKey("terapeutas.id"),
        nullable=False
    )

    cliente_nome = db.Column(db.String(150), nullable=False)
    cliente_telefone = db.Column(db.String(30), nullable=True)
    tipo_atendimento = db.Column(db.String(150), nullable=False)

    data = db.Column(db.Date, nullable=False)
    hora_inicio = db.Column(db.Time, nullable=False)
    hora_fim = db.Column(db.Time, nullable=False)

    status = db.Column(
        db.String(20),
        nullable=False,
        default="agendado"
    )

    observacoes = db.Column(db.Text, nullable=True)

    criado_em = db.Column(
        db.DateTime(timezone=True),
        nullable=False,
        server_default=db.func.now()
    )

    atualizado_em = db.Column(
        db.DateTime(timezone=True),
        nullable=False,
        server_default=db.func.now(),
        onupdate=db.func.now()
    )
