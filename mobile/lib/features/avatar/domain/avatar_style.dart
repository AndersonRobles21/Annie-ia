import 'dart:ui';

import 'avatar_look.dart';

/// Apariencia del avatar que el usuario personaliza para verse reflejado:
/// género y cuerpo, rasgos de la cara, pelo y pose.
class AvatarStyle {
  const AvatarStyle({
    this.gender,
    this.build = BodyBuild.average,
    this.height = BodyHeight.average,
    this.proportions = const BodyProportions(),
    this.skin = SkinTone.medium,
    this.faceShape = FaceShape.oval,
    this.marks = SkinMarks.none,
    this.hairStyle = HairStyle.short,
    this.hairColor = HairColor.black,
    this.eyeShape = EyeShape.almond,
    this.eyeColor = EyeColor.darkBrown,
    this.lashes = false,
    this.eyebrows = Eyebrows.natural,
    this.nose = NoseShape.medium,
    this.mouth = MouthShape.smile,
    this.lips = LipColor.natural,
    this.facialHair = FacialHair.none,
    this.glasses = Glasses.none,
    this.homePose = AvatarPose.waving,
  });

  factory AvatarStyle.fromJson(Map<String, Object?> json) => AvatarStyle(
    gender: _byNameOrNull(AvatarGender.values, json['gender']),
    build: _byName(BodyBuild.values, json['build'], BodyBuild.average),
    height: _byName(BodyHeight.values, json['height'], BodyHeight.average),
    proportions: BodyProportions.fromJson(json['body']),
    skin: _byName(SkinTone.values, json['skin'], SkinTone.medium),
    faceShape: _byName(FaceShape.values, json['faceShape'], FaceShape.oval),
    marks: _byName(SkinMarks.values, json['marks'], SkinMarks.none),
    hairStyle: _byName(HairStyle.values, json['hairStyle'], HairStyle.short),
    hairColor: _byName(HairColor.values, json['hairColor'], HairColor.black),
    eyeShape: _byName(EyeShape.values, json['eyeShape'], EyeShape.almond),
    eyeColor: _byName(EyeColor.values, json['eyeColor'], EyeColor.darkBrown),
    lashes: json['lashes'] == true,
    eyebrows: _byName(Eyebrows.values, json['eyebrows'], Eyebrows.natural),
    nose: _byName(NoseShape.values, json['nose'], NoseShape.medium),
    mouth: _byName(MouthShape.values, json['mouth'], MouthShape.smile),
    lips: _byName(LipColor.values, json['lips'], LipColor.natural),
    facialHair: _byName(FacialHair.values, json['facialHair'], FacialHair.none),
    glasses: _byName(Glasses.values, json['glasses'], Glasses.none),
    homePose: _byName(AvatarPose.values, json['homePose'], AvatarPose.waving),
  );

  /// `null` mientras el usuario no lo haya elegido: el editor lo pide y el
  /// avatar usa un cuerpo intermedio.
  final AvatarGender? gender;
  final BodyBuild build;
  final BodyHeight height;

  /// Ajuste fino del cuerpo (pecho, cintura, caderas, piernas...).
  final BodyProportions proportions;
  final SkinTone skin;
  final FaceShape faceShape;
  final SkinMarks marks;
  final HairStyle hairStyle;

  /// En el hiyab y el turbante se aplica a la tela.
  final HairColor hairColor;
  final EyeShape eyeShape;
  final EyeColor eyeColor;
  final bool lashes;
  final Eyebrows eyebrows;
  final NoseShape nose;
  final MouthShape mouth;
  final LipColor lips;
  final FacialHair facialHair;
  final Glasses glasses;

  /// Postura del avatar en el inicio.
  final AvatarPose homePose;

  /// Si se puede elegir barba o bigote (no en el avatar de mujer).
  bool get allowsFacialHair => gender != AvatarGender.female;

