
"""Criar unidades e perfis de acesso

Revision ID: 5a7abaeb31cf
Revises: cae3680d7978
"""
from alembic import op
import sqlalchemy as sa


revision = '5a7abaeb31cf'
down_revision = 'cae3680d7978'
branch_labels = None
depends_on = None


def upgrade():
    # 1. Criar tabela de unidades
    op.create_table(
        'unidades',
        sa.Column('id', sa.String(50), primary_key=True),
        sa.Column('nome', sa.String(100), nullable=False),
        sa.Column(
            'ativo',
            sa.Boolean(),
            nullable=False,
            server_default=sa.true()
        ),
        sa.UniqueConstraint('nome')
    )

    # 2. Cadastrar as duas unidades
    op.bulk_insert(
        sa.table(
            'unidades',
            sa.column('id', sa.String),
            sa.column('nome', sa.String),
            sa.column('ativo', sa.Boolean)
        ),
        [
            {
                'id': 'jardim-paulista',
                'nome': 'Jardim Paulista',
                'ativo': True
            },
            {
                'id': 'brooklin',
                'nome': 'Brooklin',
                'ativo': True
            }
        ]
    )

    # 3. Adicionar vínculos de unidade aos terapeutas
    op.add_column(
        'terapeutas',
        sa.Column('unidade_id', sa.String(50), nullable=True)
    )

    op.add_column(
        'terapeutas_arquivadas',
        sa.Column('unidade_id', sa.String(50), nullable=True)
    )

    # 4. Adicionar perfil e unidade aos administradores
    op.add_column(
        'administradores',
        sa.Column(
            'perfil',
            sa.String(30),
            nullable=False,
            server_default='central'
        )
    )

    op.add_column(
        'administradores',
        sa.Column('unidade_id', sa.String(50), nullable=True)
    )

    # 5. Criar chaves estrangeiras
    op.create_foreign_key(
        'fk_terapeutas_unidade',
        'terapeutas',
        'unidades',
        ['unidade_id'],
        ['id']
    )

    op.create_foreign_key(
        'fk_terapeutas_arquivadas_unidade',
        'terapeutas_arquivadas',
        'unidades',
        ['unidade_id'],
        ['id']
    )

    op.create_foreign_key(
        'fk_administradores_unidade',
        'administradores',
        'unidades',
        ['unidade_id'],
        ['id']
    )

    # 6. Migrar os terapeutas ativos
    op.execute("""
        UPDATE terapeutas
        SET unidade_id = CASE
            WHEN lower(trim(unidade)) = 'jardins'
                THEN 'jardim-paulista'
            WHEN lower(trim(unidade)) = 'morumbi'
                THEN 'brooklin'
            ELSE NULL
        END
    """)

    # 7. Migrar os terapeutas arquivados
    op.execute("""
        UPDATE terapeutas_arquivadas
        SET unidade_id = CASE
            WHEN lower(trim(unidade)) = 'jardins'
                THEN 'jardim-paulista'
            WHEN lower(trim(unidade)) = 'morumbi'
                THEN 'brooklin'
            ELSE NULL
        END
    """)

    # 8. Configurar Edson como administrador central
    op.execute("""
        UPDATE administradores
        SET perfil = 'central',
            unidade_id = NULL
        WHERE lower(email) = lower('edsonm737@gmail.com')
    """)

    # 9. Atualizar Edson Moreira da Costa
    op.execute("""
        UPDATE administradores
        SET nome = 'Edson Moreira da Costa',
            perfil = 'central',
            unidade_id = NULL
        WHERE lower(email) = lower('edsonmoreira90@hotmail.com')
    """)

    # 10. Configurar Gabriel como responsável pelo Brooklin
    op.execute("""
        UPDATE administradores
        SET perfil = 'responsavel_unidade',
            unidade_id = 'brooklin'
        WHERE lower(email) = lower('gabriel@gmail.com')
    """)

    # 11. Manter a conta antiga, mas desativá-la
    op.execute("""
        UPDATE administradores
        SET ativo = false,
            perfil = 'central',
            unidade_id = NULL
        WHERE lower(email) = lower('admin@anavrin.com.br')
    """)


def downgrade():
    op.drop_constraint(
        'fk_administradores_unidade',
        'administradores',
        type_='foreignkey'
    )

    op.drop_constraint(
        'fk_terapeutas_arquivadas_unidade',
        'terapeutas_arquivadas',
        type_='foreignkey'
    )

    op.drop_constraint(
        'fk_terapeutas_unidade',
        'terapeutas',
        type_='foreignkey'
    )

    op.drop_column('administradores', 'unidade_id')
    op.drop_column('administradores', 'perfil')
    op.drop_column('terapeutas_arquivadas', 'unidade_id')
    op.drop_column('terapeutas', 'unidade_id')

    op.drop_table('unidades')
