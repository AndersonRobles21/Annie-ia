"""Límite de peticiones en memoria, por clave (normalmente la IP).

Ventana deslizante sencilla, suficiente para un solo proceso. Si el backend
se escala a varios procesos, sustituir por un almacén compartido.
"""

import time
from collections import defaultdict, deque
from collections.abc import Callable
from threading import Lock


class RateLimiter:
    def __init__(
        self,
        max_requests: int,
        window_seconds: float = 60,
        clock: Callable[[], float] = time.monotonic,
    ) -> None:
        self.max_requests = max_requests
        self.window_seconds = window_seconds
        self._clock = clock
        self._hits: dict[str, deque[float]] = defaultdict(deque)
        self._lock = Lock()

    def retry_after(self, key: str) -> int | None:
        """Registra la petición. Devuelve `None` si se permite o los segundos
        que faltan para poder repetirla."""
        if self.max_requests <= 0:
            return None
        now = self._clock()
        with self._lock:
            hits = self._hits[key]
            while hits and now - hits[0] >= self.window_seconds:
                hits.popleft()
            if len(hits) >= self.max_requests:
                return max(1, int(self.window_seconds - (now - hits[0])) + 1)
            hits.append(now)
            if len(self._hits) > 10_000:
                # Evita crecer sin fin con IPs que ya no vuelven.
                for stale in [k for k, v in self._hits.items() if not v]:
                    del self._hits[stale]
            return None