  AvatarStyle copyWith({
    AvatarGender? gender,
    BodyBuild? build,
    BodyHeight? height,
    BodyProportions? proportions,
    SkinTone? skin,
    FaceShape? faceShape,
    SkinMarks? marks,
    HairStyle? hairStyle,
    HairColor? hairColor,
    EyeShape? eyeShape,
    EyeColor? eyeColor,
    bool? lashes,
    Eyebrows? eyebrows,
    NoseShape? nose,
    MouthShape? mouth,
    LipColor? lips,
    FacialHair? facialHair,
    Glasses? glasses,
    AvatarPose? homePose,
  }) => AvatarStyle(
    gender: gender ?? this.gender,
    build: build ?? this.build,
    height: height ?? this.height,
    proportions: proportions ?? this.proportions,
    skin: skin ?? this.skin,
    faceShape: faceShape ?? this.faceShape,
    marks: marks ?? this.marks,
    hairStyle: hairStyle ?? this.hairStyle,
    hairColor: hairColor ?? this.hairColor,
    eyeShape: eyeShape ?? this.eyeShape,
    eyeColor: eyeColor ?? this.eyeColor,
    lashes: lashes ?? this.lashes,
    eyebrows: eyebrows ?? this.eyebrows,
    nose: nose ?? this.nose,
    mouth: mouth ?? this.mouth,
    lips: lips ?? this.lips,
    facialHair: facialHair ?? this.facialHair,
    glasses: glasses ?? this.glasses,
    homePose: homePose ?? this.homePose,
  );

  /// Elige el género. La primera vez también propone un punto de partida
  /// (peinado, cejas, pestañas) que luego se puede cambiar libremente.
  ///
  /// El avatar de mujer no lleva barba ni bigote.
  AvatarStyle withGender(AvatarGender value) {
    final AvatarStyle base = value == AvatarGender.female
        ? copyWith(facialHair: FacialHair.none)
        : this;
    if (gender != null) return base.copyWith(gender: value);
    return switch (value) {
      AvatarGender.female => base.copyWith(
        gender: value,
        hairStyle: HairStyle.long,
        eyebrows: Eyebrows.arched,
        lashes: true,
      ),
      AvatarGender.male => copyWith(
        gender: value,
        hairStyle: HairStyle.short,
        eyebrows: Eyebrows.thick,
        faceShape: FaceShape.square,
        lashes: false,
      ),
      AvatarGender.other => copyWith(
        gender: value,
        hairStyle: HairStyle.bob,
        eyebrows: Eyebrows.natural,
      ),
    };
  }

  /// Se guarda por nombre: reordenar los enums no cambia lo guardado.
  Map<String, Object?> toJson() => {
    if (gender != null) 'gender': gender!.name,
    'build': build.name,
    'height': height.name,
    if (!proportions.isNeutral) 'body': proportions.toJson(),
    'skin': skin.name,
    'faceShape': faceShape.name,
    'marks': marks.name,
    'hairStyle': hairStyle.name,
    'hairColor': hairColor.name,
    'eyeShape': eyeShape.name,
    'eyeColor': eyeColor.name,
    'lashes': lashes,
    'eyebrows': eyebrows.name,
    'nose': nose.name,
    'mouth': mouth.name,
    'lips': lips.name,
    'facialHair': facialHair.name,
    'glasses': glasses.name,
    'homePose': homePose.name,
  };

  List<Object?> get _fields => [
    gender,
    build,
    height,
    proportions,
    skin,
    faceShape,
    marks,
    hairStyle,
    hairColor,
    eyeShape,
    eyeColor,
    lashes,
    eyebrows,
    nose,
    mouth,
    lips,
    facialHair,
    glasses,
    homePose,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! AvatarStyle) return false;
    final a = _fields;
    final b = other._fields;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_fields);
}

T _byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
    _byNameOrNull(values, name) ?? fallback;

T? _byNameOrNull<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

enum AvatarGender {
  female('Mujer'),
  male('Hombre'),
  other('Otro');

  const AvatarGender(this.label);

  final String label;
}

/// Contextura: cuánto se ensanchan torso, cintura, cadera y extremidades.
enum BodyBuild {
  slim('Delgada', 0.9),
  average('Media', 1.0),
  athletic('Atlética', 1.07),
  broad('Ancha', 1.14),
  plus('Grande', 1.28);

  const BodyBuild(this.label, this.factor);

  final String label;
  final double factor;
}

