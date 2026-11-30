/* ==========================================================================
   ANNIE — Avatar 2D ilustrativo.
   Figura estilizada con capas por categoría (abajo, arriba/vestido, abrigo,
   calzado, accesorios). Es una representación visual de colores y tipos de
   prenda: NO representa talla, ajuste ni medidas reales.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.art = Annie.art || {};

Annie.art.avatar = (function () {
  const D = () => Annie.dom;

  const P = (d, fill, stroke, extra) =>
    `<path d="${d}" fill="${fill}" stroke="${stroke || 'none'}" stroke-width="1.6" stroke-linejoin="round" ${extra || ''}/>`;
  const limb = (d, color, width) =>
    `<path d="${d}" fill="none" stroke="${color}" stroke-width="${width}" stroke-linecap="round" stroke-linejoin="round"/>`;
  const detail = (d, color) =>
    `<path d="${d}" fill="none" stroke="${color}" stroke-width="1.4" stroke-linecap="round"/>`;

  function tones(hex) {
    const light = D().luminance(hex) > 0.55;
    return { fill: hex, line: D().shade(hex, light ? -0.35 : -0.4), deep: D().shade(hex, -0.14), detail: light ? 'rgba(40,30,45,0.2)' : 'rgba(255,255,255,0.22)' };
  }

  function pick(garments, category, types) {
    return garments.find((g) => g.category === category && (!types || types.includes(g.art))) || null;
  }

  const ARM_L = 'M67 102 55 160 51 210';
  const ARM_R = 'M133 102 145 160 149 210';
  const TORSO = 'M68 96C80 88 120 88 132 96L135 208H65Z';

  function drawBottom(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    if (g.art === 'skirt') {
      return P('M68 198H132L154 306H46Z', c.fill, c.line) + detail('M80 206 64 304M100 206V304M120 206 136 304', c.detail);
    }
    const seams = g.art === 'jeans' ? detail('M72 210 71 370M128 210 129 370', 'rgba(232,196,132,0.75)') : '';
    return P('M66 198H134L132 376H106L100 236 94 376H68Z', c.fill, c.line) + seams;
  }

  function drawTop(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    const longSleeves = g.art !== 'tshirt';
    const sleeves = longSleeves
      ? limb(ARM_L, c.line, 19) + limb(ARM_R, c.line, 19) + limb(ARM_L, c.fill, 16) + limb(ARM_R, c.fill, 16)
      : P('M68 96 55 106 49 138 64 142 70 116Z', c.fill, c.line) + P('M132 96 145 106 151 138 136 142 130 116Z', c.fill, c.line);
    const extra = g.art === 'sweater' ? detail('M67 198H133', c.line) : g.art === 'shirt' ? detail('M100 98V206', c.line) : '';
    return sleeves + P(TORSO, c.fill, c.line) + extra;
  }

  function drawDress(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    return P('M70 94C80 88 120 88 130 94L128 192 156 318H44L72 192Z', c.fill, c.line) +
      detail('M73 192C90 198 110 198 127 192', c.line) + detail('M92 202 74 314M108 202 126 314', c.detail);
  }

  function drawOuter(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    const long = g.art === 'coat';
    const bottom = long ? 304 : 236;
    return limb(ARM_L, c.line, 21) + limb(ARM_R, c.line, 21) + limb(ARM_L, c.fill, 18) + limb(ARM_R, c.fill, 18) +
      P(`M64 96 96 102 94 ${bottom}H58Z`, c.fill, c.line) + P(`M136 96 104 102 106 ${bottom}H142Z`, c.fill, c.line) +
      P('M64 96 80 98 92 140 78 118Z', c.deep, c.line) + P('M136 96 120 98 108 140 122 118Z', c.deep, c.line);
  }

  function drawShoes(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    if (g.art === 'boots') {
      return P('M73 332H95V378Q95 386 87 386H73Z', c.fill, c.line) + P('M105 332H127V386H113Q105 386 105 378Z', c.fill, c.line);
    }
    return P('M70 364H96Q100 364 100 370V384H66V370Q66 364 70 364Z', c.fill, c.line) +
      P('M104 364H130Q134 364 134 370V384H100V370Q100 364 104 364Z', c.fill, c.line) +
      detail('M66 380H100M100 380H134', c.line);
  }

  function drawScarf(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    return P('M82 86C92 98 108 98 118 86L122 98C108 110 92 110 78 98Z', c.fill, c.line) +
      P('M108 102 116 160H102L98 106Z', c.fill, c.line);
  }

  function drawBag(g) {
    const c = tones(Annie.lookup.primaryHex(g));
    return detail('M128 98 161 208', c.line) +
      P('M146 206H178Q182 206 182 212V234Q182 238 178 238H146Q142 238 142 234V212Q142 206 146 206Z', c.fill, c.line) +
      `<circle cx="162" cy="218" r="3" fill="#E7C985"/>`;
  }

  /**
   * @param {object[]} garments Prendas a vestir (se toma una por capa).
   * @param {{skin?: string, label?: string}} [opts]
   */
  return function avatar(garments, opts) {
    const o = opts || {};
    const skin = o.skin || '#DDB08C';
    const skinShade = D().shade(skin, -0.12);
    const list = garments || [];

    const dress = pick(list, 'dresses');
    const top = dress ? null : pick(list, 'tops');
    const bottom = dress ? null : pick(list, 'bottoms');
    const outer = pick(list, 'outerwear');
    const shoes = pick(list, 'shoes');
    const scarf = pick(list, 'accessories', ['scarf']);
    const bag = pick(list, 'accessories', ['bag']);

    const base =
      '<ellipse cx="100" cy="390" rx="58" ry="7" fill="rgba(40,20,50,0.10)"/>' +
      P('M74 58C70 28 88 18 102 18 120 18 134 32 128 60 131 76 127 94 122 104L118 72C112 58 90 56 82 72L78 104C72 94 71 74 74 58Z', 'var(--avatar-hair)') +
      `<rect x="92" y="70" width="16" height="24" rx="6" fill="${skinShade}"/>` +
      `<circle cx="100" cy="52" r="24" fill="${skin}"/>` +
      P('M76 48C80 28 112 22 125 46 113 38 96 37 76 48Z', 'var(--avatar-hair)') +
      limb(ARM_L, skin, 13) + limb(ARM_R, skin, 13) +
      `<circle cx="51" cy="214" r="7" fill="${skin}"/><circle cx="149" cy="214" r="7" fill="${skin}"/>` +
      limb('M86 210 85 300 84 372', skin, 18) + limb('M114 210 115 300 116 372', skin, 18) +
      `<ellipse cx="84" cy="378" rx="11" ry="6" fill="${skinShade}"/><ellipse cx="116" cy="378" rx="11" ry="6" fill="${skinShade}"/>` +
      // Capa base neutra (cuando falta una prenda principal)
      P('M70 96C80 90 120 90 130 96L132 150C130 176 132 196 134 214H66C68 196 70 176 68 150Z', 'var(--avatar-base)', 'var(--avatar-base-line)');

    const layers =
      (bottom ? drawBottom(bottom) : '') +
      (top ? drawTop(top) : '') +
      (dress ? drawDress(dress) : '') +
      (outer ? drawOuter(outer) : '') +
      (scarf ? drawScarf(scarf) : '') +
      (shoes ? drawShoes(shoes) : '') +
      (bag ? drawBag(bag) : '');

    const label = o.label || 'Avatar ilustrativo con la combinación seleccionada';
    return `<svg viewBox="0 0 200 400" role="img" aria-label="${D().esc(label)}">${base}${layers}</svg>`;
  };
})();
