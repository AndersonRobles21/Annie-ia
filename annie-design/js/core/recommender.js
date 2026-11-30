/* ==========================================================================
   ANNIE — Generador de outfits de demostración.
   Completa un outfit a partir de las prendas que la persona ya eligió
   ("bloqueadas"): combina las opciones del armario para los huecos vacíos
   y las ordena con las reglas de js/core/rules.js (incluido el clima y el
   ánimo del día). NO es IA: es una búsqueda exhaustiva con reglas simples.
   En la app real esto será un servicio del backend (fase 5), que con
   armarios grandes deberá podar candidatos en lugar de probarlos todos.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.recommender = (function () {
  const SLOT_ORDER = ['tops', 'bottoms', 'dresses', 'outerwear', 'shoes', 'accessories'];
  const MAX_COMBOS = 20000; // salvaguarda para armarios grandes del prototipo

  function byCategory(garments) {
    const map = {};
    garments.forEach((g) => { (map[g.category] = map[g.category] || []).push(g.id); });
    return map;
  }

  /** Opciones para la parte principal: arriba + abajo, o vestido. */
  function baseOptions(locked, cat) {
    if (locked.dresses) return [{ dresses: locked.dresses }];
    const tops = locked.tops ? [locked.tops] : (cat.tops || []);
    const bottoms = locked.bottoms ? [locked.bottoms] : (cat.bottoms || []);
    const out = [];
    tops.forEach((t) => bottoms.forEach((b) => out.push({ tops: t, bottoms: b })));
    // Solo se ofrecen vestidos si la persona no fijó piezas separadas.
    if (!locked.tops && !locked.bottoms) (cat.dresses || []).forEach((d) => out.push({ dresses: d }));
    return out;
  }

  const optional = (lockedId, list) => (lockedId ? [lockedId] : [null].concat(list || []));
  const required = (lockedId, list) => (lockedId ? [lockedId] : (list && list.length ? list : [null]));

  /**
   * @param {Object<string,string>} locked  Huecos fijados por la persona {categoría: idPrenda}.
   * @param {{occasion: string, profile: object, day: object}} ctx
   * @returns {Array<{slots: Object<string,string>, score: number}>} Mejores primero; sin
   *          repetir la misma parte principal + calzado.
   */
  function complete(locked, ctx) {
    const all = Annie.store.getGarments();
    const byId = {};
    all.forEach((g) => { byId[g.id] = g; });
    const cat = byCategory(all);

    const bases = baseOptions(locked, cat);
    const outers = optional(locked.outerwear, cat.outerwear);
    const shoes = required(locked.shoes, cat.shoes);
    const accs = optional(locked.accessories, cat.accessories);

    const results = [];
    let tried = 0;
    for (const base of bases) {
      for (const o of outers) {
        for (const s of shoes) {
          for (const a of accs) {
            if (tried++ > MAX_COMBOS) break;
            const slots = Object.assign({}, base);
            if (o) slots.outerwear = o;
            if (s) slots.shoes = s;
            if (a) slots.accessories = a;
            const garments = SLOT_ORDER.map((k) => slots[k]).filter(Boolean).map((id) => byId[id]);
            const { score } = Annie.rules.explain(garments, ctx.occasion, ctx.profile, ctx.day);
            // Desempate: favoritos primero y, a igualdad, menos prendas (más simple).
            const fav = garments.filter((g) => g.favorite).length;
            results.push({ slots, score, rank: score * 100 + fav * 10 - garments.length });
          }
        }
      }
    }

    results.sort((x, y) => y.rank - x.rank);

    // Variedad: una sola propuesta por cada parte principal + calzado.
    const seen = new Set();
    return results.filter((r) => {
      const key = [r.slots.tops, r.slots.bottoms, r.slots.dresses, r.slots.shoes].join('|');
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    });
  }

  return { complete };
})();
