/* ==========================================================================
   ANNIE — Procesamiento local de fotografías (sin red, sin IA).
   1. Reduce y comprime la imagen (lado largo ≤ 900 px, JPEG 0.8) para que
      quepa en localStorage; ilustra la compresión previa a la subida.
   2. Mide brillo medio, nitidez aproximada (varianza del laplaciano) y color
      dominante de la zona central. Son estimaciones heurísticas.
   En Flutter: servicio de compresión (p. ej. flutter_image_compress) y
   comprobaciones locales previas al análisis de IA (docs/ARCHITECTURE.md).
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.photo = (function () {
  const MAX_BYTES = 15 * 1024 * 1024;
  const STORE_MAX_SIDE = 900;
  const ANALYSIS_MAX_SIDE = 240;

  function loadImage(file) {
    return new Promise((resolve, reject) => {
      const url = URL.createObjectURL(file);
      const img = new Image();
      img.onload = () => { URL.revokeObjectURL(url); resolve(img); };
      img.onerror = () => { URL.revokeObjectURL(url); reject(new Error('El navegador no pudo leer esta imagen. Prueba con JPG, PNG o WebP.')); };
      img.src = url;
    });
  }

  function drawScaled(img, maxSide) {
    const scale = Math.min(1, maxSide / Math.max(img.naturalWidth, img.naturalHeight));
    const canvas = document.createElement('canvas');
    canvas.width = Math.max(1, Math.round(img.naturalWidth * scale));
    canvas.height = Math.max(1, Math.round(img.naturalHeight * scale));
    const c = canvas.getContext('2d', { willReadFrequently: true });
    c.drawImage(img, 0, 0, canvas.width, canvas.height);
    return { canvas, ctx: c };
  }

  function analyze(img) {
    const { canvas, ctx } = drawScaled(img, ANALYSIS_MAX_SIDE);
    const { width: w, height: h } = canvas;
    const px = ctx.getImageData(0, 0, w, h).data;
    const gray = new Float32Array(w * h);
    let sum = 0;
    for (let i = 0, p = 0; i < px.length; i += 4, p += 1) {
      const y = 0.2126 * px[i] + 0.7152 * px[i + 1] + 0.0722 * px[i + 2];
      gray[p] = y;
      sum += y;
    }
    const brightness = sum / (w * h) / 255;

    // Nitidez: varianza del laplaciano (valores bajos sugieren desenfoque).
    let lapSum = 0;
    let lapSq = 0;
    let n = 0;
    for (let y = 1; y < h - 1; y += 1) {
      for (let x = 1; x < w - 1; x += 1) {
        const i = y * w + x;
        const lap = gray[i - w] + gray[i + w] + gray[i - 1] + gray[i + 1] - 4 * gray[i];
        lapSum += lap;
        lapSq += lap * lap;
        n += 1;
      }
    }
    const sharpness = n ? lapSq / n - (lapSum / n) ** 2 : 0;

    // Color dominante: histograma cuantizado de la zona central (50 %).
    const buckets = {};
    for (let y = Math.floor(h * 0.25); y < h * 0.75; y += 1) {
      for (let x = Math.floor(w * 0.25); x < w * 0.75; x += 1) {
        const i = (y * w + x) * 4;
        const key = `${px[i] >> 5},${px[i + 1] >> 5},${px[i + 2] >> 5}`;
        const b = buckets[key] || (buckets[key] = { n: 0, r: 0, g: 0, b: 0 });
        b.n += 1; b.r += px[i]; b.g += px[i + 1]; b.b += px[i + 2];
      }
    }
    const top = Object.values(buckets).sort((a, b) => b.n - a.n)[0];
    const dominantHex = top ? Annie.dom.rgbToHex([top.r / top.n, top.g / top.n, top.b / top.n]) : '#888888';

    return { brightness, sharpness, dominantHex };
  }

  function nearestColor(hex) {
    return Annie.catalog.colors
      .map((c) => ({ c, d: Annie.dom.colorDistance(hex, c.hex) }))
      .sort((a, b) => a.d - b.d)[0].c;
  }

  function qualityReport(m, img) {
    const minSide = Math.min(img.naturalWidth, img.naturalHeight);
    const items = [];
    if (m.brightness < 0.2) items.push({ ok: false, label: 'Poca luz: acércate a una ventana o enciende una luz.' });
    else if (m.brightness > 0.9) items.push({ ok: false, label: 'Imagen sobreexpuesta: evita la luz directa.' });
    else items.push({ ok: true, label: 'Iluminación adecuada.' });
    items.push(minSide < 500
      ? { ok: false, label: `Resolución baja (${img.naturalWidth}×${img.naturalHeight}): acércate a la prenda.` }
      : { ok: true, label: 'Resolución suficiente.' });
    items.push(m.sharpness < 40
      ? { ok: false, label: 'Podría estar desenfocada: mantén el teléfono estable (estimación aproximada).' }
      : { ok: true, label: 'Nitidez aceptable (estimación aproximada).' });
    return items;
  }

  /** Procesa un archivo de imagen elegido por la persona. */
  async function process(file) {
    if (!file || !/^image\//.test(file.type)) throw new Error('Elige un archivo de imagen.');
    if (file.size > MAX_BYTES) throw new Error('La imagen supera 15 MB. Elige una más ligera.');
    const img = await loadImage(file);
    const metrics = analyze(img);
    const { canvas } = drawScaled(img, STORE_MAX_SIDE);
    return {
      dataUrl: canvas.toDataURL('image/jpeg', 0.8),
      width: canvas.width,
      height: canvas.height,
      original: { width: img.naturalWidth, height: img.naturalHeight, bytes: file.size },
      quality: qualityReport(metrics, img),
      suggestedColor: nearestColor(metrics.dominantHex).id
    };
  }

  return { process };
})();
