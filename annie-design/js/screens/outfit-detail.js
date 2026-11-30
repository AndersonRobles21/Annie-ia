/* ==========================================================================
   ANNIE — Detalle de outfit.
   Composición o avatar, calificación, explicación (reglas locales de
   demostración, no IA), prendas incluidas y acciones.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.outfitDetail = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const L = () => Annie.lookup;
  const icon = (n, o) => Annie.icon(n, o);

  let view = 'collage';

  const RATING_TEXT = ['Toca una estrella para calificar.', 'No es para mí.', 'Poco convincente.', 'Está bien.', 'Me gusta.', '¡Me encanta!'];

  function visual(o, garments) {
    if (view === 'avatar') {
      const skin = L().get('avatarSkinTones', S().getProfile().avatarSkin);
      return `<div class="avatar-stage avatar-stage--detail">${Annie.art.avatar(garments, { skin: skin && skin.hex, label: `Avatar con el outfit ${o.name}` })}</div>`;
    }
    return ui.collage(garments);
  }

  function ratingBlock(o) {
    return `${ui.ratingInput(o.rating, o.id)}
      <p class="body-sm muted" data-rating-text>${esc(RATING_TEXT[o.rating])}${o.rating ? ' Tu calificación ajustará futuras sugerencias (simulado).' : ''}</p>`;
  }

  function explanation(o, garments) {
    const day = S().getDayContext();
    const { score, reasons } = Annie.rules.explain(garments, o.occasion, S().getProfile(), day);
    const dayText = Annie.rules.dayLabel(day);
    return `<section class="card card--pad stack" aria-labelledby="why-title">
      <div class="row-between wrap">
        <h2 class="title-md" id="why-title">¿Por qué funciona?</h2>
        ${ui.demoBadge('Reglas de demostración')}
      </div>
      <p class="body-sm muted">${dayText
        ? `Teniendo en cuenta tu día: <strong>${esc(dayText)}</strong>. <a href="#/home">Cambiar</a>`
        : 'Indica el clima y tu ánimo en <a href="#/home">Inicio</a> para afinar la explicación.'}</p>
      <div class="score">
        <div class="score__value"><span>${score}</span>/100</div>
        <div class="grow">
          <div class="score__bar" role="meter" aria-valuemin="0" aria-valuemax="100" aria-valuenow="${score}" aria-label="Compatibilidad estimada"><span style="width:${score}%"></span></div>
          <p class="body-sm muted">Compatibilidad estimada con reglas simples, no con inteligencia artificial.</p>
        </div>
      </div>
      <ul class="reasons">${reasons.map((r) => `
        <li class="reason reason--${r.tone} ${r.context ? 'reason--context' : ''}">
          <span class="reason__icon">${icon(r.icon, { size: 'sm' })}</span>
          <span><strong>${esc(r.title)}</strong><span class="body-sm muted" style="display:block">${esc(r.text)}</span></span>
        </li>`).join('')}</ul>
    </section>`;
  }

  function render(ctx) {
    const o = S().getOutfit(ctx.params.id);
    if (!o) {
      return `<div class="screen">${ui.appBar({ title: 'Outfit', back: '/outfits' })}
        ${ui.emptyState({ icon: 'sparkles', title: 'Outfit no encontrado', message: 'Puede que se haya eliminado.', action: { href: '#/outfits', label: 'Ver outfits' } })}</div>`;
    }
    if (!ctx.isRefresh) view = 'collage';
    const garments = S().outfitGarments(o);
    const origin = o.origin === 'recommended'
      ? `<span class="tag">${icon('sparkles', { size: 'sm' })}Sugerido (demo)</span>`
      : `<span class="tag tag--neutral">${icon('edit', { size: 'sm' })}Creado por ti</span>`;

    const actions = ui.favButton({ action: 'toggle-outfit-fav', id: o.id, pressed: o.favorite, surface: false }) +
      `<a class="icon-btn" href="#/builder?id=${esc(o.id)}" aria-label="Editar outfit">${icon('edit')}</a>` +
      `<button class="icon-btn" data-action="delete" aria-label="Eliminar outfit">${icon('trash')}</button>`;

    return `<div class="screen detail">
      ${ui.appBar({ title: '', back: '/outfits', actions })}
      <div class="detail__layout">
        <div class="detail__media stack">
          <div data-visual>${visual(o, garments)}</div>
          <div class="segmented segmented--block" role="group" aria-label="Vista">
            <button type="button" data-action="view" data-value="collage" aria-pressed="${view === 'collage'}">${icon('grid', { size: 'sm' })}Composición</button>
            <button type="button" data-action="view" data-value="avatar" aria-pressed="${view === 'avatar'}">${icon('person', { size: 'sm' })}Avatar</button>
          </div>
        </div>
        <div class="detail__info stack-lg">
          <div class="stack-sm">
            <div class="row wrap">${origin}<span class="tag tag--neutral">${esc(L().label('occasions', o.occasion))}</span></div>
            <h1 class="headline">${esc(o.name)}</h1>
            <p class="body-sm muted">${Annie.dom.plural(garments.length, 'prenda', 'prendas')} · ${esc(Annie.dom.formatDate(o.createdAt, true))}</p>
          </div>

          <section class="stack-sm" aria-labelledby="rate-title">
            <h2 class="title-sm" id="rate-title">¿Qué te parece?</h2>
            <div data-rating>${ratingBlock(o)}</div>
          </section>

          ${explanation(o, garments)}

          <section class="stack-sm" aria-labelledby="items-title">
            <h2 class="title-md" id="items-title">Prendas</h2>
            <div class="list">${garments.map((g) => `
              <a class="list-item" href="#/garment/${esc(g.id)}">
                <span class="list-item__thumb">${ui.garmentMedia(g, { square: true, decorative: true })}</span>
                <span class="list-item__text"><span class="list-item__title">${esc(g.name)}</span><span style="display:block;margin-top:4px">${ui.categoryTag(g.category)}</span></span>
                ${icon('chevronRight', { size: 'sm' })}
              </a>`).join('')}</div>
          </section>

          <a class="btn btn--tonal" href="#/avatar?outfit=${esc(o.id)}">${icon('person', { size: 'sm' })}Abrir en el avatar</a>
        </div>
      </div>
    </div>`;
  }

  function mount(el, ctx) {
    el.addEventListener('click', async (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      const o = S().getOutfit(ctx.params.id);
      if (!o) return;
      switch (btn.dataset.action) {
        case 'rate': {
          const value = S().rateOutfit(o.id, Number(btn.dataset.value));
          $('[data-rating]', el).innerHTML = ratingBlock(S().getOutfit(o.id));
          const star = $(`[data-action="rate"][data-value="${btn.dataset.value}"]`, el);
          if (star) star.focus();
          Annie.toast(value ? `Calificaste «${o.name}» con ${value} de 5` : 'Calificación eliminada');
          break;
        }
        case 'view':
          view = btn.dataset.value;
          ctx.refresh();
          break;
        case 'delete': {
          const ok = await Annie.overlay.confirm({ title: '¿Eliminar este outfit?', message: `«${o.name}» se eliminará. Las prendas seguirán en tu armario.`, confirmLabel: 'Eliminar', danger: true });
          if (!ok) return;
          const snap = S().snapshot();
          S().deleteOutfit(o.id);
          Annie.toast('Outfit eliminado', {
            actionLabel: 'Deshacer',
            duration: 6000,
            onAction: () => {
              S().restore(snap);
              Annie.router.navigate(`/outfit/${o.id}`);
            }
          });
          Annie.router.navigate('/outfits', { replace: true });
          break;
        }
        default: break;
      }
    });
  }

  return { layout: 'secondary', title: 'Outfit', render, mount };
})();
