/* ==========================================================================
   ANNIE — Reglas locales de demostración para explicar outfits.
   NO es inteligencia artificial: son reglas simples y transparentes que
   ilustran el enfoque "primero reglas, luego preferencias" de docs/ROADMAP.md
   (fase 5). Sus resultados se muestran siempre marcados como demostración.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.rules = (function () {
  const L = () => Annie.lookup;

  function byCategory(garments) {
    const map = {};
    garments.forEach((g) => { (map[g.category] = map[g.category] || []).push(g); });
    return map;
  }

  function listLabels(type, ids) {
    const labels = ids.map((id) => L().label(type, id).toLowerCase());
    if (labels.length <= 1) return labels.join('');
    return `${labels.slice(0, -1).join(', ')} y ${labels[labels.length - 1]}`;
  }

  /** Comprueba si la combinación tiene una silueta completa. */
  function structure(garments) {
    const c = byCategory(garments);
    return {
      hasTop: !!c.tops,
      hasBottom: !!c.bottoms,
      hasDress: !!c.dresses,
      hasShoes: !!c.shoes,
      complete: !!c.dresses || (!!c.tops && !!c.bottoms)
    };
  }

  const trait = (g, name) => !!(Annie.catalog.artTraits[g.art] || {})[name];
  const some = (garments, name) => garments.some((g) => trait(g, name));
  const names = (list) => list.map((g) => g.name.toLowerCase()).join(' y ');
  const cap = (s) => s.charAt(0).toUpperCase() + s.slice(1);
  const verb = (list, one, many) => (list.length > 1 ? many : one);

  /** Reglas de clima. Devuelve { delta, reason } o null. */
  function weatherRule(garments, weather) {
    const warmLayer = garments.filter((g) => trait(g, 'warm') || g.category === 'outerwear');
    switch (weather) {
      case 'cold':
        if (warmLayer.length) return { delta: 12, reason: { icon: 'snow', tone: 'good', title: 'Abrigado para el frío', text: `Incluye ${names(warmLayer.slice(0, 2))}.` } };
        return { delta: -15, reason: { icon: 'snow', tone: 'warn', title: 'Puede faltar abrigo', text: 'Para un día frío, agrega un abrigo, un suéter o botines.' } };
      case 'hot': {
        const heavy = garments.filter((g) => trait(g, 'warm'));
        if (heavy.length) return { delta: -15, reason: { icon: 'sun', tone: 'warn', title: 'Mucho abrigo para el calor', text: `${cap(names(heavy.slice(0, 2)))} ${verb(heavy.slice(0, 2), 'puede', 'pueden')} dar calor.` } };
        if (some(garments, 'light')) return { delta: 12, reason: { icon: 'sun', tone: 'good', title: 'Fresco para el calor', text: 'Prendas ligeras y sin capas de abrigo.' } };
        return { delta: 0, reason: null };
      }
      case 'rain': {
        const risk = garments.filter((g) => trait(g, 'rainRisk'));
        if (risk.length) return { delta: -12, reason: { icon: 'rain', tone: 'warn', title: 'Cuidado con la lluvia', text: `${cap(names(risk))} se ${verb(risk, 'puede', 'pueden')} mojar; mejor botines.` } };
        if (some(garments, 'rainProof')) return { delta: 12, reason: { icon: 'rain', tone: 'good', title: 'Preparado para la lluvia', text: 'Lleva piezas que resisten el agua.' } };
        return { delta: 0, reason: { icon: 'rain', tone: 'warn', title: 'Sin protección para la lluvia', text: 'Considera un abrigo o botines.' } };
      }
      case 'mild':
        if (garments.some((g) => g.category === 'outerwear')) return { delta: 8, reason: { icon: 'cloud', tone: 'good', title: 'Capas para un día templado', text: 'Puedes quitarte la chaqueta si sube la temperatura.' } };
        return { delta: 5, reason: { icon: 'cloud', tone: 'good', title: 'Ideal para un día templado', text: 'Sin exceso de abrigo ni prendas demasiado ligeras.' } };
      default:
        return null;
    }
  }

  /** Reglas de ánimo: solo suman, nunca penalizan cómo se siente alguien. */
  function moodRule(garments, mood, accents) {
    const structured = garments.filter((g) => trait(g, 'structured'));
    const comfy = garments.filter((g) => trait(g, 'comfy'));
    switch (mood) {
      case 'calm':
        return accents === 0 ? { delta: 10, reason: { icon: 'heart', tone: 'good', title: 'Paleta serena', text: 'Tonos neutros para un día en calma.' } } : null;
      case 'energy':
        return accents >= 1 ? { delta: 10, reason: { icon: 'heart', tone: 'good', title: 'Un toque de energía', text: 'El color le da vida al conjunto.' } } : null;
      case 'confident':
        return structured.length >= 2 ? { delta: 10, reason: { icon: 'heart', tone: 'good', title: 'Piezas que dan confianza', text: `Prendas estructuradas como ${names(structured.slice(0, 2))}.` } } : null;
      case 'creative':
        return accents >= 2 || (garments.some((g) => g.category === 'dresses' || g.art === 'skirt') && garments.some((g) => g.art === 'boots'))
          ? { delta: 10, reason: { icon: 'heart', tone: 'good', title: 'Con personalidad', text: 'Contrastes de color o de estilo poco habituales.' } } : null;
      case 'comfy':
        return comfy.length >= Math.ceil(garments.length / 2) ? { delta: 10, reason: { icon: 'heart', tone: 'good', title: 'Cómodo para moverte', text: `Prendas como ${names(comfy.slice(0, 2))}.` } } : null;
      default:
        return null;
    }
  }

  /**
   * Explica un outfit con reglas simples.
   * @param {object} [day] Contexto del día: { weather, mood } elegidos por la persona.
   * @returns {{score: number, reasons: Array<{icon: string, tone: 'good'|'warn', title: string, text: string, context?: boolean}>}}
   */
  function explain(garments, occasion, profile, day) {
    const reasons = [];
    let score = 40;

    if (!garments.length) return { score: 0, reasons };

    // 1. Silueta
    const s = structure(garments);
    if (s.complete) {
      score += 15;
      reasons.push({ icon: 'check', tone: 'good', title: 'Silueta completa', text: s.hasDress ? 'El vestido resuelve el look en una sola pieza.' : 'Incluye una parte de arriba y una de abajo que se complementan.' });
    } else {
      reasons.push({ icon: 'alert', tone: 'warn', title: 'Falta una pieza principal', text: 'Agrega una parte de arriba y una de abajo, o un vestido.' });
    }
    if (s.hasShoes) score += 5;

    // 2. Color
    const colorIds = Array.from(new Set(garments.flatMap((g) => g.colors || [])));
    const accents = colorIds.filter((id) => !Annie.catalog.neutralColors.includes(id));
    if (accents.length === 0) {
      score += 15;
      reasons.push({ icon: 'palette', tone: 'good', title: 'Paleta neutra', text: `Tonos ${listLabels('colors', colorIds)}: fáciles de combinar entre sí.` });
    } else if (accents.length === 1) {
      score += 15;
      reasons.push({ icon: 'palette', tone: 'good', title: 'Un color protagonista', text: `El ${L().label('colors', accents[0]).toLowerCase()} destaca sobre una base neutra.` });
    } else if (accents.length === 2) {
      score += 8;
      reasons.push({ icon: 'palette', tone: 'good', title: 'Contraste de color', text: `Combina ${listLabels('colors', accents)}; equilibra con prendas neutras.` });
    } else {
      reasons.push({ icon: 'alert', tone: 'warn', title: 'Muchos colores', text: 'Tres o más colores intensos pueden competir entre sí.' });
    }

    // 3. Temporada
    const shared = Annie.catalog.seasons
      .map((x) => x.id)
      .filter((id) => garments.every((g) => (g.seasons || []).includes(id)));
    if (shared.length) {
      score += 10;
      reasons.push({ icon: 'sun', tone: 'good', title: 'Temporada coherente', text: `Todas las prendas funcionan en ${listLabels('seasons', shared)}.` });
    } else {
      reasons.push({ icon: 'alert', tone: 'warn', title: 'Temporadas mezcladas', text: 'Algunas prendas no comparten temporada.' });
    }

    // 4. Ocasión
    if (occasion) {
      const fits = garments.filter((g) => (g.occasions || []).includes(occasion)).length;
      score += Math.round((fits / garments.length) * 10);
      const label = L().label('occasions', occasion).toLowerCase();
      reasons.push(fits === garments.length
        ? { icon: 'check', tone: 'good', title: 'Adecuado para la ocasión', text: `Todas las prendas encajan con un plan ${label}.` }
        : { icon: 'info', tone: 'warn', title: 'Ocasión parcial', text: `${fits} de ${garments.length} prendas encajan con un plan ${label}.` });
    }

    // 5. Preferencias declaradas
    const favs = (profile && profile.favoriteColors) || [];
    const liked = colorIds.filter((id) => favs.includes(id));
    if (liked.length) {
      score += 5;
      reasons.push({ icon: 'heart', tone: 'good', title: 'Tus colores favoritos', text: `Incluye ${listLabels('colors', liked)}, que marcaste en tu perfil.` });
    }

    // 6. Contexto del día (va primero: es lo que la persona acaba de elegir)
    const contextual = [];
    let maxScore = 100; // máximo alcanzable sin contexto (40 base + 60 de reglas)
    if (day) {
      if (day.weather) maxScore += 12;
      if (day.mood) maxScore += 10;
      [weatherRule(garments, day.weather), moodRule(garments, day.mood, accents.length)].forEach((r) => {
        if (!r) return;
        score += r.delta;
        if (r.reason) contextual.push(Object.assign({ context: true }, r.reason));
      });
    }

    // Se normaliza sobre el máximo posible: el contexto ordena, pero no infla la nota.
    const normalized = Math.round((score / maxScore) * 100);
    return { score: Math.max(0, Math.min(100, normalized)), reasons: contextual.concat(reasons) };
  }

  /** Texto corto del contexto del día, p. ej. "Frío · Confianza". */
  function dayLabel(day) {
    if (!day) return '';
    return [day.weather && Annie.lookup.label('weather', day.weather), day.mood && Annie.lookup.label('moods', day.mood)].filter(Boolean).join(' · ');
  }

  return { explain, structure, dayLabel };
})();
