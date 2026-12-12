"""Criar tabela de acessos dos terapeutas."""

from alembic import op
import sqlalchemy as sa


revision = "36eb59682669"
down_revision = "4a68321a409a"
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        "acessos_terapeutas",
        sa.Column("terapeuta_id", sa.String(50), nullable=False),
        sa.Column("email", sa.String(255), nullable=False),
        sa.Column("senha_hash", sa.Text(), nullable=False),
        sa.Column(
            "presenca",
            sa.String(20),
            nullable=False,
            server_default=sa.text("'fora'")
        ),
        sa.Column(
            "ultima_alteracao_presenca",
            sa.DateTime(),
            nullable=True
        ),
        sa.ForeignKeyConstraint(
            ["terapeuta_id"],
            ["terapeutas.id"],
            name="fk_acessos_terapeutas_terapeuta_id"
        ),
        sa.PrimaryKeyConstraint("terapeuta_id"),
        sa.UniqueConstraint("email", name="uq_acessos_terapeutas_email")
    )


def downgrade():
    op.drop_table("acessos_terapeutas")
