/* ==========================================================================
   ANNIE — Datos de demostración.
   Solo datos: sin HTML, sin estilos, sin lógica. Todo es ficticio.
   La forma de los objetos sigue docs/DATABASE.md (garments, outfits,
   outfit_items, outfit_feedback, user_preferences) para facilitar la
   migración a los modelos de Flutter/FastAPI.
   ========================================================================== */
window.Annie = window.Annie || {};

Annie.catalog = {
  categories: [
    { id: 'tops', label: 'Partes de arriba', short: 'Arriba', icon: 'shirt' },
    { id: 'bottoms', label: 'Partes de abajo', short: 'Abajo', icon: 'pants' },
    { id: 'dresses', label: 'Vestidos', short: 'Vestidos', icon: 'dress' },
    { id: 'outerwear', label: 'Abrigos y chaquetas', short: 'Abrigos', icon: 'jacket' },
    { id: 'shoes', label: 'Calzado', short: 'Calzado', icon: 'shoe' },
    { id: 'accessories', label: 'Accesorios', short: 'Accesorios', icon: 'bag' }
  ],

  // `light: true` indica que el color necesita texto/iconos oscuros encima.
  colors: [
    { id: 'black', label: 'Negro', hex: '#24212A' },
    { id: 'white', label: 'Blanco', hex: '#F4F1EA', light: true },
    { id: 'beige', label: 'Beige', hex: '#D9C4A4', light: true },
    { id: 'camel', label: 'Camel', hex: '#B88A55' },
    { id: 'gray', label: 'Gris', hex: '#8E8D93' },
    { id: 'navy', label: 'Azul marino', hex: '#263652' },
    { id: 'denim', label: 'Denim', hex: '#4C6F96' },
    { id: 'olive', label: 'Verde oliva', hex: '#6A7047' },
    { id: 'burgundy', label: 'Burdeos', hex: '#7C2A3C' },
    { id: 'terracotta', label: 'Terracota', hex: '#B9613F' },
    { id: 'mustard', label: 'Mostaza', hex: '#D2A239', light: true },
    { id: 'pink', label: 'Rosa', hex: '#E5B3C0', light: true },
    { id: 'lavender', label: 'Lavanda', hex: '#C2AEE0', light: true }
  ],

  // Colores neutros: base de las reglas de combinación de demostración.
  neutralColors: ['black', 'white', 'beige', 'camel', 'gray', 'navy', 'denim'],

  seasons: [
    { id: 'spring', label: 'Primavera' },
    { id: 'summer', label: 'Verano' },
    { id: 'autumn', label: 'Otoño' },
    { id: 'winter', label: 'Invierno' }
  ],

  occasions: [
    { id: 'casual', label: 'Casual' },
    { id: 'work', label: 'Trabajo' },
    { id: 'formal', label: 'Formal' },
    { id: 'party', label: 'Fiesta' },
    { id: 'sport', label: 'Deporte' }
  ],

  styles: [
    { id: 'classic', label: 'Clásico' },
    { id: 'minimal', label: 'Minimalista' },
    { id: 'casual', label: 'Casual' },
    { id: 'romantic', label: 'Romántico' },
    { id: 'urban', label: 'Urbano' },
    { id: 'boho', label: 'Bohemio' },
    { id: 'sporty', label: 'Deportivo' }
  ],

  // Ilustraciones disponibles por categoría (ver js/components/garment-art.js).
  artTypes: {
    tops: ['tshirt', 'shirt', 'sweater', 'blouse'],
    bottoms: ['pants', 'jeans', 'skirt'],
    dresses: ['dress'],
    outerwear: ['blazer', 'coat'],
    shoes: ['sneakers', 'boots'],
    accessories: ['bag', 'scarf']
  },

  // Contexto del día: lo elige la persona (el prototipo no consulta el pronóstico).
  weather: [
    { id: 'hot', label: 'Calor', icon: 'sun', reason: 'calor' },
    { id: 'mild', label: 'Templado', icon: 'cloud', reason: 'clima templado' },
    { id: 'rain', label: 'Lluvia', icon: 'rain', reason: 'lluvia' },
    { id: 'cold', label: 'Frío', icon: 'snow', reason: 'frío' }
  ],

  moods: [
    { id: 'calm', label: 'Calma' },
    { id: 'energy', label: 'Energía' },
    { id: 'confident', label: 'Confianza' },
    { id: 'creative', label: 'Creatividad' },
    { id: 'comfy', label: 'Comodidad' }
  ],

  // Rasgos por tipo de prenda que usan las reglas de clima y ánimo.
  // warm: abriga · light: fresca · rainProof: aguanta lluvia · rainRisk: se moja o resbala
  // structured: aporta formalidad/estructura · comfy: holgada o cómoda
  artTraits: {
    tshirt: { light: true, comfy: true },
    shirt: { light: true },
    blouse: { structured: true },
    sweater: { warm: true, comfy: true },
    pants: { structured: true },
    jeans: { comfy: true },
    skirt: { light: true },
    dress: { light: true },
    blazer: { structured: true },
    coat: { warm: true, structured: true, rainProof: true },
    sneakers: { light: true, comfy: true, rainRisk: true },
    boots: { warm: true, structured: true, rainProof: true },
    bag: {},
    scarf: { warm: true, comfy: true }
  },

  artLabels: {
    tshirt: 'Camiseta', shirt: 'Camisa', sweater: 'Suéter', blouse: 'Blusa',
    pants: 'Pantalón', jeans: 'Jean', skirt: 'Falda', dress: 'Vestido',
    blazer: 'Blazer', coat: 'Abrigo', sneakers: 'Tenis', boots: 'Botines',
    bag: 'Bolso', scarf: 'Bufanda'
  },

  avatarSkinTones: [
    { id: 'tone1', label: 'Tono 1', hex: '#F3D3BC' },
    { id: 'tone2', label: 'Tono 2', hex: '#DDB08C' },
    { id: 'tone3', label: 'Tono 3', hex: '#B57F5A' },
    { id: 'tone4', label: 'Tono 4', hex: '#7A4E35' }
  ]
};

