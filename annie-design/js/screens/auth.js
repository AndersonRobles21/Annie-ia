/* ==========================================================================
   ANNIE — Autenticación (solo demostración).
   Bienvenida, registro, inicio de sesión y recuperación de contraseña.
   No hay servidor: se valida el formulario y se crea una sesión local.
   Las contraseñas nunca se guardan.
   En Flutter: features/auth con Supabase Auth (docs/ARCHITECTURE.md).
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

(function () {
  const { esc } = Annie.dom;
  const ui = Annie.ui;
  const icon = (n, o) => Annie.icon(n, o);
  const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;

  const DEMO_NOTE = 'Prototipo de demostración: no se envían datos a ningún servidor.';

  function heroArt() {
    const garments = ['g02', 'g06', 'g09', 'g12'].map((id) => Annie.store.getGarment(id) || Annie.demoData.garments.find((g) => g.id === id));
    const skin = Annie.lookup.get('avatarSkinTones', 'tone2').hex;
    const tile = (g, cls) => `<div class="auth-hero__tile ${cls}">${ui.garmentMedia(g, { square: true, decorative: true })}</div>`;
    return `<div class="auth-hero__art" aria-hidden="true">
      ${tile(garments[0], 'auth-hero__tile--a')}
      ${tile(garments[2], 'auth-hero__tile--b')}
      ${tile(garments[3], 'auth-hero__tile--c')}
      <div class="auth-hero__avatar">${Annie.art.avatar(garments.filter(Boolean), { skin })}</div>
    </div>`;
  }

  function layout(content, opts) {
    const o = opts || {};
    return `<div class="auth ${o.compact ? 'auth--compact' : ''}">
      <section class="auth-hero">
        <div class="auth-hero__brand">ANNIE</div>
        ${heroArt()}
        <p class="auth-hero__tagline">Tu armario, organizado con inteligencia.</p>
      </section>
      <section class="auth__panel">
        <div class="auth__content">${content}</div>
      </section>
    </div>`;
  }

  function formHeader(title, subtitle) {
    return `<div class="auth__top"><button class="icon-btn" data-nav="back" data-fallback="/welcome" aria-label="Volver">${icon('back')}</button></div>
      <h1 class="headline">${esc(title)}</h1>
      <p class="muted">${esc(subtitle)}</p>`;
  }

  /** Simula una espera de red breve con el botón en estado de carga. */
  function withLoading(button, done) {
    const label = button.innerHTML;
    button.disabled = true;
    button.innerHTML = '<span class="spinner" style="border-top-color:currentColor"></span>';
    setTimeout(() => { button.disabled = false; button.innerHTML = label; done(); }, 700);
  }

  function validateEmail(root, value) {
    if (!value) return ui.setFieldError(root, 'email', 'Escribe tu correo.'), false;
    if (!EMAIL.test(value)) return ui.setFieldError(root, 'email', 'Revisa el formato del correo.'), false;
    ui.setFieldError(root, 'email', '');
    return true;
  }

  function clearOnInput(form) {
    form.addEventListener('input', (e) => {
      const f = e.target.closest('[data-field]');
      if (f) ui.setFieldError(form, f.dataset.field, '');
    });
  }

  /* ---- Bienvenida ---- */
  Annie.screens.welcome = {
    layout: 'auth',
    public: true,
    title: 'Bienvenida',
    render() {
      return layout(`
        <div class="stack-lg auth__welcome">
          <div class="stack-sm">
            <p class="label" style="color:var(--color-primary)">Armario digital</p>
            <h1 class="display">Viste mejor con lo que ya tienes</h1>
            <p class="muted">Fotografía tus prendas, organiza tu armario y descubre combinaciones pensadas para ti.</p>
          </div>
          <ul class="auth__features">
            <li>${icon('camera', { size: 'sm' })}Registra prendas con una foto</li>
            <li>${icon('sparkles', { size: 'sm' })}Recibe outfits y entiende por qué funcionan</li>
            <li>${icon('person', { size: 'sm' })}Visualiza combinaciones en tu avatar</li>
          </ul>
          <div class="stack-sm">
            <a class="btn btn--filled btn--block" href="#/register">Crear cuenta</a>
            <a class="btn btn--outlined btn--block" href="#/login">Ya tengo cuenta</a>
          </div>
          ${ui.notice(DEMO_NOTE)}
        </div>`);
    }
  };

  /* ---- Inicio de sesión ---- */
  Annie.screens.login = {
    layout: 'auth',
    public: true,
    title: 'Iniciar sesión',
    render() {
      return layout(`
        <form class="stack-lg" novalidate>
          ${formHeader('Hola de nuevo', 'Inicia sesión para ver tu armario.')}
          <div class="stack">
            ${ui.field({ name: 'email', label: 'Correo electrónico', type: 'email', autocomplete: 'email', inputmode: 'email', placeholder: 'tu@correo.com' })}
            ${ui.field({ name: 'password', label: 'Contraseña', type: 'password', autocomplete: 'current-password' })}
            <a class="btn btn--text btn--sm" style="align-self:flex-end" href="#/forgot">¿Olvidaste tu contraseña?</a>
          </div>
          <button class="btn btn--filled btn--block" type="submit">Iniciar sesión</button>
          <p class="body-sm muted" style="text-align:center">¿No tienes cuenta? <a href="#/register">Regístrate</a></p>
          ${ui.notice(DEMO_NOTE)}
        </form>`, { compact: true });
    },
    mount(el) {
      const form = el.querySelector('form');
      clearOnInput(form);
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        const email = form.email.value.trim();
        const password = form.password.value;
        let ok = validateEmail(form, email);
        if (!password) { ui.setFieldError(form, 'password', 'Escribe tu contraseña.'); ok = false; }
        if (!ok) { form.querySelector('[aria-invalid="true"]').focus(); return; }
        withLoading(form.querySelector('[type="submit"]'), () => {
          Annie.store.startSession({ email });
          Annie.toast('Sesión de demostración iniciada');
          Annie.router.navigate('/home', { replace: true });
        });
      });
    }
  };

  /* ---- Registro ---- */
  Annie.screens.register = {
    layout: 'auth',
    public: true,
    title: 'Crear cuenta',
    render() {
      return layout(`
        <form class="stack-lg" novalidate>
          ${formHeader('Crea tu cuenta', 'Empieza a construir tu armario digital.')}
          <div class="stack">
            ${ui.field({ name: 'name', label: 'Nombre', autocomplete: 'name', placeholder: 'Cómo quieres que te llamemos', maxlength: 40 })}
            ${ui.field({ name: 'email', label: 'Correo electrónico', type: 'email', autocomplete: 'email', inputmode: 'email', placeholder: 'tu@correo.com' })}
            ${ui.field({ name: 'password', label: 'Contraseña', type: 'password', autocomplete: 'new-password', hint: 'Mínimo 8 caracteres, con al menos un número.' })}
            ${ui.field({ name: 'confirm', label: 'Confirmar contraseña', type: 'password', autocomplete: 'new-password' })}
            <div class="field" data-field="terms">
              <label class="check"><input type="checkbox" name="terms"><span>Acepto los términos y la política de privacidad (texto de demostración).</span></label>
              <p class="field__error">${icon('alert', { size: 'sm' })}<span data-error-text></span></p>
            </div>
          </div>
          <button class="btn btn--filled btn--block" type="submit">Crear cuenta</button>
          <p class="body-sm muted" style="text-align:center">¿Ya tienes cuenta? <a href="#/login">Inicia sesión</a></p>
          ${ui.notice(DEMO_NOTE)}
        </form>`, { compact: true });
    },
    mount(el) {
      const form = el.querySelector('form');
      clearOnInput(form);
      form.addEventListener('change', (e) => { if (e.target.name === 'terms') ui.setFieldError(form, 'terms', ''); });
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        const name = form.elements.namedItem('name').value.trim();
        const email = form.email.value.trim();
        const password = form.password.value;
        let ok = true;
        if (name.length < 2) { ui.setFieldError(form, 'name', 'Escribe al menos 2 caracteres.'); ok = false; }
        if (!validateEmail(form, email)) ok = false;
        if (password.length < 8 || !/\d/.test(password)) { ui.setFieldError(form, 'password', 'Usa 8 caracteres o más e incluye un número.'); ok = false; }
        if (!form.confirm.value || form.confirm.value !== password) { ui.setFieldError(form, 'confirm', 'Las contraseñas no coinciden.'); ok = false; }
        if (!form.terms.checked) { ui.setFieldError(form, 'terms', 'Debes aceptar para continuar.'); ok = false; }
        if (!ok) {
          const first = form.querySelector('.has-error input');
          if (first) first.focus();
          return;
        }
        withLoading(form.querySelector('[type="submit"]'), () => {
          Annie.store.startSession({ name, email });
          Annie.toast(`¡Bienvenida, ${name.split(' ')[0]}! Cuenta de demostración creada`);
          Annie.router.navigate('/home', { replace: true });
        });
      });
    }
  };

  /* ---- Recuperar contraseña ---- */
  Annie.screens.forgot = {
    layout: 'auth',
    public: true,
    title: 'Recuperar contraseña',
    render() {
      return layout(`
        <form class="stack-lg" novalidate data-step="form">
          ${formHeader('Recupera tu acceso', 'Te enviaremos un enlace para crear una nueva contraseña.')}
          ${ui.field({ name: 'email', label: 'Correo electrónico', type: 'email', autocomplete: 'email', inputmode: 'email', placeholder: 'tu@correo.com' })}
          <button class="btn btn--filled btn--block" type="submit">Enviar enlace</button>
          ${ui.notice(DEMO_NOTE)}
        </form>`, { compact: true });
    },
    mount(el) {
      const form = el.querySelector('form');
      clearOnInput(form);
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        const email = form.email.value.trim();
        if (!validateEmail(form, email)) { form.email.focus(); return; }
        withLoading(form.querySelector('[type="submit"]'), () => {
          el.querySelector('.auth__content').innerHTML = `
            <div class="stack-lg auth__done">
              <div class="empty-state__icon">${icon('mail', { size: 'lg' })}</div>
              <div class="stack-sm">
                <h1 class="headline">Revisa tu correo</h1>
                <p class="muted">Si existe una cuenta con <strong>${esc(email)}</strong>, recibirás un enlace para restablecer tu contraseña.</p>
              </div>
              ${ui.notice('En esta demostración no se envía ningún correo.', 'warning')}
              <a class="btn btn--filled btn--block" href="#/login">Volver a iniciar sesión</a>
            </div>`;
        });
      });
    }
  };
})();
