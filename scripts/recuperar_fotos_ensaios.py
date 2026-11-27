
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app import create_app
from app.models import Ensaio


MAPA_TERAPEUTAS = {
    "ANV-TRP-0001": "RitaLorena",
    "ANV-TRP-0002": "AndreaBrito",
    "ANV-TRP-0003": "AntonellaRosa",
    "ANV-TRP-0004": "CarolineDrumond",
    "ANV-TRP-0005": "CatarinaLuna",
    "ANV-TRP-0006": "MariaMata",
    "ANV-TRP-0007": "IsadoraCunha",
    "ANV-TRP-0008": "SarahAlmeida",
    "ANV-TRP-0009": "IsabellyLaura",
    "ANV-TRP-0010": "LaraAurora",
    "ANV-TRP-0011": "SophiaBarbosa",
    "ANV-TRP-0012": "IsabellyGomes",
}

EXTENSOES = {".jpg", ".jpeg", ".png", ".webp"}


def ordem_natural(caminho):
    return [
        int(parte) if parte.isdigit() else parte.lower()
        for parte in re.split(r"(\d+)", caminho.name)
    ]


def main():
    confirmar = "--confirmar" in sys.argv

    app = create_app()

    with app.app_context():
        base = Path("app/static/img/terapeutas")
        atualizacoes = []

        for terapeuta_id, pasta in MAPA_TERAPEUTAS.items():
            ensaios = (
                Ensaio.query
                .filter_by(terapeuta_id=terapeuta_id)
                .order_by(Ensaio.chave)
                .all()
            )

            if len(ensaios) != 1:
                raise RuntimeError(
                    f"{terapeuta_id}: esperado 1 ensaio, "
                    f"encontrado {len(ensaios)}. Nada foi gravado."
                )

            pasta_ensaio = base / pasta / "ensaio"

            if not pasta_ensaio.is_dir():
                raise RuntimeError(
                    f"Pasta não encontrada: {pasta_ensaio}"
                )

            arquivos = sorted(
                [
                    arquivo
                    for arquivo in pasta_ensaio.iterdir()
                    if arquivo.is_file()
                    and arquivo.suffix.lower() in EXTENSOES
                ],
                key=ordem_natural,
            )

            if not arquivos:
                raise RuntimeError(
                    f"Nenhuma foto encontrada em {pasta_ensaio}"
                )

            fotografias = [
                {
                    "foto": (
                        f"img/terapeutas/{pasta}/ensaio/"
                        f"{arquivo.name}"
                    ),
                    "descricao": arquivo.stem,
                    "ordem": indice,
                }
                for indice, arquivo in enumerate(arquivos, start=1)
            ]

            atualizacoes.append((ensaios[0], fotografias))

            print(
                f"{terapeuta_id} | {pasta} | "
                f"{len(fotografias)} fotografias"
            )

        print()
        print("Total de ensaios verificados:", len(atualizacoes))
        print(
            "Total de fotografias:",
            sum(len(fotos) for _, fotos in atualizacoes),
        )

        if not confirmar:
            print()
            print("SIMULAÇÃO: nenhuma alteração foi gravada.")
            print(
                "Se a conferência estiver correta, execute "
                "novamente com --confirmar."
            )
            return

        try:
            for ensaio, fotografias in atualizacoes:
                ensaio.fotografias = fotografias

            db_session = Ensaio.query.session
            db_session.commit()

            print()
            print("RECUPERAÇÃO CONCLUÍDA COM SUCESSO!")

        except Exception:
            Ensaio.query.session.rollback()
            raise


if __name__ == "__main__":
    main()
s