Annie.demoData = {
  profile: {
    name: 'Valentina Ríos',
    email: 'valentina@demo.annie',
    memberSince: '2026-03-14',
    styles: ['minimal', 'classic'],
    favoriteColors: ['beige', 'lavender', 'camel'],
    avatarSkin: 'tone2'
  },

  garments: [
    { id: 'g01', name: 'Camiseta básica', category: 'tops', art: 'tshirt', colors: ['white'], seasons: ['spring', 'summer', 'autumn', 'winter'], occasions: ['casual', 'sport'], favorite: true, createdAt: '2026-11-20T10:00:00Z', notes: 'Algodón orgánico.' },
    { id: 'g02', name: 'Camisa de lino', category: 'tops', art: 'shirt', colors: ['beige'], seasons: ['spring', 'summer'], occasions: ['work', 'casual'], favorite: false, createdAt: '2026-11-18T09:00:00Z', notes: '' },
    { id: 'g03', name: 'Suéter de punto', category: 'tops', art: 'sweater', colors: ['lavender'], seasons: ['autumn', 'winter'], occasions: ['casual', 'work'], favorite: true, createdAt: '2026-11-22T17:30:00Z', notes: '' },
    { id: 'g04', name: 'Blusa satinada', category: 'tops', art: 'blouse', colors: ['burgundy'], seasons: ['autumn', 'winter'], occasions: ['work', 'party'], favorite: false, createdAt: '2026-10-30T12:00:00Z', notes: '' },
    { id: 'g05', name: 'Jean recto', category: 'bottoms', art: 'jeans', colors: ['denim'], seasons: ['spring', 'summer', 'autumn', 'winter'], occasions: ['casual'], favorite: true, createdAt: '2026-10-12T08:00:00Z', notes: 'Tiro alto.' },
    { id: 'g06', name: 'Pantalón sastre', category: 'bottoms', art: 'pants', colors: ['black'], seasons: ['spring', 'autumn', 'winter'], occasions: ['work', 'formal'], favorite: false, createdAt: '2026-10-05T08:00:00Z', notes: '' },
    { id: 'g07', name: 'Falda midi plisada', category: 'bottoms', art: 'skirt', colors: ['olive'], seasons: ['spring', 'autumn'], occasions: ['casual', 'work'], favorite: false, createdAt: '2026-11-10T15:00:00Z', notes: '' },
    { id: 'g08', name: 'Vestido midi', category: 'dresses', art: 'dress', colors: ['terracotta'], seasons: ['spring', 'summer'], occasions: ['party', 'casual'], favorite: true, createdAt: '2026-11-24T19:00:00Z', notes: 'Ideal para cenas al aire libre.' },
    { id: 'g09', name: 'Blazer estructurado', category: 'outerwear', art: 'blazer', colors: ['camel'], seasons: ['spring', 'autumn'], occasions: ['work', 'formal'], favorite: false, createdAt: '2026-09-28T11:00:00Z', notes: '' },
    { id: 'g10', name: 'Abrigo largo', category: 'outerwear', art: 'coat', colors: ['gray'], seasons: ['autumn', 'winter'], occasions: ['work', 'formal', 'casual'], favorite: false, createdAt: '2026-09-15T11:00:00Z', notes: 'Lana mezclada.' },
    { id: 'g11', name: 'Tenis blancos', category: 'shoes', art: 'sneakers', colors: ['white'], seasons: ['spring', 'summer', 'autumn'], occasions: ['casual', 'sport'], favorite: false, createdAt: '2026-08-30T10:00:00Z', notes: '' },
    { id: 'g12', name: 'Botines de cuero', category: 'shoes', art: 'boots', colors: ['black'], seasons: ['autumn', 'winter'], occasions: ['work', 'casual', 'formal'], favorite: true, createdAt: '2026-08-21T10:00:00Z', notes: '' },
    { id: 'g13', name: 'Bolso de mano', category: 'accessories', art: 'bag', colors: ['mustard'], seasons: ['spring', 'summer', 'autumn', 'winter'], occasions: ['casual', 'work', 'party'], favorite: false, createdAt: '2026-11-02T10:00:00Z', notes: '' },
    { id: 'g14', name: 'Bufanda suave', category: 'accessories', art: 'scarf', colors: ['pink'], seasons: ['autumn', 'winter'], occasions: ['casual'], favorite: false, createdAt: '2026-11-15T10:00:00Z', notes: '' }
  ],

  // Prendas de ejemplo para la cámara simulada y la opción "probar con un ejemplo".
  // Sus atributos son las "sugerencias" que muestra el análisis simulado.
  photoSamples: [
    { name: 'Suéter de cuello redondo', category: 'tops', art: 'sweater', color: 'navy', seasons: ['autumn', 'winter'], occasions: ['casual', 'work'] },
    { name: 'Camisa a rayas', category: 'tops', art: 'shirt', color: 'white', seasons: ['spring', 'summer', 'autumn'], occasions: ['work', 'casual'] },
    { name: 'Falda de lino', category: 'bottoms', art: 'skirt', color: 'beige', seasons: ['spring', 'summer'], occasions: ['casual'] },
    { name: 'Vestido de noche', category: 'dresses', art: 'dress', color: 'black', seasons: ['autumn', 'winter', 'spring'], occasions: ['party', 'formal'] },
    { name: 'Gabardina', category: 'outerwear', art: 'coat', color: 'camel', seasons: ['spring', 'autumn'], occasions: ['work', 'casual'] },
    { name: 'Tenis de lona', category: 'shoes', art: 'sneakers', color: 'pink', seasons: ['spring', 'summer'], occasions: ['casual', 'sport'] }
  ],

  // origin: 'recommended' (sugerido por ANNIE, ficticio) | 'user' (creado por la persona)
  outfits: [
    { id: 'o01', name: 'Oficina luminosa', garmentIds: ['g02', 'g06', 'g09', 'g12'], occasion: 'work', origin: 'recommended', favorite: true, rating: 5, createdAt: '2026-11-21T08:00:00Z' },
    { id: 'o02', name: 'Fin de semana relajado', garmentIds: ['g01', 'g05', 'g11', 'g13'], occasion: 'casual', origin: 'recommended', favorite: false, rating: 4, createdAt: '2026-11-19T08:00:00Z' },
    { id: 'o03', name: 'Tarde de otoño', garmentIds: ['g03', 'g07', 'g12', 'g14'], occasion: 'casual', origin: 'recommended', favorite: true, rating: 0, createdAt: '2026-11-23T08:00:00Z' },
    { id: 'o04', name: 'Cena al aire libre', garmentIds: ['g08', 'g13', 'g12'], occasion: 'party', origin: 'user', favorite: false, rating: 4, createdAt: '2026-11-12T08:00:00Z' },
    { id: 'o05', name: 'Invierno elegante', garmentIds: ['g04', 'g06', 'g10', 'g12'], occasion: 'formal', origin: 'recommended', favorite: false, rating: 3, createdAt: '2026-11-08T08:00:00Z' },
    { id: 'o06', name: 'Paseo de primavera', garmentIds: ['g02', 'g07', 'g11'], occasion: 'casual', origin: 'user', favorite: false, rating: 0, createdAt: '2026-11-01T08:00:00Z' }
  ]
};
