/* ==========================================================================
   ANNIE — Inicio.
   Prioridad visual: 1) qué ponerse hoy, 2) acciones rápidas, 3) lo reciente,
   4) resumen del armario, 5) más sugerencias. Las sugerencias son de
   demostración y se ordenan con las reglas locales (js/core/rules.js).
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.home = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const icon = (n, o) => Annie.icon(n, o);

  const longDay = new Intl.DateTimeFormat('es', { weekday: 'long', day: 'numeric', month: 'long' });
  let todayIndex = 0;

  /** Todos los outfits ordenados por reglas + contexto del día + calificación. */
  function recommended() {
    const profile = S().getProfile();
    const day = S().getDayContext();
    return S().getOutfits()
      .map((o) => ({ o, garments: S().outfitGarments(o) }))
      .map((x) => Object.assign(x, { explain: Annie.rules.explain(x.garments, x.o.occasion, profile, day) }))
      .sort((a, b) => (b.explain.score + b.o.rating * 2) - (a.explain.score + a.o.rating * 2));
  }

  /* ---- Contexto del día: clima y ánimo ---- */
  function dayPicker() {
    const day = S().getDayContext();
    const any = day.weather || day.mood;
    const weatherChips = Annie.catalog.weather.map((w) => ui.chip({ label: w.label, icon: w.icon, selected: day.weather === w.id, data: { 'data-action': 'set-weather', 'data-value': w.id } })).join('');
    const moodChips = Annie.catalog.moods.map((m) => ui.chip({ label: m.label, selected: day.mood === m.id, data: { 'data-action': 'set-mood', 'data-value': m.id } })).join('');
    return `<section class="day" aria-labelledby="day-title">
      <div class="row-between">
        <h2 class="title-sm" id="day-title">¿Cómo es tu día?</h2>
        ${any ? '<button class="btn btn--text btn--sm" data-action="clear-day">Borrar</button>' : ''}
      </div>
      <div class="chip-row day__row" role="group" aria-label="Clima">${weatherChips}</div>
      <div class="chip-row day__row" role="group" aria-label="Ánimo">${moodChips}</div>
      <p class="day__hint">Eliges tú el clima: este prototipo no consulta el pronóstico.</p>
    </section>`;
  }

  /* ---- 1. Para hoy ---- */
  function todayCard(recs) {
    if (!recs.length) {
      return `<section class="today today--empty">${ui.emptyState({ icon: 'sparkles', title: 'Aún no hay sugerencias', message: 'Agrega algunas prendas y ANNIE te propondrá qué ponerte.', action: { href: '#/add', label: 'Agregar prenda' } })}</section>`;
    }
    const x = recs[todayIndex % recs.length];
    const skin = Annie.lookup.get('avatarSkinTones', S().getProfile().avatarSkin);
    // Primero las razones del contexto del día (aunque sean avisos), luego las positivas.
    const shown = x.explain.reasons.filter((r) => r.context)
      .concat(x.explain.reasons.filter((r) => !r.context && r.tone === 'good'))
      .slice(0, 2);
    const dayText = Annie.rules.dayLabel(S().getDayContext());
    return `<section class="today" aria-labelledby="today-title">
      <a class="today__stage avatar-stage" href="#/outfit/${esc(x.o.id)}" aria-label="Ver ${esc(x.o.name)}">
        ${Annie.art.avatar(x.garments, { skin: skin && skin.hex, label: `Avatar con ${x.o.name}` })}
      </a>
      <div class="today__body">
        <div class="today__head">
          <p class="today__eyebrow">${icon('sparkles', { size: 'sm' })}Para hoy</p>
          ${ui.favButton({ action: 'toggle-outfit-fav', id: x.o.id, pressed: x.o.favorite })}
        </div>
        <h2 class="today__title" id="today-title">${esc(x.o.name)}</h2>
        <p class="body-sm muted">${esc(Annie.lookup.label('occasions', x.o.occasion))} · ${x.garments.length} prendas · ${x.explain.score}/100</p>
        ${dayText ? `<p class="today__context">Elegido para: <strong>${esc(dayText)}</strong></p>` : ''}
        <div class="today__thumbs" aria-hidden="true">${x.garments.slice(0, 4).map((g) => ui.garmentMedia(g, { square: true, decorative: true })).join('')}</div>
      </div>
      <ul class="today__reasons">${shown.map((r) => `<li class="${r.tone === 'warn' ? 'is-warn' : ''}">${icon(r.context ? r.icon : (r.tone === 'warn' ? 'alert' : 'check'), { size: 'sm' })}${esc(r.title)}</li>`).join('')}</ul>
      <div class="today__actions">
        <a class="btn btn--filled" href="#/outfit/${esc(x.o.id)}">Ver outfit</a>
        <button class="btn btn--tonal" data-action="next-idea" ${recs.length < 2 ? 'disabled' : ''}>${icon('refresh', { size: 'sm' })}Otra idea</button>
      </div>
      <p class="today__demo">${ui.demoBadge('Sugerencia de demostración')}</p>
    </section>`;
  }

  /* ---- 2. Acciones rápidas (sin repetir la navegación principal) ---- */
  function quickActions() {
    const items = [
      { href: '#/add', icon: 'camera', label: 'Agregar prenda' },
      { href: '#/builder', icon: 'sparkles', label: 'Crear outfit' },
      { href: '#/avatar', icon: 'person', label: 'Mi avatar' },
      { href: '#/wardrobe?fav=1', icon: 'heart', label: 'Favoritos' }
    ];
    return `<nav class="actions" aria-label="Acciones rápidas">${items.map((i) => `
      <a class="actions__item" href="${i.href}"><span class="actions__icon">${icon(i.icon)}</span><span>${esc(i.label)}</span></a>`).join('')}</nav>`;
  }

  /* ---- 4. Resumen ---- */
  function summaryCard(garments, outfits) {
    const favorites = garments.filter((g) => g.favorite).length + outfits.filter((o) => o.favorite).length;
    const per = Annie.catalog.categories.map((c) => ({ c, n: garments.filter((g) => g.category === c.id).length })).filter((x) => x.n);
    return `<section class="summary" aria-labelledby="summary-title">
      <div class="row-between">
        <h2 class="title-md" id="summary-title">Tu armario</h2>
        <a class="summary__link" href="#/wardrobe">Ver todo ${icon('chevronRight', { size: 'sm' })}</a>
      </div>
      <div class="summary__stats">
        <div class="stat"><span class="stat__value">${garments.length}</span><span class="stat__label">prendas</span></div>
        <div class="stat"><span class="stat__value">${outfits.length}</span><span class="stat__label">outfits</span></div>
        <div class="stat"><span class="stat__value">${favorites}</span><span class="stat__label">favoritos</span></div>
      </div>
      ${per.length ? `
        <div class="summary__bar" role="img" aria-label="Prendas por categoría">${per.map((x) => `<span class="summary__seg" style="flex:${x.n};background:var(--cat-${x.c.id})"></span>`).join('')}</div>
        <ul class="summary__legend">${per.map((x) => `<li><a href="#/wardrobe?cat=${x.c.id}"><span class="summary__dot" style="background:var(--cat-${x.c.id})"></span>${esc(x.c.short)} <strong>${x.n}</strong></a></li>`).join('')}</ul>` : ''}
    </section>`;
  }

  function render() {
    const profile = S().getProfile();
    const garments = S().getGarments();
    const outfits = S().getOutfits();
    const firstName = (profile.name || '').split(' ')[0] || '';
    const recs = recommended();
    const current = recs.length ? recs[todayIndex % recs.length].o.id : null;
    const more = recs.filter((x) => x.o.id !== current).slice(0, 6);
    const initials = (profile.name || 'A').split(' ').map((p) => p[0]).slice(0, 2).join('').toUpperCase();

    return `<div class="screen home">
      ${ui.pageHeader({
        eyebrow: longDay.format(new Date()),
        title: `${Annie.dom.greeting()}${firstName ? `, ${firstName}` : ''}`,
        actions: `<a class="initials initials--sm" href="#/profile" aria-label="Ir a tu perfil">${esc(initials)}</a>`
      })}

      <div class="home__top">
        <div class="stack">
          ${dayPicker()}
          <div data-today>${todayCard(recs)}</div>
        </div>
        <div class="stack">
          ${quickActions()}
          ${summaryCard(garments, outfits)}
        </div>
      </div>

      <section class="section" aria-label="Agregadas recientemente">
        ${ui.sectionHeader('Agregadas recientemente', { href: '#/wardrobe', label: 'Ver armario' })}
        ${garments.length
          ? `<div class="h-scroll">${garments.slice(0, 8).map(ui.garmentCard).join('')}</div>`
          : ui.emptyState({ icon: 'hanger', title: 'Aún no hay prendas', message: 'Agrega tu primera prenda con una foto.', action: { href: '#/add', label: 'Agregar prenda' } })}
      </section>

      ${more.length ? `<section class="section" aria-label="Más sugerencias">
        ${ui.sectionHeader('Más ideas para ti', { href: '#/outfits?tab=all', label: 'Ver todas' })}
        <div class="h-scroll h-scroll--outfits">${more.map((x) => ui.outfitCard(x.o, x.garments)).join('')}</div>
      </section>` : ''}

      <section class="section">
        <div class="tip">
          <span class="tip__icon">${icon('bulb')}</span>
          <div>
            <h2 class="title-sm">Consejo para tus fotos</h2>
            <p class="body-sm muted">Usa luz natural y un fondo liso, y extiende la prenda completa. Así se reconocen mejor colores y forma.</p>
          </div>
        </div>
      </section>
    </div>`;
  }

  function mount(el, ctx) {
    // La opción elegida siempre queda visible en su fila deslizable.
    el.querySelectorAll('.day__row [aria-pressed="true"]').forEach((chip) => {
      const row = chip.parentElement;
      const left = chip.offsetLeft - row.offsetLeft;
      if (left + chip.offsetWidth > row.scrollLeft + row.clientWidth || left < row.scrollLeft) {
        row.scrollLeft = left - 16;
      }
    });

    // Re-renderiza (tarjeta + "más ideas") y devuelve el foco al control pulsado.
    const refreshKeepingFocus = (selector) => {
      ctx.refresh();
      const again = $(selector);
      if (again) again.focus({ preventScroll: true });
    };

    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      const day = S().getDayContext();
      const v = btn.dataset.value;
      switch (btn.dataset.action) {
        case 'next-idea':
          todayIndex += 1;
          refreshKeepingFocus('[data-action="next-idea"]');
          break;
        case 'set-weather':
          S().setDayContext({ weather: day.weather === v ? null : v });
          todayIndex = 0;
          refreshKeepingFocus(`[data-action="set-weather"][data-value="${v}"]`);
          break;
        case 'set-mood':
          S().setDayContext({ mood: day.mood === v ? null : v });
          todayIndex = 0;
          refreshKeepingFocus(`[data-action="set-mood"][data-value="${v}"]`);
          break;
        case 'clear-day':
          S().setDayContext({ weather: null, mood: null });
          todayIndex = 0;
          refreshKeepingFocus('#day-title');
          break;
        default:
          break;
      }
    });
  }

  return { layout: 'main', nav: 'home', title: 'Inicio', render, mount };
})();
