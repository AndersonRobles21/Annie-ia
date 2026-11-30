/* ==========================================================================
   ANNIE — Store local de demostración.
   Única puerta de acceso a los datos para las pantallas. Persiste en
   localStorage (solo en este navegador). En Flutter este módulo se
   corresponde con repositorios + providers de Riverpod; la API pública
   (getGarments, addGarment, rateOutfit…) se mantiene como referencia.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.store = (function () {
  const KEYS = {
    data: 'annie.v1.data',
    session: 'annie.v1.session',
    prefs: 'annie.v1.prefs'
  };

  const DEFAULT_PREFS = { theme: 'system' };

  function readJSON(key) {
    try {
      const raw = window.localStorage.getItem(key);
      return raw ? JSON.parse(raw) : null;
    } catch (err) {
      return null;
    }
  }

  /** Devuelve false si el navegador no permite guardar (privado, cuota llena). */
  function writeJSON(key, value) {
    try {
      window.localStorage.setItem(key, JSON.stringify(value));
      return true;
    } catch (err) {
      return false;
    }
  }

  function removeKey(key) {
    try {
      window.localStorage.removeItem(key);
    } catch (err) {
      /* sin almacenamiento disponible: nada que borrar */
    }
  }

  function seed() {
    return JSON.parse(JSON.stringify(Annie.demoData));
  }

  let data = readJSON(KEYS.data);
  if (!data || !Array.isArray(data.garments) || !Array.isArray(data.outfits)) {
    data = seed();
  }
  let session = readJSON(KEYS.session);
  let prefs = Object.assign({}, DEFAULT_PREFS, readJSON(KEYS.prefs));

  function persist() {
    return writeJSON(KEYS.data, data);
  }

  const byNewest = (a, b) => String(b.createdAt).localeCompare(String(a.createdAt));

  /** Copia sin claves undefined (evita pisar valores por defecto con Object.assign). */
  function defined(input) {
    const out = {};
    Object.keys(input || {}).forEach((k) => { if (input[k] !== undefined) out[k] = input[k]; });
    return out;
  }

  /* ---- Perfil ---- */
  function getProfile() {
    return data.profile;
  }

  function updateProfile(patch) {
    data.profile = Object.assign({}, data.profile, patch);
    persist();
    return data.profile;
  }

  /* ---- Prendas ---- */
  function getGarments() {
    return data.garments.slice().sort(byNewest);
  }

  function getGarment(id) {
    return data.garments.find((g) => g.id === id) || null;
  }

  /**
   * Agrega una prenda. Lanza un error con code 'storage' si no se pudo
   * guardar (por ejemplo, fotos demasiado grandes para localStorage).
   */
  function addGarment(input) {
    const garment = Object.assign(
      { id: Annie.dom.uid('g'), favorite: false, notes: '', createdAt: new Date().toISOString() },
      defined(input)
    );
    data.garments.push(garment);
    if (!persist()) {
      data.garments.pop();
      const err = new Error('No se pudo guardar en el almacenamiento local.');
      err.code = 'storage';
      throw err;
    }
    return garment;
  }

  function toggleGarmentFavorite(id) {
    const g = getGarment(id);
    if (!g) return false;
    g.favorite = !g.favorite;
    persist();
    return g.favorite;
  }

  function outfitsUsingGarment(id) {
    return data.outfits.filter((o) => o.garmentIds.includes(id));
  }

  /** Elimina la prenda y la quita de los outfits; borra outfits que queden con menos de 2 prendas. */
  function deleteGarment(id) {
    data.garments = data.garments.filter((g) => g.id !== id);
    let removedOutfits = 0;
    data.outfits = data.outfits.filter((o) => {
      o.garmentIds = o.garmentIds.filter((gid) => gid !== id);
      if (o.garmentIds.length < 2) {
        removedOutfits += 1;
        return false;
      }
      return true;
    });
    persist();
    return { removedOutfits };
  }

  /* ---- Outfits ---- */
  function getOutfits() {
    return data.outfits.slice().sort(byNewest);
  }

  function getOutfit(id) {
    return data.outfits.find((o) => o.id === id) || null;
  }

  function outfitGarments(outfit) {
    return outfit.garmentIds.map(getGarment).filter(Boolean);
  }

  function saveOutfit(raw) {
    const input = defined(raw);
    const existing = input.id ? getOutfit(input.id) : null;
    if (existing) {
      Object.assign(existing, input);
      persist();
      return existing;
    }
    delete input.id;
    const outfit = Object.assign(
      { id: Annie.dom.uid('o'), origin: 'user', favorite: false, rating: 0, createdAt: new Date().toISOString() },
      input
    );
    data.outfits.push(outfit);
    persist();
    return outfit;
  }

  function deleteOutfit(id) {
    data.outfits = data.outfits.filter((o) => o.id !== id);
    persist();
  }

  function toggleOutfitFavorite(id) {
    const o = getOutfit(id);
    if (!o) return false;
    o.favorite = !o.favorite;
    persist();
    return o.favorite;
  }

  /** Calificación 1–5. Volver a pulsar la misma estrella la elimina (0). */
  function rateOutfit(id, value) {
    const o = getOutfit(id);
    if (!o) return 0;
    o.rating = o.rating === value ? 0 : value;
    persist();
    return o.rating;
  }

  /* ---- Sesión de demostración (no hay autenticación real) ---- */
  function getSession() {
    return session;
  }

  function startSession(user) {
    session = { email: user.email, startedAt: new Date().toISOString() };
    writeJSON(KEYS.session, session);
    if (user.name) updateProfile({ name: user.name, email: user.email });
    return session;
  }

  function endSession() {
    session = null;
    removeKey(KEYS.session);
  }

  /* ---- Preferencias de la interfaz ---- */
  function getPrefs() {
    return prefs;
  }

  function setPref(key, value) {
    prefs = Object.assign({}, prefs, { [key]: value });
    writeJSON(KEYS.prefs, prefs);
  }

  /* ---- Contexto del día (clima y ánimo elegidos por la persona) ---- */
  function localDate() {
    const d = new Date();
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  }

  /** Solo vale para el día de hoy: al día siguiente vuelve a estar vacío. */
  function getDayContext() {
    const today = localDate();
    const c = prefs.day;
    return c && c.date === today ? c : { date: today, weather: null, mood: null };
  }

  function setDayContext(patch) {
    setPref('day', Object.assign({}, getDayContext(), patch));
    return getDayContext();
  }

  /** Copia completa de los datos, para poder deshacer una acción. */
  function snapshot() {
    return JSON.parse(JSON.stringify(data));
  }

  function restore(snap) {
    data = snap;
    persist();
  }

  /** Restaura los datos de demostración (conserva sesión y tema). */
  function resetData() {
    data = seed();
    persist();
  }

  return {
    getProfile, updateProfile,
    getGarments, getGarment, addGarment, toggleGarmentFavorite, deleteGarment, outfitsUsingGarment,
    getOutfits, getOutfit, outfitGarments, saveOutfit, deleteOutfit, toggleOutfitFavorite, rateOutfit,
    getSession, startSession, endSession,
    getPrefs, setPref, resetData, snapshot, restore, getDayContext, setDayContext
  };
})();

/* ---- Búsqueda en catálogos (etiquetas legibles) ---- */
Annie.lookup = (function () {
  const index = {};
  Object.keys(Annie.catalog).forEach((type) => {
    const list = Annie.catalog[type];
    if (Array.isArray(list) && list.length && typeof list[0] === 'object') {
      index[type] = {};
      list.forEach((item) => { index[type][item.id] = item; });
    }
  });

  function get(type, id) {
    return (index[type] && index[type][id]) || null;
  }

  function label(type, id) {
    const item = get(type, id);
    return item ? item.label : id;
  }

  function color(id) {
    return get('colors', id) || { id, label: id, hex: '#8E8D93' };
  }

  function primaryHex(garment) {
    return color((garment.colors && garment.colors[0]) || 'gray').hex;
  }

  return { get, label, color, primaryHex };
})();
