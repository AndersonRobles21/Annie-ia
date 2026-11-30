/* ==========================================================================
   ANNIE — Arranque: tema, rutas, navegación principal y acciones globales.
   Cada pantalla (js/screens/*.js) expone:
     { layout: 'main'|'secondary'|'auth', nav?, title, public?,
       render(ctx) -> HTML, mount?(el, ctx) }
   ctx: { params, query, isRefresh, refresh(), onCleanup(fn) }
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

/* ---- Tema claro / oscuro / sistema ---- */
Annie.theme = (function () {
  const media = window.matchMedia ? window.matchMedia('(prefers-color-scheme: dark)') : null;
  let override = null; // solo para el modo revisión (?theme=dark)

  function resolved() {
    const pref = override || Annie.store.getPrefs().theme;
    if (pref === 'light' || pref === 'dark') return pref;
    return media && media.matches ? 'dark' : 'light';
  }

  function apply() {
    const theme = resolved();
    document.documentElement.dataset.theme = theme;
    const meta = document.querySelector('meta[name="theme-color"]');
    if (meta) meta.setAttribute('content', theme === 'dark' ? '#141117' : '#FAF8F5');
  }

  function set(pref) {
    override = null;
    Annie.store.setPref('theme', pref);
    apply();
  }

  function preview(pref) {
    override = pref;
    apply();
  }

  if (media && media.addEventListener) media.addEventListener('change', apply);
  return { apply, set, preview, resolved };
})();

