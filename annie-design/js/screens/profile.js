/* ==========================================================================
   ANNIE — Perfil.
   Datos del usuario ficticio, estadísticas, preferencias de estilo,
   colores favoritos (usados por las reglas de demostración), apariencia
   y opciones de la demostración.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.profile = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const icon = (n, o) => Annie.icon(n, o);

  function initials(name) {
    return (name || 'A').split(' ').filter(Boolean).map((p) => p[0]).slice(0, 2).join('').toUpperCase();
  }

  function stylesHtml(p) {
    return `<div class="chip-set">${Annie.catalog.styles.map((s) => ui.chip({ label: s.label, role: 'checkbox', selected: p.styles.includes(s.id), data: { 'data-action': 'style', 'data-value': s.id } })).join('')}</div>`;
  }

  function colorsHtml(p) {
    return `<div class="swatch-set">${Annie.catalog.colors.map((c) => ui.swatch(c, p.favoriteColors.includes(c.id), { 'data-action': 'fav-color', 'data-value': c.id })).join('')}</div>`;
  }

  function themeHtml() {
    const pref = S().getPrefs().theme;
    const opt = (value, label, ic) => `<button type="button" data-action="theme" data-value="${value}" aria-pressed="${pref === value}">${icon(ic, { size: 'sm' })}${label}</button>`;
    return `<div class="segmented segmented--block" role="group" aria-label="Tema">${opt('light', 'Claro', 'sun')}${opt('dark', 'Oscuro', 'moon')}${opt('system', 'Sistema', 'contrast')}</div>`;
  }

  function render() {
    const p = S().getProfile();
    const garments = S().getGarments();
    const outfits = S().getOutfits();
    const rated = outfits.filter((o) => o.rating > 0).length;
    const favs = garments.filter((g) => g.favorite).length + outfits.filter((o) => o.favorite).length;

    return `<div class="screen profile">
      ${ui.pageHeader({ title: 'Perfil' })}
      <div class="profile__layout">
        <div class="stack-lg">
          <section class="card card--pad profile__card">
            <div class="row">
              <span class="initials">${esc(initials(p.name))}</span>
              <div class="grow">
                <h2 class="title-lg">${esc(p.name)}</h2>
                <p class="body-sm muted">${esc(p.email)}</p>
                <p class="body-sm subtle">Miembro desde ${esc(Annie.dom.formatDate(p.memberSince, true))}</p>
              </div>
              <button class="icon-btn" data-action="edit-profile" aria-label="Editar perfil">${icon('edit')}</button>
            </div>
            <div class="profile__stats">
              <div class="stat"><span class="stat__value">${garments.length}</span><span class="stat__label muted">Prendas</span></div>
              <div class="stat"><span class="stat__value">${outfits.length}</span><span class="stat__label muted">Outfits</span></div>
              <div class="stat"><span class="stat__value">${favs}</span><span class="stat__label muted">Favoritos</span></div>
              <div class="stat"><span class="stat__value">${rated}</span><span class="stat__label muted">Calificados</span></div>
            </div>
          </section>

          <section class="card card--pad stack" aria-labelledby="appearance-title">
            <h2 class="title-md" id="appearance-title">Apariencia</h2>
            <div data-theme-control>${themeHtml()}</div>
          </section>
        </div>

        <div class="stack-lg">
          <section class="card card--pad stack" aria-labelledby="style-title">
            <div class="stack-sm">
              <h2 class="title-md" id="style-title">Tu estilo</h2>
              <p class="body-sm muted">Ayuda a orientar las sugerencias.</p>
            </div>
            <div data-styles>${stylesHtml(p)}</div>
          </section>

          <section class="card card--pad stack" aria-labelledby="colors-title">
            <div class="stack-sm">
              <h2 class="title-md" id="colors-title">Colores favoritos</h2>
              <p class="body-sm muted">Las reglas de demostración los tienen en cuenta al explicar un outfit.</p>
            </div>
            <div data-colors>${colorsHtml(p)}</div>
          </section>

          <section class="card profile__menu" aria-label="Opciones">
            <button class="list-item" data-action="about">
              <span class="list-item__icon">${icon('info', { size: 'sm' })}</span>
              <span class="list-item__text"><span class="list-item__title">Acerca del prototipo</span></span>${icon('chevronRight', { size: 'sm' })}
            </button>
            <button class="list-item" data-action="reset">
              <span class="list-item__icon">${icon('refresh', { size: 'sm' })}</span>
              <span class="list-item__text"><span class="list-item__title">Restablecer datos de demostración</span><span class="list-item__subtitle" style="display:block">Vuelve a las 14 prendas y 6 outfits iniciales</span></span>
            </button>
            <button class="list-item" data-action="logout">
              <span class="list-item__icon" style="color:var(--color-danger)">${icon('logout', { size: 'sm' })}</span>
              <span class="list-item__text"><span class="list-item__title">Cerrar sesión</span></span>
            </button>
          </section>
        </div>
      </div>
    </div>`;
  }

  function mount(el, ctx) {
    const toggle = (list, v) => { const i = list.indexOf(v); if (i >= 0) list.splice(i, 1); else list.push(v); return list; };

    el.addEventListener('click', async (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      const p = S().getProfile();
      switch (btn.dataset.action) {
        case 'style':
          S().updateProfile({ styles: toggle(p.styles.slice(), btn.dataset.value) });
          $('[data-styles]', el).innerHTML = stylesHtml(S().getProfile());
          break;
        case 'fav-color':
          S().updateProfile({ favoriteColors: toggle(p.favoriteColors.slice(), btn.dataset.value) });
          $('[data-colors]', el).innerHTML = colorsHtml(S().getProfile());
          break;
        case 'theme':
          Annie.theme.set(btn.dataset.value);
          $('[data-theme-control]', el).innerHTML = themeHtml();
          break;
        case 'edit-profile':
          editProfile(ctx);
          break;
        case 'about':
          Annie.overlay.sheet({
            title: 'Acerca del prototipo',
            body: `<div class="stack body-sm">
              <p>Este es un prototipo visual navegable de ANNIE, hecho con HTML, CSS y JavaScript.</p>
              <p class="muted">No se conecta a ningún servidor: no hay autenticación real, base de datos, almacenamiento en la nube ni inteligencia artificial. Las sugerencias, explicaciones y el análisis de fotos son simulaciones o reglas locales marcadas como demostración.</p>
              <p class="muted">Los cambios se guardan solo en este navegador (localStorage).</p>
            </div>`
          });
          break;
        case 'reset': {
          const ok = await Annie.overlay.confirm({ title: '¿Restablecer la demostración?', message: 'Se borrarán las prendas y outfits que agregaste y se recuperarán los datos iniciales.', confirmLabel: 'Restablecer', danger: true });
          if (!ok) return;
          S().resetData();
          Annie.toast('Datos de demostración restablecidos');
          ctx.refresh();
          break;
        }
        case 'logout': {
          const ok = await Annie.overlay.confirm({ title: '¿Cerrar sesión?', message: 'Tus datos de demostración se conservarán en este navegador.', confirmLabel: 'Cerrar sesión' });
          if (!ok) return;
          S().endSession();
          Annie.router.navigate('/welcome', { replace: true });
          break;
        }
        default: break;
      }
    });
  }

  function editProfile(ctx) {
    const p = S().getProfile();
    Annie.overlay.sheet({
      title: 'Editar perfil',
      body: `<form class="stack" novalidate data-edit>${ui.field({ name: 'name', label: 'Nombre', value: p.name, maxlength: 40, autocomplete: 'name' })}</form>`,
      footer: '<button class="btn btn--outlined" data-sheet-cancel>Cancelar</button><button class="btn btn--filled" data-sheet-save>Guardar</button>',
      onMount(panel, close) {
        const form = $('[data-edit]', panel);
        const input = $('input', form);
        input.focus();
        const save = () => {
          const name = input.value.trim();
          if (name.length < 2) { ui.setFieldError(form, 'name', 'Escribe al menos 2 caracteres.'); input.focus(); return; }
          S().updateProfile({ name });
          close();
          Annie.toast('Perfil actualizado');
          ctx.refresh();
        };
        form.addEventListener('submit', (e) => { e.preventDefault(); save(); });
        input.addEventListener('input', () => ui.setFieldError(form, 'name', ''));
        $('[data-sheet-save]', panel).addEventListener('click', save);
        $('[data-sheet-cancel]', panel).addEventListener('click', close);
      }
    });
  }

  return { layout: 'main', nav: 'profile', title: 'Perfil', render, mount };
})();
