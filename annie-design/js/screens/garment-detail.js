/* ==========================================================================
   ANNIE — Detalle de prenda.
   Imagen grande (variante `display` en la app real), atributos, outfits que
   la usan y acciones: favorito, crear outfit, ver en avatar, eliminar.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.garmentDetail = (function () {
  const { esc } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const L = () => Annie.lookup;
  const icon = (n, o) => Annie.icon(n, o);

  function attributeRow(title, content) {
    return `<div class="attr"><dt class="attr__title">${esc(title)}</dt><dd class="attr__value">${content}</dd></div>`;
  }

  function analysisCard(g) {
    if (!g.analysis) {
      return ui.notice('Prenda de los datos de demostración: sus atributos se cargaron manualmente.');
    }
    const q = g.analysis.quality || [];
    const rows = q.map((item) => `<li class="row">${icon(item.ok ? 'check' : 'alert', { size: 'sm' })}<span>${esc(item.label)}</span></li>`).join('');
    return `<div class="card card--pad stack-sm">
      <div class="row-between"><h3 class="title-sm">Registro de la foto</h3>${ui.demoBadge('Simulado')}</div>
      ${rows ? `<ul class="quality-list">${rows}</ul>` : ''}
      <p class="body-sm muted">El análisis automático fue una simulación visual. Los atributos los confirmaste tú al guardar.</p>
    </div>`;
  }

  function render(ctx) {
    const g = S().getGarment(ctx.params.id);
    if (!g) {
      return `<div class="screen">${ui.appBar({ title: 'Prenda', back: '/wardrobe' })}
        ${ui.emptyState({ icon: 'hanger', title: 'Prenda no encontrada', message: 'Puede que se haya eliminado.', action: { href: '#/wardrobe', label: 'Ir al armario' } })}</div>`;
    }

    const outfits = S().outfitsUsingGarment(g.id);
    const colors = g.colors.map((id) => `<span class="color-pill"><span class="swatch swatch--sm" style="--swatch:${esc(L().color(id).hex)}"></span>${esc(L().label('colors', id))}</span>`).join('');
    const tags = (type, ids) => ids.map((id) => `<span class="tag tag--neutral">${esc(L().label(type, id))}</span>`).join(' ');

    const actions = ui.favButton({ action: 'toggle-garment-fav', id: g.id, pressed: g.favorite, surface: false }) +
      `<button class="icon-btn" data-action="delete" aria-label="Eliminar prenda">${icon('trash')}</button>`;

    return `<div class="screen detail">
      ${ui.appBar({ title: '', back: '/wardrobe', actions })}
      <div class="detail__layout">
        <div class="detail__media">${ui.garmentMedia(g)}</div>
        <div class="detail__info stack-lg">
          <div class="stack-sm">
            <div class="row wrap">${ui.categoryTag(g.category)}<span class="tag tag--neutral">${esc(Annie.catalog.artLabels[g.art] || '')}</span></div>
            <h1 class="headline">${esc(g.name)}</h1>
            <p class="body-sm muted">Agregada el ${esc(Annie.dom.formatDate(g.createdAt, true))}</p>
          </div>

          <dl class="attrs card card--pad">
            ${attributeRow('Colores', `<span class="row wrap">${colors}</span>`)}
            ${attributeRow('Temporadas', `<span class="row wrap">${tags('seasons', g.seasons)}</span>`)}
            ${attributeRow('Ocasiones', `<span class="row wrap">${tags('occasions', g.occasions)}</span>`)}
            ${g.notes ? attributeRow('Notas', `<span>${esc(g.notes)}</span>`) : ''}
          </dl>

          <div class="detail__actions">
            <a class="btn btn--filled" href="#/builder?with=${esc(g.id)}">${icon('sparkles', { size: 'sm' })}Crear outfit con esta prenda</a>
            <a class="btn btn--tonal" href="#/avatar?garments=${esc(g.id)}">${icon('person', { size: 'sm' })}Ver en el avatar</a>
          </div>

          ${analysisCard(g)}

          <section class="stack-sm" aria-labelledby="in-outfits">
            <h2 class="title-md" id="in-outfits">En tus outfits</h2>
            ${outfits.length
              ? `<div class="list">${outfits.map((o) => `
                  <a class="list-item" href="#/outfit/${esc(o.id)}">
                    <span class="list-item__thumb">${ui.collage(S().outfitGarments(o))}</span>
                    <span class="list-item__text"><span class="list-item__title">${esc(o.name)}</span><span class="list-item__subtitle" style="display:block">${esc(L().label('occasions', o.occasion))} · ${o.garmentIds.length} prendas</span></span>
                    ${icon('chevronRight', { size: 'sm' })}
                  </a>`).join('')}</div>`
              : `<p class="body-sm muted">Todavía no forma parte de ningún outfit.</p>`}
          </section>
        </div>
      </div>
    </div>`;
  }

  function mount(el, ctx) {
    el.addEventListener('click', async (e) => {
      const btn = e.target.closest('[data-action="delete"]');
      if (!btn) return;
      const g = S().getGarment(ctx.params.id);
      const used = S().outfitsUsingGarment(g.id).length;
      const ok = await Annie.overlay.confirm({
        title: '¿Eliminar esta prenda?',
        message: used
          ? `«${g.name}» se quitará de ${Annie.dom.plural(used, 'outfit', 'outfits')}. Los outfits que queden con menos de 2 prendas se eliminarán.`
          : `«${g.name}» se eliminará de tu armario.`,
        confirmLabel: 'Eliminar',
        danger: true
      });
      if (!ok) return;
      const snap = S().snapshot();
      const { removedOutfits } = S().deleteGarment(g.id);
      Annie.toast(removedOutfits ? `Prenda eliminada (y ${Annie.dom.plural(removedOutfits, 'outfit', 'outfits')})` : 'Prenda eliminada', {
        actionLabel: 'Deshacer',
        duration: 6000,
        onAction: () => {
          S().restore(snap);
          Annie.router.navigate(`/garment/${g.id}`);
        }
      });
      Annie.router.navigate('/wardrobe', { replace: true });
    });
  }

  return { layout: 'secondary', title: 'Prenda', render, mount };
})();
