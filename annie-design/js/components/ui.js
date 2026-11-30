/* ==========================================================================
   ANNIE — Componentes de presentación reutilizables.
   Funciones puras: reciben datos y devuelven HTML. No leen ni modifican el
   store. Las interacciones se declaran con data-action y las resuelve cada
   pantalla. Equivalencias Flutter en DESIGN_SYSTEM.md.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.ui = (function () {
  const { esc, attrs, cx } = Annie.dom;
  const icon = (n, o) => Annie.icon(n, o);
  const L = () => Annie.lookup;

  /** Barra superior de pantallas secundarias. */
  function appBar(o) {
    const back = o.back
      ? `<button class="icon-btn" data-nav="back" data-fallback="${esc(o.back)}" aria-label="Volver">${icon('back')}</button>`
      : '';
    // Sin título visible, el h1 de la pantalla está en su contenido (evita un h1 vacío).
    const title = o.title ? `<h1 class="app-bar__title">${esc(o.title)}</h1>` : '<span class="app-bar__title" aria-hidden="true"></span>';
    return `<header class="app-bar">${back}${title}<div class="app-bar__actions">${o.actions || ''}</div></header>`;
  }

  /** Encabezado grande de pantallas principales. */
  function pageHeader(o) {
    return `<header class="page-header row-between">
      <div class="grow">
        ${o.eyebrow ? `<p class="page-header__eyebrow">${esc(o.eyebrow)}</p>` : ''}
        <h1 class="display">${esc(o.title)}</h1>
      </div>
      ${o.actions || ''}
    </header>`;
  }

  function sectionHeader(title, link) {
    const more = link ? `<a class="btn btn--text btn--sm" href="${esc(link.href)}">${esc(link.label)}</a>` : '';
    return `<div class="section-header"><h2>${esc(title)}</h2>${more}</div>`;
  }

  /** Foto de la prenda o, si no tiene, su ilustración. */
  function garmentMedia(g, o) {
    const opts = o || {};
    const hex = L().primaryHex(g);
    const content = g.photo
      ? `<img src="${esc(g.photo)}" alt="${opts.decorative ? '' : esc(g.name)}" loading="lazy" decoding="async">`
      : Annie.art.garment(g.art, hex, opts.decorative ? null : g.name);
    return `<div class="${cx('garment-media', opts.square && 'garment-media--square')}" style="--g-color:${esc(hex)}">${content}</div>`;
  }

  function favButton(o) {
    const label = o.pressed ? 'Quitar de favoritos' : 'Agregar a favoritos';
    return `<button class="${cx('icon-btn is-fav', o.surface !== false && 'icon-btn--surface', o.className)}" ${attrs({ 'data-action': o.action, 'data-id': o.id, 'aria-pressed': String(!!o.pressed), 'aria-label': label })}>
      ${icon('heart', { fill: !!o.pressed, size: 'sm' })}
    </button>`;
  }

  function categoryTag(categoryId) {
    return `<span class="tag tag--${esc(categoryId)}">${esc(L().label('categories', categoryId))}</span>`;
  }

  function garmentCard(g) {
    return `<article class="garment-card">
      <a class="garment-card__open" href="#/garment/${esc(g.id)}">
        ${garmentMedia(g, { decorative: true })}
        <span>
          <span class="garment-card__name" style="display:block">${esc(g.name)}</span>
          <span class="garment-card__meta">${esc((L().get('categories', g.category) || {}).short || '')} · ${esc(L().label('colors', g.colors[0]))}</span>
        </span>
      </a>
      ${favButton({ action: 'toggle-garment-fav', id: g.id, pressed: g.favorite, className: 'garment-card__fav' })}
    </article>`;
  }

  /** Composición tipo flat lay con hasta 4 prendas. */
  function collage(garments) {
    const shown = garments.slice(0, 4);
    const extra = garments.length - 4;
    const cells = shown.map((g, i) =>
      i === 3 && extra > 0
        ? `<div class="collage__more">+${extra + 1}</div>`
        : garmentMedia(g, { decorative: true })
    ).join('');
    return `<div class="collage collage--${Math.max(1, shown.length)}" aria-hidden="true">${cells}</div>`;
  }

  function ratingStatic(value) {
    if (!value) return '<span class="subtle">Sin calificar</span>';
    let stars = '';
    for (let i = 1; i <= 5; i += 1) stars += Annie.icon('star', { fill: true, size: 'sm' }).replace('class="icon', `class="${i <= value ? '' : 'is-off '}icon`);
    return `<span class="rating rating--static" role="img" aria-label="${value} de 5 estrellas">${stars}</span>`;
  }

  function ratingInput(value, id) {
    let stars = '';
    for (let i = 1; i <= 5; i += 1) {
      stars += `<button class="${cx('rating__star', i <= value && 'is-on')}" ${attrs({ 'data-action': 'rate', 'data-id': id, 'data-value': i, 'aria-label': `${i} de 5 estrellas`, 'aria-pressed': String(i === value) })}>${icon('star', { fill: i <= value })}</button>`;
    }
    return `<div class="rating" role="group" aria-label="Calificación">${stars}</div>`;
  }

  function outfitCard(o, garments) {
    return `<article class="outfit-card">
      <a class="outfit-card__open" href="#/outfit/${esc(o.id)}">
        ${collage(garments)}
        <span class="stack-sm" style="gap:4px">
          <span class="outfit-card__name">${esc(o.name)}</span>
          <span class="outfit-card__meta">
            <span>${esc(L().label('occasions', o.occasion))} · ${garments.length} prendas</span>
            ${o.rating ? `<span class="row" style="gap:2px;color:var(--color-rating)">${icon('star', { fill: true, size: 'sm' })}<span style="color:var(--color-text-muted)">${o.rating}</span></span>` : ''}
          </span>
        </span>
      </a>
      ${favButton({ action: 'toggle-outfit-fav', id: o.id, pressed: o.favorite, className: 'outfit-card__fav' })}
    </article>`;
  }

  /** Chip de filtro o selección. */
  function chip(o) {
    const role = o.role === 'checkbox' ? { role: 'checkbox', 'aria-checked': String(!!o.selected) } : { 'aria-pressed': String(!!o.selected) };
    const dot = o.dot ? `<span class="chip__dot" style="--swatch:${esc(o.dot)}"></span>` : '';
    const count = o.count ? `<span class="chip__count">${esc(o.count)}</span>` : '';
    return `<button type="button" class="chip" ${attrs(Object.assign({}, o.data, role))}>${o.icon ? icon(o.icon, { size: 'sm' }) : ''}${dot}${esc(o.label)}${count}</button>`;
  }

  function swatch(color, selected, data) {
    return `<button type="button" class="${cx('swatch', color.light && 'swatch--light')}" style="--swatch:${esc(color.hex)}" ${attrs(Object.assign({ role: 'checkbox', 'aria-checked': String(!!selected), 'aria-label': color.label, title: color.label }, data))}>${icon('check')}</button>`;
  }

  function swatchStack(colorIds) {
    return `<span class="swatch-stack">${colorIds.map((id) => `<span class="swatch swatch--sm" style="--swatch:${esc(L().color(id).hex)}" title="${esc(L().label('colors', id))}"></span>`).join('')}</span>`;
  }

  function emptyState(o) {
    let action = '';
    if (o.action) {
      action = o.action.href
        ? `<a class="btn btn--tonal" href="${esc(o.action.href)}">${esc(o.action.label)}</a>`
        : `<button class="btn btn--tonal" data-action="${esc(o.action.action)}">${esc(o.action.label)}</button>`;
    }
    return `<div class="empty-state">
      <div class="empty-state__icon">${icon(o.icon || 'hanger', { size: 'lg' })}</div>
      <h2 class="title-md">${esc(o.title)}</h2>
      <p class="empty-state__message">${esc(o.message)}</p>
      ${action}
    </div>`;
  }

  function demoBadge(text) {
    return `<span class="badge-demo">${icon('info', { size: 'sm' })}${esc(text || 'Demostración')}</span>`;
  }

  function notice(text, tone, iconName) {
    return `<div class="notice ${tone ? `notice--${tone}` : ''}">${icon(iconName || 'info', { size: 'sm' })}<span>${text}</span></div>`;
  }

  /** Campo de formulario con etiqueta, ayuda y error. */
  function field(o) {
    const id = `f-${o.name}`;
    const control = o.type === 'textarea'
      ? `<textarea class="field__control" id="${id}" ${attrs({ name: o.name, placeholder: o.placeholder, maxlength: o.maxlength })}>${esc(o.value || '')}</textarea>`
      : `<input class="field__control" id="${id}" ${attrs({ name: o.name, type: o.type || 'text', value: o.value, placeholder: o.placeholder, autocomplete: o.autocomplete, inputmode: o.inputmode, maxlength: o.maxlength, 'aria-describedby': `${id}-error` })}>`;
    const wrapped = o.type === 'password'
      ? `<div class="field__password">${control}<button type="button" class="icon-btn" data-action="toggle-password" aria-label="Mostrar contraseña" aria-pressed="false">${icon('eye', { size: 'sm' })}</button></div>`
      : control;
    return `<div class="field" data-field="${esc(o.name)}">
      <label class="field__label" for="${id}">${esc(o.label)}</label>
      ${wrapped}
      ${o.hint ? `<p class="field__hint">${esc(o.hint)}</p>` : ''}
      <p class="field__error" id="${id}-error">${icon('alert', { size: 'sm' })}<span data-error-text></span></p>
    </div>`;
  }

  /** Marca o limpia el error de un campo dentro de un formulario. */
  function setFieldError(root, name, message) {
    const f = root.querySelector(`[data-field="${name}"]`);
    if (!f) return;
    f.classList.toggle('has-error', !!message);
    const text = f.querySelector('[data-error-text]');
    if (text) text.textContent = message || '';
    const control = f.querySelector('.field__control');
    if (control) control.setAttribute('aria-invalid', message ? 'true' : 'false');
  }

  return {
    appBar, pageHeader, sectionHeader, garmentMedia, favButton, categoryTag, garmentCard, collage,
    ratingStatic, ratingInput, outfitCard, chip, swatch, swatchStack, emptyState, demoBadge, notice,
    field, setFieldError
  };
})();
