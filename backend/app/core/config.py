from pathlib import Path

from pydantic import SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict

BACKEND_DIR = Path(__file__).resolve().parents[2]


class Settings(BaseSettings):
    app_name: str = "ANNIE API"
    environment: str = "production"
    api_prefix: str = "/api/v1"

    # PostgreSQL de Supabase (cadena de conexión con contraseña: secreta).
    # Sin ella, los endpoints que usan la base responden 503.
    database_url: SecretStr | None = None

    # Supabase Auth. Con `supabase_url` el servidor verifica los JWT con las
    # claves públicas del proyecto (JWKS), sin ningún secreto.
    # `supabase_jwt_secret` solo hace falta en proyectos antiguos que firman
    # con HS256 («Legacy JWT secret» en el panel de Supabase).
    supabase_url: str | None = None
    supabase_jwt_secret: SecretStr | None = None
    jwt_audience: str = "authenticated"

    # IA de imágenes (Gemini, nivel gratuito). Sin clave, el análisis
    # responde 503 (no configurado).
    gemini_api_key: SecretStr | None = None
    gemini_model: str = "gemini-3.5-flash-lite"
    gemini_base_url: str = "https://generativelanguage.googleapis.com/v1beta"
    ai_timeout_seconds: float = 30
    # Análisis permitidos por cliente (usuario o IP) y minuto, para no agotar
    # la cuota gratuita. 0 lo desactiva.
    analyze_rate_limit_per_minute: int = 10

    model_config = SettingsConfigDict(
        env_file=BACKEND_DIR / ".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    @property
    def is_development(self) -> bool:
        return self.environment == "development"


settings = Settings()
