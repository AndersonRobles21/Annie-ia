/* ==========================================================================
   ANNIE — Superposiciones: hoja inferior, diálogo de confirmación y snackbar.
   Equivalentes Flutter: showModalBottomSheet, showDialog, ScaffoldMessenger.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.overlay = (function () {
  const { esc } = Annie.dom;
  let active = null; // { close }

  function root() {
    return document.getElementById('overlay-root');
  }

  function trapFocus(container, event) {
    if (event.key !== 'Tab') return;
    const focusables = Array.from(container.querySelectorAll('button, [href], input, select, textarea, [tabindex]:not([tabindex="-1"])'))
      .filter((el) => !el.disabled && el.offsetParent !== null);
    if (!focusables.length) return;
    const first = focusables[0];
    const last = focusables[focusables.length - 1];
    if (event.shiftKey && document.activeElement === first) { last.focus(); event.preventDefault(); }
    else if (!event.shiftKey && document.activeElement === last) { first.focus(); event.preventDefault(); }
  }

  function mountLayer(className, html, onDismiss) {
    closeActive();
    const previous = document.activeElement;
    const scrim = document.createElement('div');
    scrim.className = 'scrim';
    const panel = document.createElement('div');
    panel.className = className;
    panel.setAttribute('role', 'dialog');
    panel.setAttribute('aria-modal', 'true');
    panel.tabIndex = -1;
    panel.innerHTML = html;
    root().append(scrim, panel);
    document.body.style.overflow = 'hidden';

    // Botón Atrás de Android: se añade una entrada de historial con la misma
    // URL; al pulsar Atrás se cierra la capa en lugar de salir de la pantalla.
    const marker = Annie.dom.uid('layer-');
    window.history.pushState({ annieLayer: marker }, '', window.location.href);
    function onPop() {
      if (panel.isConnected) (onDismiss ? onDismiss() : close());
    }
    window.addEventListener('popstate', onPop);

    function close() {
      if (!panel.isConnected) return Promise.resolve();
      scrim.remove();
      panel.remove();
      document.removeEventListener('keydown', onKey);
      window.removeEventListener('popstate', onPop);
      document.body.style.overflow = '';
      active = null;
      if (previous && previous.isConnected && typeof previous.focus === 'function') previous.focus({ preventScroll: true });
      // Si se cerró desde la interfaz, se retira la entrada de historial añadida.
      // Devuelve una promesa que se resuelve cuando el historial ya volvió, para
      // que una navegación posterior no se mezcle con este retroceso.
      if (window.history.state && window.history.state.annieLayer === marker) {
        return new Promise((resolve) => {
          const done = () => { window.removeEventListener('popstate', done); resolve(); };
          window.addEventListener('popstate', done);
          window.history.back();
          setTimeout(done, 500);
        });
      }
      return Promise.resolve();
    }

    function onKey(e) {
      if (e.key === 'Escape') { onDismiss ? onDismiss() : close(); }
      trapFocus(panel, e);
    }

    scrim.addEventListener('click', () => (onDismiss ? onDismiss() : close()));
    document.addEventListener('keydown', onKey);
    active = { close };
    const autofocus = panel.querySelector('[autofocus]');
    (autofocus || panel).focus();
    return { panel, close };
  }

  /**
   * Deslizar hacia abajo desde el asa o el encabezado cierra la hoja (solo
   * en móvil, donde la hoja está anclada abajo).
   */
  function enableSwipeToClose(panel, close) {
    const grip = [panel.querySelector('.sheet__handle'), panel.querySelector('.sheet__header')];
    let startY = null;
    let dy = 0;
    const isBottomSheet = () => window.matchMedia('(max-width: 599px)').matches;

    function start(e) {
      if (!isBottomSheet() || e.target.closest('button')) return;
      startY = e.clientY;
      dy = 0;
      panel.style.transition = 'none';
      if (e.currentTarget.setPointerCapture) e.currentTarget.setPointerCapture(e.pointerId);
    }
    function move(e) {
      if (startY === null) return;
      dy = Math.max(0, e.clientY - startY);
      panel.style.transform = `translateY(${dy}px)`;
    }
    function end() {
      if (startY === null) return;
      startY = null;
      panel.style.transition = 'transform var(--duration-medium) var(--ease-standard)';
      if (dy > Math.min(120, panel.offsetHeight * 0.25)) {
        panel.style.transform = 'translateY(100%)';
        setTimeout(close, 200);
      } else {
        panel.style.transform = '';
      }
    }
    grip.filter(Boolean).forEach((el) => {
      el.style.touchAction = 'none';
      el.addEventListener('pointerdown', start);
      el.addEventListener('pointermove', move);
      el.addEventListener('pointerup', end);
      el.addEventListener('pointercancel', end);
    });
  }

  /**
   * Hoja inferior (diálogo centrado en tablet/escritorio).
   * @param {{title: string, body: string, footer?: string, onMount?: Function}} o
   */
  function sheet(o) {
    const id = Annie.dom.uid('sheet-');
    const html = `<div class="sheet__handle" aria-hidden="true"></div>
      <div class="sheet__header"><h2 class="sheet__title" id="${id}">${esc(o.title)}</h2>
        <button class="icon-btn" data-sheet-close aria-label="Cerrar">${Annie.icon('close')}</button></div>
      <div class="sheet__body">${o.body}</div>
      ${o.footer ? `<div class="sheet__footer">${o.footer}</div>` : ''}`;
    const layer = mountLayer('sheet', html);
    layer.panel.setAttribute('aria-labelledby', id);
    layer.panel.querySelector('[data-sheet-close]').addEventListener('click', layer.close);
    enableSwipeToClose(layer.panel, layer.close);
    if (o.onMount) o.onMount(layer.panel, layer.close);
    return layer.close;
  }

  /** Diálogo de confirmación. Resuelve true si se confirma. */
  function confirm(o) {
    return new Promise((resolve) => {
      const id = Annie.dom.uid('dlg-');
      let settled = false;
      const html = `<h2 class="dialog__title" id="${id}">${esc(o.title)}</h2>
        <p class="dialog__message">${esc(o.message)}</p>
        <div class="dialog__actions">
          <button class="btn btn--text" data-answer="no" autofocus>${esc(o.cancelLabel || 'Cancelar')}</button>
          <button class="btn ${o.danger ? 'btn--danger' : 'btn--filled'}" data-answer="yes">${esc(o.confirmLabel || 'Aceptar')}</button>
        </div>`;
      const layer = mountLayer('dialog', html, () => finish(false));
      layer.panel.setAttribute('role', 'alertdialog');
      layer.panel.setAttribute('aria-labelledby', id);
      function finish(answer) {
        if (settled) return;
        settled = true;
        layer.close().then(() => resolve(answer));
      }
      layer.panel.addEventListener('click', (e) => {
        const btn = e.target.closest('[data-answer]');
        if (btn) finish(btn.dataset.answer === 'yes');
      });
    });
  }

  function closeActive() {
    if (active) active.close();
  }

  /** Snackbar breve con acción opcional. */
  function toast(message, o) {
    const opts = o || {};
    const host = document.getElementById('toast-root');
    const el = document.createElement('div');
    el.className = 'toast';
    el.setAttribute('role', 'status');
    el.innerHTML = `<span class="toast__text">${esc(message)}</span>${opts.actionLabel ? `<button class="btn btn--text btn--sm">${esc(opts.actionLabel)}</button>` : ''}`;
    host.replaceChildren(el);
    const remove = () => {
      el.classList.add('is-leaving');
      setTimeout(() => el.remove(), 260);
    };
    const timer = setTimeout(remove, opts.duration || 3200);
    const btn = el.querySelector('button');
    if (btn) btn.addEventListener('click', () => { clearTimeout(timer); remove(); opts.onAction && opts.onAction(); });
  }

  return { sheet, confirm, toast, closeActive };
})();

Annie.toast = Annie.overlay.toast;
