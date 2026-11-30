/* ==========================================================================
   ANNIE — Agregar prenda (flujo por pasos).
   origen → [cámara simulada] → vista previa + calidad → análisis simulado
   → formulario → confirmación.
   - La cámara es una simulación; también puede abrirse la cámara/galería
     real del dispositivo mediante <input type="file"> (todo queda local).
   - La calidad de la foto se mide localmente (Annie.photo).
   - El "análisis automático" es una animación de demostración: no hay IA.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.screens = Annie.screens || {};

Annie.screens.addGarment = (function () {
  const { esc, $ } = Annie.dom;
  const ui = Annie.ui;
  const L = () => Annie.lookup;
  const icon = (n, o) => Annie.icon(n, o);
  const C = Annie.catalog;

  const STEPS = [
    { id: 'photo', label: 'Foto' },
    { id: 'analysis', label: 'Análisis' },
    { id: 'details', label: 'Detalles' }
  ];
  const STEP_GROUP = { source: 0, camera: 0, preview: 0, analyzing: 1, form: 2, done: 3 };

  let flow;
  let timers = [];

  function reset() {
    flow = { step: 'source', sample: null, photo: null, cameraIndex: 0, draft: null, saved: null, busy: false };
  }
  reset();

  /* ---- Piezas visuales ---- */
  function stepper() {
    const active = STEP_GROUP[flow.step];
    return `<ol class="stepper" aria-label="Progreso">${STEPS.map((s, i) => `
      <li class="stepper__item ${i < active ? 'is-done' : ''} ${i === active ? 'is-active' : ''}" ${i === active ? 'aria-current="step"' : ''}>
        <span class="stepper__dot">${i < active ? icon('check', { size: 'sm' }) : i + 1}</span><span>${s.label}</span>
      </li>`).join('')}</ol>`;
  }

  function sampleGarment(s) {
    return { name: s.name, art: s.art, colors: [s.color], category: s.category };
  }

  function currentMedia() {
    if (flow.photo) {
      return `<div class="garment-media" style="--g-color:#9a8fa6"><img src="${esc(flow.photo.dataUrl)}" alt="Fotografía seleccionada"></div>`;
    }
    return ui.garmentMedia(sampleGarment(flow.sample), {});
  }

  function stepSource() {
    const samples = Annie.demoData.photoSamples;
    return `<div class="stack-lg">
      <div class="stack-sm">
        <h1 class="headline">Fotografía tu prenda</h1>
        <p class="muted">Una buena foto ayuda a ANNIE a reconocer el tipo de prenda y sus colores.</p>
      </div>
      <div class="source-options">
        <button class="source-option" data-action="open-camera">
          <span class="source-option__icon">${icon('camera', { size: 'lg' })}</span>
          <span class="title-sm">Cámara</span><span class="body-sm muted">Toma una foto ahora</span>
        </button>
        <button class="source-option" data-action="pick-file">
          <span class="source-option__icon">${icon('image', { size: 'lg' })}</span>
          <span class="title-sm">Galería</span><span class="body-sm muted">Elige una imagen</span>
        </button>
      </div>
      <section class="stack-sm" aria-labelledby="samples-title">
        <div class="row-between"><h2 class="title-sm" id="samples-title">O prueba con un ejemplo</h2>${ui.demoBadge('Demo')}</div>
        <div class="h-scroll samples">${samples.map((s, i) => `
          <button class="sample" data-action="use-sample" data-index="${i}" aria-label="Usar ejemplo: ${esc(s.name)}">
            ${ui.garmentMedia(sampleGarment(s), { square: true, decorative: true })}
          </button>`).join('')}</div>
      </section>
      <section class="card card--pad stack-sm" aria-labelledby="tips-title">
        <h2 class="title-sm row" id="tips-title">${icon('bulb', { size: 'sm' })}Para una buena foto</h2>
        <ul class="tips">
          <li>Luz natural o una habitación bien iluminada.</li>
          <li>Fondo liso y sin otras prendas alrededor.</li>
          <li>Prenda extendida y completa dentro del encuadre.</li>
        </ul>
      </section>
      <p class="body-sm subtle">Las imágenes se procesan en este navegador y se guardan solo aquí.</p>
    </div>`;
  }

  function stepCamera() {
    const s = Annie.demoData.photoSamples[flow.cameraIndex];
    return `<div class="camera">
      <div class="camera__viewfinder">
        <span class="camera__badge">${icon('info', { size: 'sm' })}Cámara simulada</span>
        <div class="camera__frame" aria-hidden="true"><span></span><span></span><span></span><span></span></div>
        <div class="camera__subject">${Annie.art.garment(s.art, L().color(s.color).hex, `Vista simulada: ${s.name}`)}</div>
        <p class="camera__hint">Encuadra la prenda completa dentro de las guías</p>
        <div class="camera__flash" aria-hidden="true"></div>
      </div>
      <div class="camera__controls">
        <button class="camera__ctl" data-action="pick-file"><span class="camera__side">${icon('image')}</span>Galería</button>
        <button class="camera__shutter" data-action="shutter" aria-label="Tomar foto"></button>
        <button class="camera__ctl" data-action="next-sample"><span class="camera__side">${icon('swap')}</span>Otro ejemplo</button>
      </div>
      <button class="btn btn--text btn--block" data-action="device-camera">${icon('camera', { size: 'sm' })}Usar la cámara del dispositivo</button>
    </div>`;
  }

  function stepPreview() {
    const quality = flow.photo ? flow.photo.quality : [{ ok: true, label: 'Foto de ejemplo: sin revisión de calidad.' }];
    const issues = quality.filter((q) => !q.ok).length;
    const sizeInfo = flow.photo
      ? `<p class="body-sm subtle">Original ${flow.photo.original.width}×${flow.photo.original.height} · ${(flow.photo.original.bytes / 1024 / 1024).toFixed(1)} MB → comprimida a ${flow.photo.width}×${flow.photo.height}</p>`
      : '';
    return `<div class="stack-lg">
      <div class="preview__media">${currentMedia()}</div>
      <section class="stack-sm" aria-labelledby="quality-title">
        <h2 class="title-sm" id="quality-title">Revisión de la foto</h2>
        <ul class="quality-list">${quality.map((q) => `<li class="row ${q.ok ? 'is-ok' : 'is-warn'}">${icon(q.ok ? 'check' : 'alert', { size: 'sm' })}<span>${esc(q.label)}</span></li>`).join('')}</ul>
        ${issues ? ui.notice('Puedes continuar, pero repetir la foto mejorará el resultado.', 'warning', 'alert') : ''}
        ${sizeInfo}
      </section>
      <div class="flow-actions">
        <button class="btn btn--outlined" data-action="retake">${icon('refresh', { size: 'sm' })}Repetir</button>
        <button class="btn btn--filled" data-action="use-photo">Usar esta foto</button>
      </div>
    </div>`;
  }

  const ANALYSIS_STEPS = ['Detectando la prenda', 'Identificando colores', 'Revisando luz y encuadre', 'Preparando sugerencias'];

  function stepAnalyzing() {
    return `<div class="stack-lg analyzing">
      <div class="preview__media analyzing__media">${currentMedia()}<span class="analyzing__scan" aria-hidden="true"></span></div>
      <div class="row-between"><h1 class="title-lg">Analizando tu prenda…</h1>${ui.demoBadge('Simulado')}</div>
      <ol class="steps" data-steps>${ANALYSIS_STEPS.map((label, i) => `
        <li class="step ${i === 0 ? 'is-active' : ''}"><span class="step__mark">${i === 0 ? '<span class="spinner"></span>' : ''}</span>${label}</li>`).join('')}</ol>
      <p class="body-sm subtle">Esta animación es una demostración: no se envía la imagen a ningún servicio de IA.</p>
    </div>`;
  }

  /* ---- Formulario ---- */
  function group(name, title, content, hint) {
    return `<div class="field" data-field="${name}">
      <span class="field__label" id="lbl-${name}">${esc(title)}</span>
      ${hint ? `<p class="field__hint">${esc(hint)}</p>` : ''}
      <div data-group="${name}">${content}</div>
      <p class="field__error">${icon('alert', { size: 'sm' })}<span data-error-text></span></p>
    </div>`;
  }

  function groupContent(name) {
    const d = flow.draft;
    switch (name) {
      case 'category':
        return `<div class="chip-set" role="radiogroup" aria-labelledby="lbl-category">${C.categories.map((c) =>
          `<button type="button" class="chip" role="radio" aria-checked="${d.category === c.id}" data-action="set-category" data-value="${c.id}">${icon(c.icon, { size: 'sm' })}${esc(c.short)}</button>`).join('')}</div>`;
      case 'art':
        if (!d.category) return '<p class="body-sm subtle">Elige primero una categoría.</p>';
        return `<div class="chip-set" role="radiogroup" aria-labelledby="lbl-art">${C.artTypes[d.category].map((a) =>
          `<button type="button" class="chip" role="radio" aria-checked="${d.art === a}" data-action="set-art" data-value="${a}">${esc(C.artLabels[a])}</button>`).join('')}</div>`;
      case 'colors':
        return `<div class="swatch-set">${C.colors.map((c) => ui.swatch(c, d.colors.includes(c.id), { 'data-action': 'toggle-color', 'data-value': c.id })).join('')}</div>
          <p class="body-sm muted" style="margin-top:8px">${d.colors.length ? d.colors.map((id) => esc(L().label('colors', id))).join(', ') : 'Ningún color seleccionado'}</p>`;
      case 'seasons':
        return `<div class="chip-set">
          ${ui.chip({ label: 'Todo el año', role: 'checkbox', selected: d.seasons.length === C.seasons.length, data: { 'data-action': 'all-seasons' } })}
          ${C.seasons.map((s) => ui.chip({ label: s.label, role: 'checkbox', selected: d.seasons.includes(s.id), data: { 'data-action': 'toggle-season', 'data-value': s.id } })).join('')}</div>`;
      case 'occasions':
        return `<div class="chip-set">${C.occasions.map((o) => ui.chip({ label: o.label, role: 'checkbox', selected: d.occasions.includes(o.id), data: { 'data-action': 'toggle-occasion', 'data-value': o.id } })).join('')}</div>`;
      default:
        return '';
    }
  }

  function stepForm() {
    const d = flow.draft;
    const suggestion = flow.sample
      ? 'Completamos los campos con sugerencias de demostración. Revísalos y corrige lo que necesites.'
      : 'Sugerimos un color según la foto (cálculo local). Completa el resto de los datos.';
    return `<form class="stack-lg" novalidate data-form>
      <div class="form-head">
        <div class="form-head__media">${currentMedia()}</div>
        <div class="stack-sm grow">
          <h1 class="title-lg">Detalles de la prenda</h1>
          ${ui.demoBadge('Sugerencias de demostración')}
        </div>
      </div>
      ${ui.notice(esc(suggestion))}
      ${ui.field({ name: 'name', label: 'Nombre', value: d.name, placeholder: 'Ej. Camisa blanca de lino', maxlength: 40 })}
      ${group('category', 'Categoría', groupContent('category'))}
      ${group('art', 'Tipo', groupContent('art'), 'Se usa para dibujar la prenda en el avatar.')}
      ${group('colors', 'Colores', groupContent('colors'), 'Hasta 3. El primero es el principal.')}
      ${group('seasons', 'Temporada', groupContent('seasons'))}
      ${group('occasions', 'Ocasión', groupContent('occasions'))}
      ${ui.field({ name: 'notes', label: 'Notas (opcional)', type: 'textarea', value: d.notes, placeholder: 'Tejido, talla, dónde la compraste…', maxlength: 140 })}
      <div class="flow-actions flow-actions--sticky">
        <button type="button" class="btn btn--outlined" data-action="retake">Cambiar foto</button>
        <button type="submit" class="btn btn--filled">Guardar prenda</button>
      </div>
    </form>`;
  }

  function stepDone() {
    const g = flow.saved;
    return `<div class="stack-lg done">
      <div class="done__badge">${icon('check', { size: 'lg' })}</div>
      <div class="stack-sm" style="text-align:center">
        <h1 class="headline">¡Prenda guardada!</h1>
        <p class="muted">«${esc(g.name)}» ya está en tu armario. Se guardó solo en este navegador.</p>
      </div>
      <div class="done__card">${ui.garmentCard(g)}</div>
      <div class="stack-sm">
        <a class="btn btn--filled btn--block" href="#/garment/${esc(g.id)}">Ver prenda</a>
        <a class="btn btn--tonal btn--block" href="#/builder?with=${esc(g.id)}">Crear outfit con ella</a>
        <button class="btn btn--text btn--block" data-action="add-another">Agregar otra prenda</button>
      </div>
    </div>`;
  }

  const STEP_VIEWS = { source: stepSource, camera: stepCamera, preview: stepPreview, analyzing: stepAnalyzing, form: stepForm, done: stepDone };
  const TITLES = { source: 'Agregar prenda', camera: 'Cámara', preview: 'Vista previa', analyzing: 'Análisis', form: 'Detalles', done: 'Listo' };

  function render(ctx) {
    if (!ctx.isRefresh) reset();
    return `<div class="screen add">
      <header class="app-bar">
        <button class="icon-btn" data-action="step-back" aria-label="Volver">${icon('back')}</button>
        <h1 class="app-bar__title" data-title>${TITLES[flow.step]}</h1>
        <button class="icon-btn" data-nav="back" data-fallback="/home" aria-label="Cerrar">${icon('close')}</button>
      </header>
      <div data-stepper>${stepper()}</div>
      <div class="add__body" data-host>${STEP_VIEWS[flow.step]()}</div>
      <input type="file" accept="image/*" data-file hidden>
      <input type="file" accept="image/*" capture="environment" data-capture hidden>
    </div>`;
  }

  /* ---- Comportamiento ---- */
  function mount(el, ctx) {
    const host = $('[data-host]', el);

    function go(step) {
      timers.forEach(clearTimeout);
      timers = [];
      flow.step = step;
      host.innerHTML = STEP_VIEWS[step]();
      $('[data-stepper]', el).innerHTML = stepper();
      $('[data-title]', el).textContent = TITLES[step];
      window.scrollTo(0, 0);
      if (step === 'analyzing') runAnalysis();
      if (step === 'form') bindForm();
      const heading = host.querySelector('h1');
      if (heading) { heading.tabIndex = -1; heading.focus({ preventScroll: true }); }
    }

    ctx.onCleanup(() => { timers.forEach(clearTimeout); timers = []; });

    function runAnalysis() {
      const items = Array.from(host.querySelectorAll('[data-steps] .step'));
      items.forEach((item, i) => {
        timers.push(setTimeout(() => {
          if (i > 0) {
            const prev = items[i - 1];
            prev.classList.remove('is-active');
            prev.classList.add('is-done');
            prev.querySelector('.step__mark').innerHTML = icon('check', { size: 'sm' });
          }
          item.classList.add('is-active');
          item.querySelector('.step__mark').innerHTML = '<span class="spinner"></span>';
        }, i * 700));
      });
      timers.push(setTimeout(() => {
        flow.draft = buildDraft();
        go('form');
      }, items.length * 700 + 200));
    }

    function buildDraft() {
      if (flow.sample) {
        const s = flow.sample;
        return { name: s.name, category: s.category, art: s.art, colors: [s.color], seasons: s.seasons.slice(), occasions: s.occasions.slice(), notes: '' };
      }
      return { name: '', category: null, art: null, colors: [flow.photo.suggestedColor], seasons: [], occasions: [], notes: '' };
    }

    async function handleFile(file) {
      if (!file || flow.busy) return;
      flow.busy = true;
      host.innerHTML = `<div class="empty-state"><span class="spinner"></span><p class="muted">Procesando la imagen…</p></div>`;
      try {
        flow.photo = await Annie.photo.process(file);
        flow.sample = null;
        go('preview');
      } catch (err) {
        Annie.toast(err.message || 'No se pudo procesar la imagen.');
        go('source');
      } finally {
        flow.busy = false;
      }
    }

    el.querySelectorAll('input[type="file"]').forEach((input) => {
      input.addEventListener('change', () => { handleFile(input.files[0]); input.value = ''; });
    });

    function redrawGroup(name) {
      const target = host.querySelector(`[data-group="${name}"]`);
      if (target) target.innerHTML = groupContent(name);
      ui.setFieldError(host, name, '');
    }

    function bindForm() {
      const form = host.querySelector('[data-form]');
      form.addEventListener('input', (e) => {
        if (e.target.name === 'name') { flow.draft.name = e.target.value; ui.setFieldError(form, 'name', ''); }
        if (e.target.name === 'notes') flow.draft.notes = e.target.value;
      });
      form.addEventListener('submit', (e) => {
        e.preventDefault();
        save(form);
      });
    }

    function validate(form) {
      const d = flow.draft;
      const errors = {};
      if (d.name.trim().length < 2) errors.name = 'Escribe un nombre de al menos 2 caracteres.';
      if (!d.category) errors.category = 'Elige una categoría.';
      if (!d.art) errors.art = 'Elige el tipo de prenda.';
      if (!d.colors.length) errors.colors = 'Elige al menos un color.';
      if (!d.seasons.length) errors.seasons = 'Elige al menos una temporada.';
      if (!d.occasions.length) errors.occasions = 'Elige al menos una ocasión.';
      ['name', 'category', 'art', 'colors', 'seasons', 'occasions'].forEach((k) => ui.setFieldError(form, k, errors[k] || ''));
      const first = form.querySelector('.has-error');
      if (first) {
        first.scrollIntoView({ behavior: 'smooth', block: 'center' });
        const focusable = first.querySelector('input, button');
        if (focusable) focusable.focus({ preventScroll: true });
      }
      return !first;
    }

    function save(form) {
      if (!validate(form)) return;
      const d = flow.draft;
      try {
        flow.saved = Annie.store.addGarment({
          name: d.name.trim(),
          category: d.category,
          art: d.art,
          colors: d.colors.slice(),
          seasons: d.seasons.slice(),
          occasions: d.occasions.slice(),
          notes: d.notes.trim(),
          photo: flow.photo ? flow.photo.dataUrl : undefined,
          analysis: { source: 'simulated', quality: flow.photo ? flow.photo.quality : [{ ok: true, label: 'Foto de ejemplo: sin revisión de calidad.' }] }
        });
        go('done');
      } catch (err) {
        Annie.toast(err.code === 'storage'
          ? 'No hay espacio en el almacenamiento local del navegador. Elimina prendas con foto o restablece la demo.'
          : 'No se pudo guardar la prenda.');
      }
    }

    function toggle(list, value, max) {
      const i = list.indexOf(value);
      if (i >= 0) { list.splice(i, 1); return true; }
      if (max && list.length >= max) return false;
      list.push(value);
      return true;
    }

    el.addEventListener('click', (e) => {
      const btn = e.target.closest('[data-action]');
      if (!btn || !el.contains(btn)) return;
      const v = btn.dataset.value;
      const d = flow.draft;
      switch (btn.dataset.action) {
        case 'open-camera': go('camera'); break;
        case 'pick-file': $('[data-file]', el).click(); break;
        case 'device-camera': $('[data-capture]', el).click(); break;
        case 'next-sample':
          flow.cameraIndex = (flow.cameraIndex + 1) % Annie.demoData.photoSamples.length;
          go('camera');
          break;
        case 'shutter': {
          const flash = host.querySelector('.camera__flash');
          flash.classList.add('is-on');
          btn.disabled = true;
          timers.push(setTimeout(() => {
            flow.sample = Annie.demoData.photoSamples[flow.cameraIndex];
            flow.photo = null;
            go('preview');
          }, 350));
          break;
        }
        case 'use-sample':
          flow.sample = Annie.demoData.photoSamples[Number(btn.dataset.index)];
          flow.photo = null;
          go('preview');
          break;
        case 'retake': go('source'); break;
        case 'use-photo': go('analyzing'); break;
        case 'step-back': {
          const prev = { camera: 'source', preview: 'source', analyzing: 'preview', form: 'preview' }[flow.step];
          if (prev) go(prev);
          else Annie.router.back('/home');
          break;
        }
        case 'add-another': reset(); go('source'); break;
        case 'set-category':
          d.category = v;
          if (!C.artTypes[v].includes(d.art)) d.art = C.artTypes[v].length === 1 ? C.artTypes[v][0] : null;
          redrawGroup('category');
          redrawGroup('art');
          break;
        case 'set-art': d.art = v; redrawGroup('art'); break;
        case 'toggle-color':
          if (!toggle(d.colors, v, 3)) Annie.toast('Puedes elegir hasta 3 colores.');
          redrawGroup('colors');
          break;
        case 'toggle-season': toggle(d.seasons, v); redrawGroup('seasons'); break;
        case 'all-seasons':
          d.seasons = d.seasons.length === C.seasons.length ? [] : C.seasons.map((s) => s.id);
          redrawGroup('seasons');
          break;
        case 'toggle-occasion': toggle(d.occasions, v); redrawGroup('occasions'); break;
        default: break;
      }
    });

    if (flow.step === 'form') bindForm();
  }

  return { layout: 'secondary', title: 'Agregar prenda', render, mount };
})();
