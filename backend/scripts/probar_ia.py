"""Prueba el análisis con IA real (Gemini) sin la app.

Uso, desde la raíz del repositorio y con el entorno activado:

    python backend\\scripts\\probar_ia.py ruta\\a\\foto.jpg

Sin ruta, dibuja una camiseta de prueba. Usa la clave y el modelo de
`backend\\.env`; cada ejecución gasta un análisis de la cuota gratuita.
"""

import asyncio
import struct
import sys
import zlib
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app.ai.provider import AIProviderError  # noqa: E402
from app.api.routes.garments import get_garment_analyzer  # noqa: E402
from app.core.config import settings  # noqa: E402

MIME = {".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".png": "image/png", ".webp": "image/webp"}


def camiseta_png(size: int = 256) -> bytes:
    """PNG de una camiseta roja sobre fondo blanco, sin librerías externas."""

    def dentro(x: float, y: float) -> bool:
        cuerpo = 0.30 <= x <= 0.70 and 0.25 <= y <= 0.90
        mangas = 0.12 <= x <= 0.88 and 0.25 <= y <= 0.42 and abs(x - 0.5) <= 0.38 - (y - 0.25)
        cuello = (x - 0.5) ** 2 + (y - 0.22) ** 2 < 0.07**2
        return (cuerpo or mangas) and not cuello

    filas = b"".join(
        b"\x00"
        + b"".join(
            b"\xc8\x28\x28" if dentro(x / size, y / size) else b"\xff\xff\xff"
            for x in range(size)
        )
        for y in range(size)
    )

    def chunk(tipo: bytes, datos: bytes) -> bytes:
        return struct.pack(">I", len(datos)) + tipo + datos + struct.pack(">I", zlib.crc32(tipo + datos))

    return (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(filas))
        + chunk(b"IEND", b"")
    )


async def main() -> int:
    analyzer = get_garment_analyzer()
    if analyzer is None:
        print("Falta GEMINI_API_KEY en backend\\.env.")
        return 1
    if len(sys.argv) > 1:
        ruta = Path(sys.argv[1])
        mime = MIME.get(ruta.suffix.lower())
        if mime is None:
            print("Usa una foto .jpg, .png o .webp.")
            return 1
        imagen = ruta.read_bytes()
    else:
        print("Sin foto: se usa una camiseta roja dibujada.")
        imagen, mime = camiseta_png(), "image/png"

    print(f"Analizando con {settings.gemini_model}...")
    try:
        resultado = await analyzer.analyze(imagen, mime)
    except AIProviderError as error:
        print(f"Error: {error}")
        return 1
    print(resultado.model_dump_json(indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))
