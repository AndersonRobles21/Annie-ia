/* ==========================================================================
   ANNIE — Armario.
   Cuadrícula de prendas con búsqueda, categoría, favoritos y una hoja de
   filtros (color, temporada, orden). Estado local de la pantalla; los
   resultados se recalculan sin recargar la pantalla para no perder el foco.
   En la app real el listado será paginado por cursor (docs/DATABASE.md).
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.wardrobe = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const icon = (n, o) => Annie.icon(n, o);

  // Estado de filtros: persiste mientras la pestaña esté abierta.
  const state = { q: '', category: 'all', favOnly: false, colors: [], seasons: [], sort: 'recent' };

  const normalize = (s) => String(s || '').normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();

  function matches(g, f) {
    if (f.category !== 'all' && g.category !== f.category) return false;
    if (f.favOnly && !g.favorite) return false;
    if (f.colors.length && !g.colors.some((c) => f.colors.includes(c))) return false;
    if (f.seasons.length && !g.seasons.some((s) => f.seasons.includes(s))) return false;
    if (f.q) {
      const L = Annie.lookup;
      const haystack = normalize([g.name, g.notes, L.label('categories', g.category), Annie.catalog.artLabels[g.art],
        ...g.colors.map((c) => L.label('colors', c)), ...g.seasons.map((s) => L.label('seasons', s))].join(' '));
      if (!normalize(f.q).split(/\s+/).every((term) => haystack.includes(term))) return false;
    }
    return true;
  }

  function filtered(f) {
    const list = S().getGarments().filter((g) => matches(g, f));
    if (f.sort === 'name') list.sort((a, b) => a.name.localeCompare(b.name, 'es'));
    return list;
  }

  const sheetFilterCount = (f) => f.colors.length + f.seasons.length + (f.sort !== 'recent' ? 1 : 0);
  const anyFilter = () => state.q || state.category !== 'all' || state.favOnly || sheetFilterCount(state) > 0;

  function categoryChips(all) {
    const count = (id) => all.filter((g) => g.category === id).length;
    return `<div class="chip-row" role="toolbar" aria-label="Filtrar por categoría">
      ${ui.chip({ label: 'Todas', selected: state.category === 'all' && !state.favOnly, data: { 'data-action': 'category', 'data-value': 'all' } })}
      ${ui.chip({ label: 'Favoritas', icon: 'heart', selected: state.favOnly, data: { 'data-action': 'fav-only' } })}
      ${Annie.catalog.categories.map((c) => ui.chip({ label: `${c.short} · ${count(c.id)}`, selected: state.category === c.id, data: { 'data-action': 'category', 'data-value': c.id } })).join('')}
    </div>`;
  }

  /** Filtros de la hoja que están activos, cada uno quitable con un toque. */
  function activeFilters() {
    const L = Annie.lookup;
    const chips = [
      ...state.colors.map((id) => ({ kind: 'color', id, label: L.label('colors', id), dot: L.color(id).hex })),
      ...state.seasons.map((id) => ({ kind: 'season', id, label: L.label('seasons', id) })),
      ...(state.sort === 'name' ? [{ kind: 'sort', id: 'name', label: 'Nombre A–Z' }] : [])
    ];
    if (!chips.length) return '';
    return `<div class="active-filters" aria-label="Filtros activos">${chips.map((c) => `
      <button type="button" class="active-filter" data-action="remove-filter" data-kind="${c.kind}" data-value="${esc(c.id)}" aria-label="Quitar filtro ${esc(c.label)}">
        ${c.dot ? `<span class="chip__dot" style="--swatch:${esc(c.dot)}"></span>` : ''}${esc(c.label)}${icon('close', { size: 'sm' })}
      </button>`).join('')}</div>`;
  }

  function results() {
    const all = S().getGarments();
    if (!all.length) {
      return ui.emptyState({ icon: 'hanger', title: 'Tu armario está vacío', message: 'Fotografía tu primera prenda y ANNIE te ayudará a organizarla.', action: { href: '#/add', label: 'Agregar prenda' } });
    }
    const list = filtered(state);
    if (!list.length) {
      return ui.emptyState({ icon: 'search', title: 'Sin resultados', message: 'Ninguna prenda coincide con la búsqueda o los filtros seleccionados.', action: { action: 'clear-all', label: 'Limpiar filtros' } });
    }
    return `<p class="wardrobe__count" aria-live="polite">${Annie.dom.plural(list.length, 'prenda', 'prendas')}${anyFilter() ? ` <button class="btn btn--text btn--sm" data-action="clear-all">Limpiar filtros</button>` : ''}</p>
      <div class="grid-garments">${list.map(ui.garmentCard).join('')}</div>`;
  }

  function render(ctx) {
    // Los parámetros de la URL solo se aplican al llegar, no en cada refresco.
    if (!ctx.isRefresh) {
      if (ctx.query.get('fav') === '1') { state.favOnly = true; state.category = 'all'; }
      const cat = ctx.query.get('cat');
      if (cat && Annie.lookup.get('categories', cat)) state.category = cat;
    }
    const all = S().getGarments();
    const n = sheetFilterCount(state);

    return `<div class="screen wardrobe">
      ${ui.pageHeader({ eyebrow: Annie.dom.plural(all.length, 'prenda guardada', 'prendas guardadas'), title: 'Armario' })}
      <div class="wardrobe__toolbar">
        <label class="search-field grow">
          ${icon('search', { size: 'sm' })}
          <span class="visually-hidden">Buscar prendas</span>
          <input type="search" data-search value="${esc(state.q)}" placeholder="Buscar prenda o color" autocomplete="off" enterkeyhint="search">
          <button type="button" class="icon-btn" data-action="clear-search" aria-label="Borrar búsqueda" ${state.q ? '' : 'hidden'}>${icon('close', { size: 'sm' })}</button>
        </label>
        <button class="btn btn--outlined wardrobe__filter" data-action="open-filters" aria-haspopup="dialog">
          ${icon('sliders', { size: 'sm' })}<span class="wardrobe__filter-label">Filtros</span>${n ? `<span class="chip__count">${n}</span>` : ''}
        </button>
      </div>
      <div data-chips>${categoryChips(all)}</div>
      <div data-active>${activeFilters()}</div>
      <div data-results class="wardrobe__results">${results()}</div>
    </div>`;
  }

  function filterSheetBody(draft) {
    return `<div class="stack-lg">
      <section class="stack-sm" aria-labelledby="fs-colors">
        <h3 class="title-sm" id="fs-colors">Color</h3>
        <div class="swatch-set">${Annie.catalog.colors.map((c) => ui.swatch(c, draft.colors.includes(c.id), { 'data-action': 'draft-color', 'data-value': c.id })).join('')}</div>
      </section>
      <section class="stack-sm" aria-labelledby="fs-seasons">
        <h3 class="title-sm" id="fs-seasons">Temporada</h3>
        <div class="chip-set">${Annie.catalog.seasons.map((s) => ui.chip({ label: s.label, role: 'checkbox', selected: draft.seasons.includes(s.id), data: { 'data-action': 'draft-season', 'data-value': s.id } })).join('')}</div>
      </section>
      <section class="stack-sm" aria-labelledby="fs-sort">
        <h3 class="title-sm" id="fs-sort">Ordenar</h3>
        <div class="segmented segmented--block" role="group" aria-labelledby="fs-sort">
          <button type="button" data-action="draft-sort" data-value="recent" aria-pressed="${draft.sort === 'recent'}">Más recientes</button>
          <button type="button" data-action="draft-sort" data-value="name" aria-pressed="${draft.sort === 'name'}">Nombre A–Z</button>
        </div>
      </section>
    </div>`;
  }

  function mount(el, ctx) {
    const resultsEl = $('[data-results]', el);
    const chipsEl = $('[data-chips]', el);
    const input = $('[data-search]', el);
    const clearBtn = $('[data-action="clear-search"]', el);

    function update() {
      resultsEl.innerHTML = results();
      chipsEl.innerHTML = categoryChips(S().getGarments());
      clearBtn.hidden = !state.q;
    }

    input.addEventListener('input', () => { state.q = input.value.trim(); update(); });

    const onData = (e) => { if (e.detail.type === 'garment' && state.favOnly) update(); };
    document.addEventListener('annie:data', onData);
    ctx.onCleanup(() => document.removeEventListener('annie:data', onData));

    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      switch (btn.dataset.action) {
        case 'category':
          state.category = btn.dataset.value;
          if (btn.dataset.value === 'all') state.favOnly = false;
          update();
          break;
        case 'fav-only':
          state.favOnly = !state.favOnly;
          update();
          break;
        case 'clear-search':
          state.q = '';
          input.value = '';
          input.focus();
          update();
          break;
        case 'clear-all':
          Object.assign(state, { q: '', category: 'all', favOnly: false, colors: [], seasons: [], sort: 'recent' });
          if (ctx.query.toString()) { Annie.router.navigate('/wardrobe', { replace: true }); return; }
          ctx.refresh();
          break;
        case 'open-filters':
          openFilters(ctx);
          break;
        case 'remove-filter': {
          const v = btn.dataset.value;
          if (btn.dataset.kind === 'color') state.colors = state.colors.filter((c) => c !== v);
          if (btn.dataset.kind === 'season') state.seasons = state.seasons.filter((s) => s !== v);
          if (btn.dataset.kind === 'sort') state.sort = 'recent';
          ctx.refresh();
          break;
        }
        default:
          break;
      }
    });
  }

  function openFilters(ctx) {
    const draft = { colors: state.colors.slice(), seasons: state.seasons.slice(), sort: state.sort };
    const countLabel = () => {
      const n = filtered(Object.assign({}, state, draft)).length;
      return n ? `Ver ${Annie.dom.plural(n, 'prenda', 'prendas')}` : 'Sin resultados';
    };

    Annie.overlay.sheet({
      title: 'Filtros',
      body: `<div data-sheet-body>${filterSheetBody(draft)}</div>`,
      footer: `<button class="btn btn--outlined" data-action="draft-clear">Limpiar</button><button class="btn btn--filled" data-action="draft-apply">${esc(countLabel())}</button>`,
      onMount(panel, close) {
        const refreshSheet = () => {
          $('[data-sheet-body]', panel).innerHTML = filterSheetBody(draft);
          $('[data-action="draft-apply"]', panel).textContent = countLabel();
        };
        const toggle = (list, v) => { const i = list.indexOf(v); if (i >= 0) list.splice(i, 1); else list.push(v); };
        panel.addEventListener('click', (e) => {
          const btn = e.target.closest('[data-action]');
          if (!btn) return;
          const v = btn.dataset.value;
          switch (btn.dataset.action) {
            case 'draft-color': toggle(draft.colors, v); refreshSheet(); break;
            case 'draft-season': toggle(draft.seasons, v); refreshSheet(); break;
            case 'draft-sort': draft.sort = v; refreshSheet(); break;
            case 'draft-clear': Object.assign(draft, { colors: [], seasons: [], sort: 'recent' }); refreshSheet(); break;
            case 'draft-apply':
              Object.assign(state, draft);
              close();
              ctx.refresh();
              break;
            default: break;
          }
        });
      }
    });
  }

  return { layout: 'main', nav: 'wardrobe', title: 'Armario', render, mount };
})();
