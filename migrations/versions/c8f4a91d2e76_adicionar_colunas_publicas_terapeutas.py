"""Adicionar colunas públicas aos terapeutas."""

from alembic import op
import sqlalchemy as sa


revision = "c8f4a91d2e76"
down_revision = "36eb59682669"
branch_labels = None
depends_on = None


def upgrade():
    op.add_column(
        "terapeutas",
        sa.Column(
            "foto_apresentacao_publica",
            sa.Boolean(),
            nullable=False,
            server_default=sa.true()
        )
    )

    op.add_column(
        "terapeutas",
        sa.Column(
            "foto_perfil_publica",
            sa.Boolean(),
            nullable=False,
            server_default=sa.true()
        )
    )


def downgrade():
    op.drop_column("terapeutas", "foto_perfil_publica")
    op.drop_column("terapeutas", "foto_apresentacao_publica")