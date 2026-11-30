/* ==========================================================================
   ANNIE — Avatar 2D.
   Muestra un outfit (o una selección de prendas) sobre una figura
   ilustrativa. Permite elegir el outfit y el tono de piel del avatar.
   Rutas: #/avatar · #/avatar?outfit=<id> · #/avatar?garments=<id,id>
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.avatar = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const L = () => Annie.lookup;
  const icon = (n, o) => Annie.icon(n, o);

  const CUSTOM = '__custom';
  let selection = null; // id de outfit o CUSTOM
  let customIds = [];

  function currentGarments() {
    if (selection === CUSTOM) return customIds.map((id) => S().getGarment(id)).filter(Boolean);
    const o = S().getOutfit(selection);
    return o ? S().outfitGarments(o) : [];
  }

  function stage() {
    const garments = currentGarments();
    const skin = L().get('avatarSkinTones', S().getProfile().avatarSkin);
    return `<div class="avatar-stage avatar-stage--hero">${Annie.art.avatar(garments, { skin: skin && skin.hex })}</div>`;
  }

  function garmentList() {
    const garments = currentGarments();
    if (!garments.length) return '<p class="body-sm muted">Este look no tiene prendas.</p>';
    return `<div class="list">${garments.map((g) => `
      <a class="list-item" href="#/garment/${esc(g.id)}">
        <span class="list-item__thumb">${ui.garmentMedia(g, { square: true, decorative: true })}</span>
        <span class="list-item__text"><span class="list-item__title">${esc(g.name)}</span><span class="list-item__subtitle" style="display:block">${esc(L().label('categories', g.category))}</span></span>
        ${icon('chevronRight', { size: 'sm' })}
      </a>`).join('')}</div>`;
  }

  function picker() {
    const outfits = S().getOutfits();
    const custom = customIds.length
      ? `<button type="button" class="look" data-action="select" data-value="${CUSTOM}" aria-pressed="${selection === CUSTOM}">
          ${ui.collage(customIds.map((id) => S().getGarment(id)).filter(Boolean))}<span class="look__name">Selección actual</span></button>`
      : '';
    return `<div class="h-scroll looks">${custom}${outfits.map((o) => `
      <button type="button" class="look" data-action="select" data-value="${esc(o.id)}" aria-pressed="${selection === o.id}">
        ${ui.collage(S().outfitGarments(o))}<span class="look__name">${esc(o.name)}</span>
      </button>`).join('')}</div>`;
  }

  function skinPicker() {
    const current = S().getProfile().avatarSkin;
    return `<div class="swatch-set" role="radiogroup" aria-label="Tono de piel del avatar">${Annie.catalog.avatarSkinTones.map((t) =>
      `<button type="button" class="swatch" role="radio" style="--swatch:${esc(t.hex)}" aria-checked="${t.id === current}" aria-label="${esc(t.label)}" data-action="skin" data-value="${esc(t.id)}">${icon('check')}</button>`).join('')}</div>`;
  }

  function lookActions() {
    if (selection === CUSTOM) return `<a class="btn btn--tonal btn--block" href="#/builder">${icon('sparkles', { size: 'sm' })}Crear un outfit</a>`;
    if (!selection) return '';
    return `<a class="btn btn--tonal btn--block" href="#/outfit/${esc(selection)}">Ver detalle del outfit ${icon('chevronRight', { size: 'sm' })}</a>`;
  }

  function title() {
    if (selection === CUSTOM) return 'Selección actual';
    const o = S().getOutfit(selection);
    return o ? o.name : 'Sin outfit';
  }

  function render(ctx) {
    if (!ctx.isRefresh) {
      const ids = (ctx.query.get('garments') || '').split(',').filter((id) => S().getGarment(id));
      const outfitId = ctx.query.get('outfit');
      customIds = ids;
      if (ids.length) selection = CUSTOM;
      else if (outfitId && S().getOutfit(outfitId)) selection = outfitId;
      else if (!selection || (selection !== CUSTOM && !S().getOutfit(selection))) selection = (S().getOutfits()[0] || {}).id || null;
      if (selection === CUSTOM && !customIds.length) selection = (S().getOutfits()[0] || {}).id || null;
    }

    return `<div class="screen avatar-screen">
      ${ui.appBar({ title: 'Avatar', back: '/home' })}
      <div class="avatar-screen__layout">
        <div class="stack">
          <div data-stage>${stage()}</div>
          ${ui.notice('Representación ilustrativa en 2D: muestra colores y tipos de prenda, no talla, medidas ni ajuste real.')}
        </div>
        <div class="stack-lg">
          <div class="stack-sm">
            <p class="label muted">Look en el avatar</p>
            <h1 class="headline" data-look-title>${esc(title())}</h1>
          </div>
          <section class="stack-sm" aria-labelledby="looks-title">
            <h2 class="title-sm" id="looks-title">Cambiar de look</h2>
            <div data-picker>${picker()}</div>
          </section>
          <section class="stack-sm" aria-labelledby="skin-title">
            <h2 class="title-sm" id="skin-title">Tono de piel</h2>
            <div data-skin>${skinPicker()}</div>
          </section>
          <section class="stack-sm" aria-labelledby="pieces-title">
            <h2 class="title-sm" id="pieces-title">Prendas en el avatar</h2>
            <div data-list>${garmentList()}</div>
          </section>
          <div data-actions>${lookActions()}</div>
        </div>
      </div>
    </div>`;
  }

  function mount(el) {
    const update = () => {
      $('[data-stage]', el).innerHTML = stage();
      $('[data-picker]', el).innerHTML = picker();
      $('[data-list]', el).innerHTML = garmentList();
      $('[data-actions]', el).innerHTML = lookActions();
      $('[data-look-title]', el).textContent = title();
      $('[data-skin]', el).innerHTML = skinPicker();
    };
    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      if (btn.dataset.action === 'select') {
        selection = btn.dataset.value;
        update();
      } else if (btn.dataset.action === 'skin') {
        S().updateProfile({ avatarSkin: btn.dataset.value });
        update();
      }
    });
  }

  return { layout: 'secondary', title: 'Avatar', render, mount };
})();
