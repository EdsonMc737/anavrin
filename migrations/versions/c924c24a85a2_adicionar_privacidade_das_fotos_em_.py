
"""Adicionar privacidade das fotos em terapeutas arquivadas

Revision ID: c924c24a85a2
Revises: a889dee1c08b
Create Date: 2026-12-16 13:28:58.367842
"""

from alembic import op
import sqlalchemy as sa


revision = "c924c24a85a2"
down_revision = "a889dee1c08b"
branch_labels = None
depends_on = None


def upgrade():
    with op.batch_alter_table("terapeutas_arquivadas") as batch_op:
        batch_op.add_column(
            sa.Column(
                "foto_apresentacao_publica",
                sa.Boolean(),
                server_default=sa.text("true"),
                nullable=False,
            )
        )

        batch_op.add_column(
            sa.Column(
                "foto_perfil_publica",
                sa.Boolean(),
                server_default=sa.text("true"),
                nullable=False,
            )
        )


def downgrade():
    with op.batch_alter_table("terapeutas_arquivadas") as batch_op:
        batch_op.drop_column("foto_perfil_publica")
        batch_op.drop_column("foto_apresentacao_publica")