/// Deslizadores del cuerpo. Cada uno va de -1 a 1; 0 es la forma que dan
/// el género y la contextura.
enum BodySlider {
  bust('Pecho', 'Pequeño', 'Grande'),
  shoulders('Hombros', 'Estrechos', 'Anchos'),
  waist('Cintura', 'Fina', 'Ancha'),
  hips('Caderas', 'Estrechas', 'Anchas'),
  legLength('Largo de piernas', 'Cortas', 'Largas'),
  thighs('Grosor de piernas', 'Finas', 'Gruesas'),
  arms('Brazos', 'Finos', 'Gruesos');

  const BodySlider(this.label, this.minLabel, this.maxLabel);

  final String label;
  final String minLabel;
  final String maxLabel;
}

/// Valores de los [BodySlider]. Los que no se tocaron valen 0.
class BodyProportions {
  const BodyProportions([this._values = const {}]);

  factory BodyProportions.fromJson(Object? json) {
    if (json is! Map) return const BodyProportions();
    return BodyProportions({
      for (final slider in BodySlider.values)
        if (json[slider.name] case final num v)
          slider: v.toDouble().clamp(-1.0, 1.0),
    });
  }

  final Map<BodySlider, double> _values;

  double operator [](BodySlider slider) => _values[slider] ?? 0;

  BodyProportions withValue(BodySlider slider, double value) =>
      BodyProportions({..._values, slider: value.clamp(-1.0, 1.0)});

  bool get isNeutral => BodySlider.values.every((s) => this[s] == 0);

  Map<String, double> toJson() => {
    for (final slider in BodySlider.values)
      if (this[slider] != 0) slider.name: this[slider],
  };

  @override
  bool operator ==(Object other) =>
      other is BodyProportions &&
      BodySlider.values.every((s) => this[s] == other[s]);

  @override
  int get hashCode =>
      Object.hashAll([for (final s in BodySlider.values) this[s]]);
}

enum BodyHeight {
  short('Baja', 0.92),
  average('Media', 1.0),
  tall('Alta', 1.06);

  const BodyHeight(this.label, this.factor);

  final String label;
  final double factor;
}

enum SkinTone {
  porcelain('Porcelana', Color(0xFFF8E1D0), Color(0xFFE9C8B2)),
  light('Muy clara', Color(0xFFF3D5BC), Color(0xFFE2BA9C)),
  fair('Clara', Color(0xFFE6B98F), Color(0xFFCFA074)),
  olive('Oliva', Color(0xFFCCA37A), Color(0xFFB38A62)),
  medium('Media', Color(0xFFB28B67), Color(0xFF997659)),
  tan('Morena', Color(0xFFA0694A), Color(0xFF86553A)),
  chestnut('Canela', Color(0xFF8C5A3C), Color(0xFF74472D)),
  brown('Oscura', Color(0xFF7A4A2E), Color(0xFF633B23)),
  deep('Muy oscura', Color(0xFF4B2D1E), Color(0xFF3A2216)),
  ebony('Ébano', Color(0xFF3A2218), Color(0xFF2C1811));

  const SkinTone(this.label, this.base, this.shadow);

  final String label;
  final Color base;
  final Color shadow;
}

enum FaceShape {
  oval('Ovalada'),
  round('Redonda'),
  square('Cuadrada'),
  long('Alargada'),
  heart('Corazón');

  const FaceShape(this.label);

  final String label;
}

enum SkinMarks {
  none('Ninguna'),
  freckles('Pecas'),
  mole('Lunar'),
  both('Pecas y lunar');

  const SkinMarks(this.label);

  final String label;
}

enum HairColor {
  black('Negro', Color(0xFF1E1B2E)),
  darkBrown('Castaño oscuro', Color(0xFF3B2418)),
  brown('Castaño', Color(0xFF7A4A2A)),
  lightBrown('Castaño claro', Color(0xFFA0703F)),
  auburn('Caoba', Color(0xFF6E2C1E)),
  red('Pelirrojo', Color(0xFFA8432A)),
  blonde('Rubio', Color(0xFFD8A747)),
  platinum('Platino', Color(0xFFE6DAB8)),
  gray('Canoso', Color(0xFFA3A3AB)),
  white('Blanco', Color(0xFFE8E8EE)),
  blue('Azul', Color(0xFF3E5BA9)),
  pink('Rosa', Color(0xFFE07FA8)),
  purple('Morado', Color(0xFF7B4BB0)),
  green('Verde', Color(0xFF3F8A6B));