(function () {
  const { $ } = Annie.dom;
  const app = $('#app');
  const view = $('#view');
  const nav = $('#nav');
  let cleanups = [];

  /* ---- Rutas ---- */
  const R = Annie.router;
  R.define('/welcome', 'welcome');
  R.define('/login', 'login');
  R.define('/register', 'register');
  R.define('/forgot', 'forgot');
  R.define('/home', 'home');
  R.define('/wardrobe', 'wardrobe');
  R.define('/garment/:id', 'garmentDetail');
  R.define('/add', 'addGarment');
  R.define('/outfits', 'outfits');
  R.define('/outfit/:id', 'outfitDetail');
  R.define('/builder', 'builder');
  R.define('/avatar', 'avatar');
  R.define('/profile', 'profile');

  const NAV_ITEMS = [
    { key: 'home', href: '#/home', label: 'Inicio', icon: 'home' },
    { key: 'wardrobe', href: '#/wardrobe', label: 'Armario', icon: 'hanger' },
    { key: 'add' },
    { key: 'outfits', href: '#/outfits', label: 'Outfits', icon: 'sparkles' },
    { key: 'profile', href: '#/profile', label: 'Perfil', icon: 'user' }
  ];

  function renderNav(active) {
    nav.innerHTML = '<span class="nav__brand" aria-hidden="true">ANNIE</span>' + NAV_ITEMS.map((item) => {
      if (item.key === 'add') {
        return `<a class="nav__add" href="#/add" aria-label="Agregar prenda"><span class="nav__add-btn">${Annie.icon('plus')}</span><span class="nav__add-label">Agregar</span></a>`;
      }
      const current = item.key === active ? 'aria-current="page"' : '';
      return `<a class="nav__item" href="${item.href}" ${current}><span class="nav__indicator">${Annie.icon(item.icon)}</span>${item.label}</a>`;
    }).join('');
  }

  function runCleanups() {
    cleanups.forEach((fn) => { try { fn(); } catch (e) { /* ignorar */ } });
    cleanups = [];
  }

  function render(opts) {
    const { path, query } = R.current();
    const match = R.resolve(path);
    const session = Annie.store.getSession();

    if (!match) return R.navigate(session ? '/home' : '/welcome', { replace: true });
    const screen = Annie.screens[match.screen];
    if (!screen) return R.navigate('/home', { replace: true });
    if (!screen.public && !session) return R.navigate('/welcome', { replace: true });
    if (screen.layout === 'auth' && session) return R.navigate('/home', { replace: true });

    Annie.overlay.closeActive();
    runCleanups();

    const keepScroll = opts && opts.keepScroll ? window.scrollY : 0;
    const ctx = {
      params: match.params,
      query,
      isRefresh: !!(opts && opts.keepScroll),
      refresh: () => render({ keepScroll: true }),
      onCleanup: (fn) => cleanups.push(fn)
    };

    app.classList.toggle('is-auth', screen.layout === 'auth');
    app.classList.toggle('is-secondary', screen.layout === 'secondary');
    renderNav(screen.nav);

    const host = document.createElement('div');
    host.innerHTML = screen.render(ctx);
    view.replaceChildren(host);
    if (screen.mount) screen.mount(host, ctx);

    document.title = `${screen.title || 'ANNIE'} · ANNIE`;
    window.scrollTo(0, keepScroll);
    if (!opts || !opts.keepScroll) view.focus({ preventScroll: true });
  }

  /* ---- Acciones globales (delegación) ---- */
  document.addEventListener('click', (e) => {
    const navEl = e.target.closest('[data-nav]');
    if (navEl) {
      e.preventDefault();
      if (navEl.dataset.nav === 'back') R.back(navEl.dataset.fallback);
      else R.navigate(navEl.dataset.nav);
      return;
    }

    const action = e.target.closest('[data-action]');
    if (!action) return;
    const id = action.dataset.id;

    switch (action.dataset.action) {
      case 'toggle-garment-fav': {
        e.preventDefault();
        const on = Annie.store.toggleGarmentFavorite(id);
        syncFavButtons('toggle-garment-fav', id, on);
        Annie.toast(on ? 'Prenda agregada a favoritos' : 'Prenda quitada de favoritos');
        document.dispatchEvent(new CustomEvent('annie:data', { detail: { type: 'garment', id } }));
        break;
      }
      case 'toggle-outfit-fav': {
        e.preventDefault();
        const on = Annie.store.toggleOutfitFavorite(id);
        syncFavButtons('toggle-outfit-fav', id, on);
        Annie.toast(on ? 'Outfit agregado a favoritos' : 'Outfit quitado de favoritos');
        document.dispatchEvent(new CustomEvent('annie:data', { detail: { type: 'outfit', id } }));
        break;
      }
      case 'toggle-password': {
        const input = action.parentElement.querySelector('input');
        const show = input.type === 'password';
        input.type = show ? 'text' : 'password';
        action.setAttribute('aria-pressed', String(show));
        action.setAttribute('aria-label', show ? 'Ocultar contraseña' : 'Mostrar contraseña');
        action.innerHTML = Annie.icon(show ? 'eyeOff' : 'eye', { size: 'sm' });
        break;
      }
      default:
        break;
    }
  });

  /** Actualiza en el sitio todos los botones de favorito de un elemento. */
  function syncFavButtons(actionName, id, on) {
    Annie.dom.$$(`[data-action="${actionName}"][data-id="${CSS.escape(id)}"]`).forEach((btn) => {
      btn.setAttribute('aria-pressed', String(on));
      btn.setAttribute('aria-label', on ? 'Quitar de favoritos' : 'Agregar a favoritos');
      const svg = btn.querySelector('svg');
      if (svg) svg.classList.toggle('icon--fill', on);
    });
  }

  /* ---- Modo revisión (capturas y pruebas) ----
     ?preview=1    inicia una sesión de demostración
     ?preview=auth no inicia sesión (pantallas de autenticación)
     &theme=light|dark fuerza el tema sin guardarlo */
  const search = new URLSearchParams(window.location.search);
  const previewMode = search.get('preview');
  if (previewMode === '1' && !Annie.store.getSession()) {
    Annie.store.startSession({ email: Annie.store.getProfile().email });
  }
  if (previewMode === '1' || previewMode === 'auth') {
    const t = search.get('theme');
    if (t === 'dark' || t === 'light') Annie.theme.preview(t);
  }

  Annie.theme.apply();
  R.start(render);
})();
