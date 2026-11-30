/* ==========================================================================
   ANNIE — Utilidades de DOM, texto, fechas y color.
   Sin estado de la app. Todas las plantillas deben escapar texto con esc().
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.dom = (function () {
  const ESCAPES = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

  function esc(value) {
    return String(value == null ? '' : value).replace(/[&<>"']/g, (c) => ESCAPES[c]);
  }

  function $(selector, root) {
    return (root || document).querySelector(selector);
  }

  function $$(selector, root) {
    return Array.from((root || document).querySelectorAll(selector));
  }

  /** Une clases ignorando valores vacíos: cx('a', cond && 'b'). */
  function cx() {
    return Array.from(arguments).filter(Boolean).join(' ');
  }

  /** Convierte {data-id: 'x', disabled: true} en atributos HTML escapados. */
  function attrs(map) {
    return Object.keys(map || {})
      .filter((k) => map[k] !== false && map[k] != null)
      .map((k) => (map[k] === true ? k : `${k}="${esc(map[k])}"`))
      .join(' ');
  }

  function uid(prefix) {
    return `${prefix}${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;
  }

  const shortDate = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'short' });
  const longDate = new Intl.DateTimeFormat('es', { day: 'numeric', month: 'long', year: 'numeric' });

  function formatDate(iso, long) {
    const date = new Date(iso);
    if (Number.isNaN(date.getTime())) return '';
    return (long ? longDate : shortDate).format(date);
  }

  function greeting(now) {
    const hour = (now || new Date()).getHours();
    if (hour < 12) return 'Buenos días';
    if (hour < 19) return 'Buenas tardes';
    return 'Buenas noches';
  }

  function plural(n, one, many) {
    return `${n} ${n === 1 ? one : many}`;
  }

  /* ---- Color ---- */
  function hexToRgb(hex) {
    const v = hex.replace('#', '');
    const n = parseInt(v.length === 3 ? v.split('').map((c) => c + c).join('') : v, 16);
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
  }

  function rgbToHex(rgb) {
    return '#' + rgb.map((c) => Math.round(Math.max(0, Math.min(255, c))).toString(16).padStart(2, '0')).join('');
  }

  /** amount < 0 oscurece hacia negro; amount > 0 aclara hacia blanco. */
  function shade(hex, amount) {
    const target = amount < 0 ? 0 : 255;
    const t = Math.abs(amount);
    return rgbToHex(hexToRgb(hex).map((c) => c + (target - c) * t));
  }

  /** Luminancia relativa (0 oscuro – 1 claro). */
  function luminance(hex) {
    const [r, g, b] = hexToRgb(hex).map((c) => {
      const s = c / 255;
      return s <= 0.03928 ? s / 12.92 : Math.pow((s + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  function colorDistance(a, b) {
    const x = hexToRgb(a);
    const y = hexToRgb(b);
    // Distancia ponderada sencilla, suficiente para sugerir un color de la paleta.
    return Math.sqrt(2 * (x[0] - y[0]) ** 2 + 4 * (x[1] - y[1]) ** 2 + 3 * (x[2] - y[2]) ** 2);
  }

  return { esc, $, $$, cx, attrs, uid, formatDate, greeting, plural, hexToRgb, rgbToHex, shade, luminance, colorDistance };
})();
