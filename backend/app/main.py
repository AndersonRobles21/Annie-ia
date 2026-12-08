from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from app.api.routes.garments import router as garments_router
from app.api.routes.health import router as health_router
from app.api.routes.me import router as me_router
from app.core.config import settings

app = FastAPI(title=settings.app_name)

# En desarrollo, permite que la app Flutter web (servida en localhost con
# cualquier puerto) llame a la API desde el navegador.
if settings.is_development:
    app.add_middleware(
        CORSMiddleware,
        allow_origin_regex=r"^http://(localhost|127\.0\.0\.1)(:\d+)?$",
        allow_methods=["*"],
        allow_headers=["*"],
    )

app.include_router(health_router)
app.include_router(garments_router, prefix=settings.api_prefix)
app.include_router(me_router, prefix=settings.api_prefix)
