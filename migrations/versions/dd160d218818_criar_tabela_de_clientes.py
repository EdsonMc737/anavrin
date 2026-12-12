
"""criar tabela de clientes

Revision ID: dd160d218818
Revises: 5a7abaeb31cf
"""

from alembic import op
import sqlalchemy as sa

revision = "dd160d218818"
down_revision = "5a7abaeb31cf"
branch_labels = None
depends_on = None

def upgrade():
    op.create_table(
        "clientes",

        sa.Column(
            "id",
            sa.String(length=50),
            nullable=False
        ),

        sa.Column(
            "unidade_id",
            sa.String(length=50),
            nullable=True
        ),

        sa.Column(
            "nome",
            sa.String(length=150),
            nullable=False
        ),

        sa.Column(
            "telefone",
            sa.String(length=30),
            nullable=False
        ),

        sa.Column(
            "email",
            sa.String(length=255),
            nullable=True
        ),

        sa.Column(
            "data_nascimento",
            sa.Date(),
            nullable=True
        ),

        sa.Column(
            "observacoes",
            sa.Text(),
            nullable=True
        ),

        sa.Column(
            "ativo",
            sa.Boolean(),
            nullable=False,
            server_default=sa.true()
        ),

        sa.Column(
            "criado_em",
            sa.DateTime(timezone=True),
            nullable=False,
            server_default=sa.func.now()
        ),

        sa.ForeignKeyConstraint(
            ["unidade_id"],
            ["unidades.id"],
            name="fk_clientes_unidade_id_unidades"
        ),

        sa.PrimaryKeyConstraint("id")
    )

def downgrade():
    op.drop_table("clientes")