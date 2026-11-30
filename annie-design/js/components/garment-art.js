/* ==========================================================================
   ANNIE — Ilustraciones vectoriales de prendas (placeholder de fotografía).
   Generadas localmente: sin imágenes remotas. Cada tipo usa el color
   principal de la prenda. En la app real se reemplazan por la miniatura
   (`thumb`) almacenada en Supabase Storage.
   ========================================================================== */
window.Annie = window.Annie || {};
Annie.art = Annie.art || {};

Annie.art.garment = (function () {
  const D = () => Annie.dom;

  function palette(hex) {
    const light = D().luminance(hex) > 0.55;
    return {
      fill: hex,
      line: D().shade(hex, light ? -0.38 : -0.42),
      deep: D().shade(hex, -0.14),
      soft: D().shade(hex, 0.18),
      detail: light ? 'rgba(40,30,45,0.22)' : 'rgba(255,255,255,0.22)'
    };
  }

  const P = (d, fill, stroke, extra) =>
    `<path d="${d}" fill="${fill}" stroke="${stroke || 'none'}" ${extra || ''}/>`;
  const line = (d, color, width, extra) =>
    `<path d="${d}" fill="none" stroke="${color}" stroke-width="${width || 2}" stroke-linecap="round" stroke-linejoin="round" ${extra || ''}/>`;

  const shapes = {
    tshirt(c) {
      return P('M72 30C82 40 118 40 128 30L160 44 182 78 156 92 148 82V174Q148 180 141 180H59Q52 180 52 174V82L44 92 18 78 40 44Z', c.fill, c.line) +
        line('M80 32C88 47 112 47 120 32', c.line, 3) +
        line('M52 168H148M27 84 46 90M173 84 154 90', c.detail, 2);
    },
    shirt(c) {
      let buttons = '';
      [66, 90, 114, 138, 162].forEach((y) => { buttons += `<circle cx="106" cy="${y}" r="2.6" fill="${c.line}"/>`; });
      return P('M74 26H126L160 42 178 150 156 154 146 86V178H54V86L44 154 22 150 40 42Z', c.fill, c.line) +
        line('M100 44V178', c.line, 1.6) + buttons +
        P('M74 26 88 54 100 40Z', c.soft, c.line) + P('M126 26 112 54 100 40Z', c.soft, c.line) +
        line('M114 72H132V88H114Z', c.detail, 1.6) +
        line('M24 140 45 144M176 140 155 144', c.line, 2);
    },
    blouse(c) {
      return P('M76 30C86 34 92 40 100 58 108 40 114 34 124 30L156 40C172 56 176 80 170 100L152 98 146 84C144 110 148 150 152 178H48C52 150 56 110 54 84L48 98 30 100C24 80 28 56 44 40Z', c.fill, c.line) +
        line('M76 30C86 34 92 40 100 58 108 40 114 34 124 30', c.line, 3) +
        line('M58 136C80 144 120 144 142 136M150 96 146 84M50 96 54 84', c.detail, 2);
    },
    sweater(c) {
      let ribs = '';
      for (let x = 58; x <= 142; x += 8) ribs += `M${x} 171V180`;
      return P('M70 30C82 40 118 40 130 30L162 44C172 70 178 110 182 150L160 156C156 130 152 108 148 92V168H52V92C48 108 44 130 40 156L18 150C22 110 28 70 38 44Z', c.fill, c.line) +
        P('M52 167H148V183H52Z', c.deep, c.line) + line(ribs, c.detail, 1.6) +
        P('M18 150 40 156 37 168 15 162Z', c.deep, c.line) + P('M182 150 160 156 163 168 185 162Z', c.deep, c.line) +
        line('M70 30C82 41 118 41 130 30', c.deep, 7) + line('M70 30C82 41 118 41 130 30', c.line, 1.5);
    },
    pants(c) {
      return P('M64 22H136L142 182H110L100 72 90 182H58Z', c.fill, c.line) +
        P('M64 22H136L137 35H63Z', c.deep, c.line) +
        line('M78 42 74 178M122 42 126 178', c.detail, 1.6) +
        line('M100 35V62', c.line, 1.6);
    },
    jeans(c) {
      const stitch = 'stroke-dasharray="3 3"';
      return P('M62 22H138L145 182H111L100 74 89 182H55Z', c.fill, c.line) +
        P('M62 22H138L139 35H61Z', c.deep, c.line) +
        line('M66 37C74 52 84 54 91 52M134 37C126 52 116 54 109 52', c.line, 1.8) +
        line('M100 35V66C96 66 93 62 93 57', c.line, 1.6) +
        line('M57 170H88M112 170H143', 'rgba(232,196,132,0.85)', 1.6, stitch) +
        line('M63 40 60 166M137 40 140 166', 'rgba(232,196,132,0.6)', 1.4, stitch);
    },
    skirt(c) {
      return P('M70 30H130L158 172H42Z', c.fill, c.line) +
        P('M70 30H130L131 43H69Z', c.deep, c.line) +
        line('M80 43 58 172M90 43 79 172M100 43V172M110 43 121 172M120 43 142 172', c.detail, 1.8);
    },
    dress(c) {
      return P('M82 18H92C94 30 106 30 108 18H118L124 64C122 76 118 84 116 92L156 180H44L84 92C82 84 78 76 76 64Z', c.fill, c.line) +
        line('M84 92C94 97 106 97 116 92', c.line, 2.2) +
        line('M93 101 76 176M107 101 124 176M100 98V178', c.detail, 1.6);
    },
    blazer(c) {
      return P('M72 24H128L162 40 176 160 154 164 148 92V182H52V92L46 164 24 160 38 40Z', c.fill, c.line) +
        P('M84 24 100 76 116 24Z', '#F4F1EA', c.line) +
        P('M72 24H84L100 76 92 102 78 62Z', c.deep, c.line) + P('M128 24H116L100 76 108 102 122 62Z', c.deep, c.line) +
        line('M100 100V182', c.line, 1.6) +
        `<circle cx="100" cy="122" r="3.2" fill="${c.line}"/><circle cx="100" cy="146" r="3.2" fill="${c.line}"/>` +
        line('M62 144H84M116 144H138', c.line, 1.8);
    },
    coat(c) {
      let buttons = '';
      [80, 110, 140].forEach((y) => { buttons += `<circle cx="88" cy="${y}" r="3" fill="${c.line}"/><circle cx="112" cy="${y}" r="3" fill="${c.line}"/>`; });
      return P('M70 14H130L164 30 180 150 158 154 150 82 156 192H44L50 82 42 154 20 150 36 30Z', c.fill, c.line) +
        P('M70 14H84L100 62 88 86 74 50Z', c.deep, c.line) + P('M130 14H116L100 62 112 86 126 50Z', c.deep, c.line) +
        P('M84 14 100 62 116 14Z', c.deep, c.line) +
        line('M100 62V192', c.line, 1.6) + buttons +
        P('M49 112H151V122H49Z', c.deep, c.line);
    },
    sneakers(c) {
      const shoe = (dx, dy, fill) =>
        `<g transform="translate(${dx} ${dy})">` +
        P('M20 120C20 100 30 92 44 92H70C78 104 92 110 110 112 130 114 146 120 150 132V140H20Z', fill, c.line) +
        P('M18 138H152V150Q152 156 144 156H26Q18 156 18 148Z', '#FBFAF7', c.line) +
        line('M62 100 72 112M72 98 84 110M84 104 92 112', c.line, 1.8) +
        line('M28 128H140', c.detail, 1.4) + '</g>';
      return shoe(26, -34, c.deep) + shoe(0, 10, c.fill);
    },
    boots(c) {
      const boot = (dx, dy, fill) =>
        `<g transform="translate(${dx} ${dy})">` +
        P('M40 40H84L86 104C100 110 124 112 140 118 152 122 158 130 158 138V144H40Z', fill, c.line) +
        P('M38 142H160V152H72L68 164H40Z', D().shade(c.fill, -0.45), c.line) +
        line('M82 48V100', c.detail, 1.6) + '</g>';
      return boot(22, -22, c.deep) + boot(0, 18, c.fill);
    },
    bag(c) {
      return line('M70 86C70 40 130 40 130 86', c.line, 9) + line('M70 86C70 40 130 40 130 86', c.deep, 5) +
        P('M40 82H160L170 170Q170 180 160 180H40Q30 180 30 170Z', c.fill, c.line) +
        P('M40 82H160L156 120C130 132 70 132 44 120Z', c.deep, c.line) +
        `<circle cx="100" cy="124" r="7" fill="#E7C985" stroke="${c.line}"/>`;
    },
    scarf(c) {
      // Bufanda anudada: lazo superior y dos extremos colgantes con flecos.
      let fringe = '';
      for (let x = 64; x <= 84; x += 5) fringe += `M${x} 168L${x - 2} 182`;
      for (let x = 118; x <= 138; x += 5) fringe += `M${x} 162L${x + 2} 176`;
      return P('M108 70 132 64 142 162 116 168Z', c.deep, c.line) +
        P('M58 44C58 22 142 22 142 44 142 66 122 78 100 78 78 78 58 66 58 44ZM76 44C78 32 122 32 124 44 122 56 112 62 100 62 88 62 78 56 76 44Z', c.fill, c.line, 'fill-rule="evenodd"') +
        P('M74 64 98 72 90 168H62Z', c.fill, c.line) +
        `<ellipse cx="100" cy="74" rx="12" ry="9" fill="${c.deep}" stroke="${c.line}"/>` +
        line('M70 104H93M67 132H91M114 100 136 96M117 128 139 124', c.detail, 3) +
        line(fringe, c.line, 1.8);
    }
  };

  /**
   * @param {string} type  Tipo de ilustración (Annie.catalog.artTypes).
   * @param {string} hex   Color principal.
   * @param {string} [label] Texto alternativo; sin él la ilustración es decorativa.
   */
  return function garmentArt(type, hex, label) {
    const draw = shapes[type] || shapes.tshirt;
    const a11y = label ? `role="img" aria-label="${D().esc(label)}"` : 'aria-hidden="true"';
    return `<svg viewBox="0 0 200 200" ${a11y} stroke-width="2.4" stroke-linejoin="round">${draw(palette(hex))}</svg>`;
  };
})();
