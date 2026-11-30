/* ==========================================================================
   ANNIE — Outfits (galería).
   Pestañas: todos, sugeridos (demo), creados por la persona y favoritos.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.outfits = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const icon = (n, o) => Annie.icon(n, o);

  const TABS = [
    { id: 'all', label: 'Todos', filter: () => true },
    { id: 'recommended', label: 'Sugeridos', filter: (o) => o.origin === 'recommended' },
    { id: 'mine', label: 'Míos', filter: (o) => o.origin === 'user' },
    { id: 'favorites', label: 'Favoritos', filter: (o) => o.favorite }
  ];

  const EMPTY = {
    all: { icon: 'sparkles', title: 'Aún no hay outfits', message: 'Combina prendas de tu armario para crear el primero.' },
    recommended: { icon: 'sparkles', title: 'Sin sugerencias', message: 'Cuando tengas más prendas, ANNIE te propondrá combinaciones.' },
    mine: { icon: 'edit', title: 'No has creado outfits', message: 'Elige prendas de tu armario y guarda tu propia combinación.' },
    favorites: { icon: 'heart', title: 'Sin favoritos', message: 'Toca el corazón de un outfit para guardarlo aquí.' }
  };

  let tab = 'all';

  function grid() {
    const t = TABS.find((x) => x.id === tab);
    const list = S().getOutfits().filter(t.filter);
    if (!list.length) {
      return ui.emptyState(Object.assign({ action: { href: '#/builder', label: 'Crear outfit' } }, EMPTY[tab]));
    }
    const note = tab === 'recommended'
      ? `<p class="outfits__note">${ui.demoBadge('Sugerencias ficticias de demostración')}</p>`
      : '';
    return `${note}<div class="grid-outfits">${list.map((o) => ui.outfitCard(o, S().outfitGarments(o))).join('')}</div>`;
  }

  function tabsHtml() {
    return `<div class="segmented outfits__tabs" role="tablist" aria-label="Filtrar outfits">${TABS.map((t) =>
      `<button type="button" role="tab" aria-selected="${t.id === tab}" aria-pressed="${t.id === tab}" data-action="tab" data-value="${t.id}">${esc(t.label)}</button>`).join('')}</div>`;
  }

  function render(ctx) {
    const requested = ctx.query.get('tab');
    if (!ctx.isRefresh && requested && TABS.some((t) => t.id === requested)) tab = requested;
    const total = S().getOutfits().length;
    return `<div class="screen outfits">
      ${ui.pageHeader({ eyebrow: Annie.dom.plural(total, 'combinación', 'combinaciones'), title: 'Outfits' })}
      <div data-tabs>${tabsHtml()}</div>
      <div data-grid class="outfits__grid" role="tabpanel">${grid()}</div>
      <a class="fab" href="#/builder">${icon('plus')}<span>Crear outfit</span></a>
    </div>`;
  }

  function mount(el, ctx) {
    const update = () => {
      $('[data-grid]', el).innerHTML = grid();
      $('[data-tabs]', el).innerHTML = tabsHtml();
    };
    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action="tab"]');
      if (!btn) return;
      tab = btn.dataset.value;
      update();
      const active = $(`[data-value="${tab}"]`, el);
      if (active) active.focus();
    });
    const onData = (e) => { if (e.detail.type === 'outfit' && tab === 'favorites') update(); };
    document.addEventListener('annie:data', onData);
    ctx.onCleanup(() => document.removeEventListener('annie:data', onData));
  }

  return { layout: 'main', nav: 'outfits', title: 'Outfits', render, mount };
})();
