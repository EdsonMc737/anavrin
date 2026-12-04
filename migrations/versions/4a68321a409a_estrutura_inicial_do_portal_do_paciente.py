
"""estrutura inicial do portal do paciente

Revision ID: 4a68321a409a
Revises: a25bc5ce6725
Create Date: 2026-12-01 18:47:40.267954
"""

from alembic import op
import sqlalchemy as sa


revision = '4a68321a409a'
down_revision = 'a25bc5ce6725'
branch_labels = None
depends_on = None


def upgrade():
    op.create_table(
        'acessos_clientes',
        sa.Column('cliente_id', sa.String(length=50), nullable=False),
        sa.Column('email', sa.String(length=255), nullable=False),
        sa.Column('senha_hash', sa.Text(), nullable=False),
        sa.Column('email_verificado', sa.Boolean(), nullable=False),
        sa.Column(
            'criado_em',
            sa.DateTime(timezone=True),
            server_default=sa.text('now()'),
            nullable=False
        ),
        sa.ForeignKeyConstraint(
            ['cliente_id'],
            ['clientes.id']
        ),
        sa.PrimaryKeyConstraint('cliente_id'),
        sa.UniqueConstraint('email')
    )

    op.create_table(
        'terapeutas_unidades',
        sa.Column('terapeuta_id', sa.String(length=50), nullable=False),
        sa.Column('unidade_id', sa.String(length=50), nullable=False),
        sa.ForeignKeyConstraint(
            ['terapeuta_id'],
            ['terapeutas.id']
        ),
        sa.ForeignKeyConstraint(
            ['unidade_id'],
            ['unidades.id']
        ),
        sa.PrimaryKeyConstraint('terapeuta_id', 'unidade_id')
    )

    with op.batch_alter_table('agendamentos', schema=None) as batch_op:
        batch_op.add_column(
            sa.Column('cliente_id', sa.String(length=50), nullable=True)
        )
        batch_op.add_column(
            sa.Column('unidade_id', sa.String(length=50), nullable=True)
        )
        batch_op.create_foreign_key(
            'fk_agendamentos_unidade_id_unidades',
            'unidades',
            ['unidade_id'],
            ['id']
        )
        batch_op.create_foreign_key(
            'fk_agendamentos_cliente_id_clientes',
            'clientes',
            ['cliente_id'],
            ['id']
        )

    with op.batch_alter_table('clientes', schema=None) as batch_op:
        batch_op.alter_column(
            'unidade_id',
            existing_type=sa.VARCHAR(length=50),
            nullable=True
        )


def downgrade():
    with op.batch_alter_table('clientes', schema=None) as batch_op:
        batch_op.alter_column(
            'unidade_id',
            existing_type=sa.VARCHAR(length=50),
            nullable=False
        )

    with op.batch_alter_table('agendamentos', schema=None) as batch_op:
        batch_op.drop_constraint(
            'fk_agendamentos_cliente_id_clientes',
            type_='foreignkey'
        )
        batch_op.drop_constraint(
            'fk_agendamentos_unidade_id_unidades',
            type_='foreignkey'
        )
        batch_op.drop_column('unidade_id')
        batch_op.drop_column('cliente_id')

    op.drop_table('terapeutas_unidades')
    op.drop_table('acessos_clientes')