  const HairColor(this.label, this.color);

  final String label;
  final Color color;
}

/// Se guardan por nombre: el orden solo decide cómo se listan en el editor.
enum HairStyle {
  short('Corto'),
  buzz('Rapado'),
  fade('Degradado'),
  shortCurly('Rizos cortos'),
  quiff('Copete'),
  spiky('Puntas'),
  slickBack('Hacia atrás'),
  sidePart('De lado'),
  curtains('Cortinilla'),
  mohawk('Cresta'),
  manBun('Moño alto'),
  noHair('Sin pelo'),
  pixie('Pixie'),
  bob('Melena'),
  bangs('Flequillo'),
  layered('En capas'),
  long('Largo'),
  sideSwept('Largo de lado'),
  wavy('Ondulado'),
  halfUp('Semirecogido'),
  pony('Cola'),
  highPony('Cola alta'),
  pigtails('Dos colas'),
  bun('Moño'),
  braids('Trenzas'),
  cornrows('Trenzas pegadas'),
  locs('Rastas'),
  curly('Rizado'),
  longCurly('Rizos largos'),
  afro('Afro'),
  hijab('Hiyab'),
  turban('Turbante');

  const HairStyle(this.label);

  final String label;

  /// Cubre la cabeza con tela (el color se aplica a la tela).
  bool get isCovering => this == hijab || this == turban;

  /// Pelo rizado: se texturiza con bucles en vez de mechones.
  bool get isCurly =>
      this == shortCurly || this == curly || this == longCurly || this == afro;
}

enum EyeShape {
  almond('Almendrados'),
  round('Redondos'),
  narrow('Rasgados'),
  hooded('Caídos'),
  smiling('Sonrientes');

  const EyeShape(this.label);

  final String label;
}

enum EyeColor {
  black('Negro', Color(0xFF1C1414)),
  darkBrown('Café oscuro', Color(0xFF3A2414)),
  brown('Café', Color(0xFF6B4226)),
  hazel('Miel', Color(0xFF9A7230)),
  amber('Ámbar', Color(0xFFB8801E)),
  green('Verde', Color(0xFF4F7A4A)),
  blue('Azul', Color(0xFF4A78A8)),
  lightBlue('Celeste', Color(0xFF7FA9D1)),
  gray('Gris', Color(0xFF7D8A93));

  const EyeColor(this.label, this.color);

  final String label;
  final Color color;
}

enum Eyebrows {
  thin('Finas'),
  natural('Naturales'),
  arched('Arqueadas'),
  straight('Rectas'),
  thick('Pobladas');

  const Eyebrows(this.label);

  final String label;
}

enum NoseShape {
  small('Pequeña'),
  medium('Mediana'),
  wide('Ancha'),
  long('Larga');

  const NoseShape(this.label);

  final String label;
}

enum MouthShape {
  smile('Sonrisa'),
  grin('Risa'),
  neutral('Seria'),
  full('Carnosa'),
  thin('Fina');

  const MouthShape(this.label);

  final String label;
}

enum LipColor {
  natural('Natural', null),
  nude('Nude', Color(0xFFC98E7E)),
  pink('Rosa', Color(0xFFD9727F)),
  coral('Coral', Color(0xFFE2735A)),
  red('Rojo', Color(0xFFC0392B)),
  wine('Vino', Color(0xFF7B2236)),
  plum('Ciruela', Color(0xFF5E2A4A));

  const LipColor(this.label, this.color);

  final String label;

  /// `null`: se deriva del tono de piel.
  final Color? color;
}

enum FacialHair {
  none('Ninguno'),
  stubble('Sombra'),
  sideburns('Patillas'),
  mustache('Bigote'),
  goatee('Candado'),
  beard('Barba'),
  longBeard('Barba larga');

  const FacialHair(this.label);

  final String label;
}

enum Glasses {
  none('Sin lentes'),
  round('Redondos'),
  square('Cuadrados'),
  catEye('Ojo de gato'),
  sun('De sol');

  const Glasses(this.label);

  final String label;
}
