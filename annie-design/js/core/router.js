/* ==========================================================================
   ANNIE — Enrutador por hash (#/ruta/:param?query).
   Funciona abriendo index.html directamente (file://), sin servidor.
   Equivalente Flutter: rutas con nombre en app/router.dart.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.router = (function () {
  const routes = [];
  const stack = []; // historial interno para decidir el comportamiento de "Volver"
  let onChange = null;

  /** Registra una ruta, p. ej. define('/garment/:id', 'garmentDetail'). */
  function define(pattern, screen) {
    const keys = [];
    const source = pattern.replace(/:([a-zA-Z]+)/g, (_, key) => { keys.push(key); return '([^/]+)'; });
    routes.push({ pattern, screen, keys, regex: new RegExp(`^${source}$`) });
  }

  function current() {
    const hash = window.location.hash.replace(/^#/, '') || '/';
    const [path, qs] = hash.split('?');
    return { path, query: new URLSearchParams(qs || '') };
  }

  function resolve(path) {
    for (const r of routes) {
      const m = r.regex.exec(path);
      if (m) {
        const params = {};
        r.keys.forEach((k, i) => { params[k] = decodeURIComponent(m[i + 1]); });
        return { screen: r.screen, params };
      }
    }
    return null;
  }

  function navigate(path, opts) {
    if (opts && opts.replace) {
      if (stack.length) stack.pop();
      window.location.replace(`#${path}`);
    } else {
      window.location.hash = path;
    }
  }

  /** Vuelve atrás dentro de la app; si no hay historial, va a `fallback`. */
  function back(fallback) {
    if (stack.length > 1) {
      window.history.back();
    } else {
      navigate(fallback || '/home', { replace: true });
    }
  }

  function track() {
    const hash = window.location.hash;
    if (stack.length > 1 && stack[stack.length - 2] === hash) stack.pop();
    else if (stack[stack.length - 1] !== hash) stack.push(hash);
  }

  function start(handler) {
    onChange = handler;
    window.addEventListener('hashchange', () => { track(); onChange(); });
    track();
    onChange();
  }

  return { define, current, resolve, navigate, back, start };
})();
