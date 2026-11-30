/* ==========================================================================
   ANNIE — Crear / editar outfit.
   Un hueco por categoría; cada hueco se llena desde una hoja con las prendas
   de esa categoría. El vestido ocupa a la vez "arriba" y "abajo".
   Vista previa en vivo (avatar + reglas de demostración).
   Rutas: #/builder · #/builder?with=<garmentId> · #/builder?id=<outfitId>
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.builder = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const S = () => Annie.store;
  const L = () => Annie.lookup;
  const icon = (n, o) => Annie.icon(n, o);

  const SLOTS = [
    { id: 'tops', label: 'Parte de arriba' },
    { id: 'bottoms', label: 'Parte de abajo' },
    { id: 'dresses', label: 'Vestido', hint: 'Reemplaza arriba y abajo' },
    { id: 'outerwear', label: 'Abrigo o chaqueta', optional: true },
    { id: 'shoes', label: 'Calzado' },
    { id: 'accessories', label: 'Accesorio', optional: true }
  ];

  let draft;

  function fromOutfit(o) {
    const slots = {};
    S().outfitGarments(o).forEach((g) => { if (!slots[g.category]) slots[g.category] = g.id; });
    return { id: o.id, name: o.name, occasion: o.occasion, slots, auto: [], gen: 0, autoName: false };
  }

  /** Huecos elegidos a mano (no generados): se respetan al generar. */
  function lockedSlots() {
    const locked = {};
    Object.keys(draft.slots).forEach((k) => { if (!draft.auto.includes(k)) locked[k] = draft.slots[k]; });
    return locked;
  }

  function generateHtml() {
    const generated = draft.auto.length > 0;
    const dayText = Annie.rules.dayLabel(S().getDayContext());
    const base = Object.keys(lockedSlots()).length ? 'Completa lo que falta con lo que mejor combina' : 'Arma un outfit completo con tu armario';
    return `<div class="generate">
      <button type="button" class="btn btn--tonal btn--block" data-action="generate">
        ${icon(generated ? 'refresh' : 'sparkles', { size: 'sm' })}${generated ? 'Otra opción' : 'Generar recomendación'}
      </button>
      <p class="generate__hint">${esc(base)}${dayText ? ` para hoy (${esc(dayText)})` : ''}. Reglas de demostración, no IA.</p>
    </div>`;
  }

  function selectedGarments() {
    return SLOTS.map((s) => draft.slots[s.id]).filter(Boolean).map((id) => S().getGarment(id)).filter(Boolean);
  }

  function slotRow(slot) {
    const g = draft.slots[slot.id] ? S().getGarment(draft.slots[slot.id]) : null;
    const cat = L().get('categories', slot.id);
    if (!g) {
      return `<li class="slot">
        <span class="slot__icon">${icon(cat.icon)}</span>
        <span class="slot__text"><span class="title-sm">${esc(slot.label)}</span><span class="body-sm muted">${esc(slot.hint || (slot.optional ? 'Opcional' : 'Sin elegir'))}</span></span>
        <button type="button" class="btn btn--tonal btn--sm" data-action="pick" data-slot="${slot.id}">${icon('plus', { size: 'sm' })}Elegir</button>
      </li>`;
    }
    return `<li class="slot slot--filled">
      <span class="slot__thumb">${ui.garmentMedia(g, { square: true, decorative: true })}</span>
      <span class="slot__text"><span class="body-sm muted">${esc(slot.label)}${draft.auto.includes(slot.id) ? ' <span class="slot__auto">Sugerida</span>' : ''}</span><span class="title-sm">${esc(g.name)}</span></span>
      <span class="row" style="gap:0">
        <button type="button" class="icon-btn" data-action="pick" data-slot="${slot.id}" aria-label="Cambiar ${esc(slot.label.toLowerCase())}">${icon('swap', { size: 'sm' })}</button>
        <button type="button" class="icon-btn" data-action="remove" data-slot="${slot.id}" aria-label="Quitar ${esc(g.name)}">${icon('close', { size: 'sm' })}</button>
      </span>
    </li>`;
  }

  function previewHtml() {
    const garments = selectedGarments();
    const skin = L().get('avatarSkinTones', S().getProfile().avatarSkin);
    const { score, reasons } = Annie.rules.explain(garments, draft.occasion, S().getProfile(), S().getDayContext());
    const top = reasons.slice(0, 3);
    return `<div class="builder__stage avatar-stage">${Annie.art.avatar(garments, { skin: skin && skin.hex })}</div>
      <div class="builder__insight">
        ${garments.length
          ? `<div class="row-between"><span class="title-sm">Compatibilidad: ${score}/100</span>${ui.demoBadge('Demo')}</div>
             <ul class="reasons reasons--compact">${top.map((r) => `<li class="reason reason--${r.tone}"><span class="reason__icon">${icon(r.icon, { size: 'sm' })}</span><span class="body-sm">${esc(r.title)}</span></li>`).join('')}</ul>`
          : '<p class="body-sm muted">Elige prendas para ver la combinación en el avatar.</p>'}
      </div>`;
  }

  function slotsHtml() {
    return `<ul class="slots">${SLOTS.map(slotRow).join('')}</ul>`;
  }

  function occasionHtml() {
    return `<div class="chip-set" role="radiogroup" aria-labelledby="lbl-occasion">${Annie.catalog.occasions.map((o) =>
      `<button type="button" class="chip" role="radio" aria-checked="${draft.occasion === o.id}" data-action="occasion" data-value="${o.id}">${esc(o.label)}</button>`).join('')}</div>`;
  }

  function render(ctx) {
    // Al volver del avatar se conserva el borrador en curso.
    const returning = draft && draft.keepFor === ctx.query.toString();
    if (returning) delete draft.keepFor;
    if (!ctx.isRefresh && !returning) {
      const editing = ctx.query.get('id') && S().getOutfit(ctx.query.get('id'));
      draft = editing ? fromOutfit(editing) : { id: null, name: '', occasion: 'casual', slots: {}, auto: [], gen: 0, autoName: false };
      const withId = ctx.query.get('with');
      const g = withId && S().getGarment(withId);
      if (g && !editing) {
        draft.slots[g.category] = g.id;
      }
    }
    const title = draft.id ? 'Editar outfit' : 'Crear outfit';

    return `<div class="screen builder">
      ${ui.appBar({ title, back: draft.id ? `/outfit/${draft.id}` : '/outfits' })}
      <div class="builder__layout">
        <aside class="builder__preview card" data-preview aria-live="polite">${previewHtml()}</aside>
        <form class="builder__form stack-lg" novalidate>
          <section class="stack-sm" aria-labelledby="slots-title">
            <div class="row-between"><h2 class="title-md" id="slots-title">Prendas</h2><span class="body-sm muted" data-count>${selectedGarments().length} elegidas</span></div>
            <div data-generate>${generateHtml()}</div>
            <div class="field" data-field="slots"><div data-slots>${slotsHtml()}</div>
              <p class="field__error">${icon('alert', { size: 'sm' })}<span data-error-text></span></p></div>
          </section>
          ${ui.field({ name: 'name', label: 'Nombre del outfit', value: draft.name, placeholder: 'Ej. Reunión del lunes', maxlength: 40 })}
          <div class="field" data-field="occasion">
            <span class="field__label" id="lbl-occasion">Ocasión</span>
            <div data-occasion>${occasionHtml()}</div>
          </div>
          <div class="flow-actions flow-actions--sticky">
            <a class="btn btn--outlined" href="#/avatar" data-action="open-avatar">${icon('person', { size: 'sm' })}Avatar</a>
            <button type="submit" class="btn btn--filled">${icon('check', { size: 'sm' })}Guardar outfit</button>
          </div>
        </form>
      </div>
    </div>`;
  }

  function mount(el, ctx) {
    const form = $('form', el);

    function update() {
      draft.auto = draft.auto.filter((k) => draft.slots[k]);
      $('[data-preview]', el).innerHTML = previewHtml();
      $('[data-slots]', el).innerHTML = slotsHtml();
      $('[data-generate]', el).innerHTML = generateHtml();
      $('[data-count]', el).textContent = `${selectedGarments().length} elegidas`;
      ui.setFieldError(el, 'slots', '');
    }

    /** Un cambio manual fija ese hueco y reinicia la secuencia de propuestas. */
    function markManual(slotId) {
      draft.auto = draft.auto.filter((k) => k !== slotId);
      draft.gen = 0;
    }

    function generate() {
      const locked = lockedSlots();
      const options = Annie.recommender.complete(locked, { occasion: draft.occasion, profile: S().getProfile(), day: S().getDayContext() });
      if (!options.length) {
        Annie.toast('Faltan prendas para completar: agrega una parte de abajo, un vestido o calzado.', { actionLabel: 'Agregar', onAction: () => Annie.router.navigate('/add') });
        return;
      }
      const pick = options[draft.gen % options.length];
      draft.gen += 1;
      draft.slots = Object.assign({}, pick.slots);
      draft.auto = Object.keys(pick.slots).filter((k) => !locked[k]);

      // Nombre sugerido solo si está vacío o lo puso el generador antes.
      const nameInput = form.querySelector('[name="name"]');
      if (!draft.name.trim() || draft.autoName) {
        const anchor = Object.keys(locked).length ? S().getGarment(locked[Object.keys(locked)[0]]) : S().getGarment(pick.slots.tops || pick.slots.dresses);
        draft.name = `${L().label('occasions', draft.occasion)} con ${anchor ? anchor.name.toLowerCase() : 'tu armario'}`.slice(0, 40);
        draft.autoName = true;
        nameInput.value = draft.name;
        ui.setFieldError(form, 'name', '');
      }
      update();
      const n = draft.auto.length;
      Annie.toast(options.length > 1
        ? `Propuesta ${((draft.gen - 1) % options.length) + 1} de ${options.length}: ${n ? Annie.dom.plural(n, 'prenda sugerida', 'prendas sugeridas') : 'ya estaba completo'}`
        : 'Esta es la mejor combinación posible con tu armario');
    }

    function assign(slotId, garmentId) {
      markManual(slotId);
      if (slotId === 'dresses' && (draft.slots.tops || draft.slots.bottoms)) {
        delete draft.slots.tops;
        delete draft.slots.bottoms;
        Annie.toast('El vestido reemplaza la parte de arriba y la de abajo');
      }
      if ((slotId === 'tops' || slotId === 'bottoms') && draft.slots.dresses) {
        delete draft.slots.dresses;
        Annie.toast('Se quitó el vestido para combinar piezas separadas');
      }
      draft.slots[slotId] = garmentId;
      update();
    }

    function openPicker(slotId) {
      const slot = SLOTS.find((s) => s.id === slotId);
      const options = S().getGarments().filter((g) => g.category === slotId);
      const body = options.length
        ? `<div class="picker">${options.map((g) => `
            <button type="button" class="picker__item" data-pick="${esc(g.id)}" aria-pressed="${draft.slots[slotId] === g.id}">
              ${ui.garmentMedia(g, { decorative: true })}
              <span class="garment-card__name">${esc(g.name)}</span>
              <span class="picker__check">${icon('check', { size: 'sm' })}</span>
            </button>`).join('')}</div>`
        : ui.emptyState({ icon: L().get('categories', slotId).icon, title: 'No hay prendas aquí', message: `Agrega una prenda de la categoría «${L().label('categories', slotId)}».`, action: { href: '#/add', label: 'Agregar prenda' } });
      Annie.overlay.sheet({
        title: `Elegir ${slot.label.toLowerCase()}`,
        body,
        onMount(panel, close) {
          panel.addEventListener('click', (e) => {
            const item = e.target.closest('[data-pick]');
            if (!item) return;
            close();
            assign(slotId, item.dataset.pick);
          });
        }
      });
    }

    form.addEventListener('input', (e) => {
      if (e.target.name === 'name') { draft.name = e.target.value; draft.autoName = false; ui.setFieldError(form, 'name', ''); }
    });

    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn) return;
      switch (btn.dataset.action) {
        case 'pick': openPicker(btn.dataset.slot); break;
        case 'generate': generate(); break;
        case 'remove':
          markManual(btn.dataset.slot);
          delete draft.slots[btn.dataset.slot];
          update();
          break;
        case 'occasion':
          draft.occasion = btn.dataset.value;
          draft.gen = 0;
          if (draft.autoName && draft.auto.length) {
            const nameInput = form.querySelector('[name="name"]');
            draft.name = draft.name.replace(/^[^ ]+/, L().label('occasions', draft.occasion));
            nameInput.value = draft.name;
          }
          $('[data-occasion]', el).innerHTML = occasionHtml();
          $('[data-preview]', el).innerHTML = previewHtml();
          break;
        case 'open-avatar': {
          e.preventDefault();
          draft.keepFor = ctx.query.toString();
          const ids = selectedGarments().map((g) => g.id);
          Annie.router.navigate(ids.length ? `/avatar?garments=${ids.join(',')}` : '/avatar');
          break;
        }
        default: break;
      }
    });

    form.addEventListener('submit', (e) => {
      e.preventDefault();
      const garments = selectedGarments();
      const structure = Annie.rules.structure(garments);
      let ok = true;
      if (garments.length < 2) {
        ui.setFieldError(form, 'slots', 'Elige al menos 2 prendas.');
        ok = false;
      } else if (!structure.complete) {
        ui.setFieldError(form, 'slots', 'Incluye una parte de arriba y una de abajo, o un vestido.');
        ok = false;
      }
      if (draft.name.trim().length < 2) {
        ui.setFieldError(form, 'name', 'Ponle un nombre de al menos 2 caracteres.');
        ok = false;
      }
      if (!ok) {
        const first = form.querySelector('.has-error');
        first.scrollIntoView({ behavior: 'smooth', block: 'center' });
        return;
      }
      const saved = S().saveOutfit({
        id: draft.id || undefined,
        name: draft.name.trim(),
        occasion: draft.occasion,
        garmentIds: garments.map((g) => g.id)
      });
      Annie.toast(draft.id ? 'Outfit actualizado' : 'Outfit guardado');
      Annie.router.navigate(`/outfit/${saved.id}`, { replace: true });
    });
  }

  return { layout: 'secondary', title: 'Crear outfit', render, mount };
})();
