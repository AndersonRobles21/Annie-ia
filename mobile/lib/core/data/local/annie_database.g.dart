// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'annie_database.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, ProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberSinceMeta = const VerificationMeta(
    'memberSince',
  );
  @override
  late final GeneratedColumn<DateTime> memberSince = GeneratedColumn<DateTime>(
    'member_since',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    email,
    memberSince,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('member_since')) {
      context.handle(
        _memberSinceMeta,
        memberSince.isAcceptableOrUnknown(
          data['member_since']!,
          _memberSinceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_memberSinceMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      memberSince: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}member_since'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class ProfileRow extends DataClass implements Insertable<ProfileRow> {
  final String id;
  final String? userId;
  final String name;
  final String email;
  final DateTime memberSince;
  final DateTime updatedAt;
  const ProfileRow({
    required this.id,
    this.userId,
    required this.name,
    required this.email,
    required this.memberSince,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['member_since'] = Variable<DateTime>(memberSince);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      email: Value(email),
      memberSince: Value(memberSince),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      memberSince: serializer.fromJson<DateTime>(json['memberSince']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'memberSince': serializer.toJson<DateTime>(memberSince),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProfileRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    String? email,
    DateTime? memberSince,
    DateTime? updatedAt,
  }) => ProfileRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    email: email ?? this.email,
    memberSince: memberSince ?? this.memberSince,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProfileRow copyWithCompanion(ProfilesCompanion data) {
    return ProfileRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      memberSince: data.memberSince.present
          ? data.memberSince.value
          : this.memberSince,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('memberSince: $memberSince, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, name, email, memberSince, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.email == this.email &&
          other.memberSince == this.memberSince &&
          other.updatedAt == this.updatedAt);
}

class ProfilesCompanion extends UpdateCompanion<ProfileRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<String> email;
  final Value<DateTime> memberSince;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.memberSince = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    required String email,
    required DateTime memberSince,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       email = Value(email),
       memberSince = Value(memberSince),
       updatedAt = Value(updatedAt);
  static Insertable<ProfileRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? email,
    Expression<DateTime>? memberSince,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (memberSince != null) 'member_since': memberSince,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<String>? email,
    Value<DateTime>? memberSince,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      memberSince: memberSince ?? this.memberSince,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (memberSince.present) {
      map['member_since'] = Variable<DateTime>(memberSince.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('memberSince: $memberSince, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfileStylesTable extends ProfileStyles
    with TableInfo<$ProfileStylesTable, ProfileStyleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileStylesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<StylePreference, String> style =
      GeneratedColumn<String>(
        'style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StylePreference>($ProfileStylesTable.$converterstyle);
  @override
  List<GeneratedColumn> get $columns => [profileId, style];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_styles';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileStyleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, style};
  @override
  ProfileStyleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileStyleRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      style: $ProfileStylesTable.$converterstyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}style'],
        )!,
      ),
    );
  }

  @override
  $ProfileStylesTable createAlias(String alias) {
    return $ProfileStylesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StylePreference, String, String> $converterstyle =
      const EnumNameConverter<StylePreference>(StylePreference.values);
}

class ProfileStyleRow extends DataClass implements Insertable<ProfileStyleRow> {
  final String profileId;
  final StylePreference style;
  const ProfileStyleRow({required this.profileId, required this.style});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    {
      map['style'] = Variable<String>(
        $ProfileStylesTable.$converterstyle.toSql(style),
      );
    }
    return map;
  }

  ProfileStylesCompanion toCompanion(bool nullToAbsent) {
    return ProfileStylesCompanion(
      profileId: Value(profileId),
      style: Value(style),
    );
  }

  factory ProfileStyleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileStyleRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      style: $ProfileStylesTable.$converterstyle.fromJson(
        serializer.fromJson<String>(json['style']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'style': serializer.toJson<String>(
        $ProfileStylesTable.$converterstyle.toJson(style),
      ),
    };
  }

  ProfileStyleRow copyWith({String? profileId, StylePreference? style}) =>
      ProfileStyleRow(
        profileId: profileId ?? this.profileId,
        style: style ?? this.style,
      );
  ProfileStyleRow copyWithCompanion(ProfileStylesCompanion data) {
    return ProfileStyleRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      style: data.style.present ? data.style.value : this.style,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileStyleRow(')
          ..write('profileId: $profileId, ')
          ..write('style: $style')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, style);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileStyleRow &&
          other.profileId == this.profileId &&
          other.style == this.style);
}

class ProfileStylesCompanion extends UpdateCompanion<ProfileStyleRow> {
  final Value<String> profileId;
  final Value<StylePreference> style;
  final Value<int> rowid;
  const ProfileStylesCompanion({
    this.profileId = const Value.absent(),
    this.style = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfileStylesCompanion.insert({
    required String profileId,
    required StylePreference style,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       style = Value(style);
  static Insertable<ProfileStyleRow> custom({
    Expression<String>? profileId,
    Expression<String>? style,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (style != null) 'style': style,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfileStylesCompanion copyWith({
    Value<String>? profileId,
    Value<StylePreference>? style,
    Value<int>? rowid,
  }) {
    return ProfileStylesCompanion(
      profileId: profileId ?? this.profileId,
      style: style ?? this.style,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (style.present) {
      map['style'] = Variable<String>(
        $ProfileStylesTable.$converterstyle.toSql(style.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileStylesCompanion(')
          ..write('profileId: $profileId, ')
          ..write('style: $style, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfileColorsTable extends ProfileColors
    with TableInfo<$ProfileColorsTable, ProfileColorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfileColorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GarmentColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GarmentColor>($ProfileColorsTable.$convertercolor);
  @override
  List<GeneratedColumn> get $columns => [profileId, color];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profile_colors';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProfileColorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, color};
  @override
  ProfileColorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProfileColorRow(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      color: $ProfileColorsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
    );
  }

  @override
  $ProfileColorsTable createAlias(String alias) {
    return $ProfileColorsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GarmentColor, String, String> $convertercolor =
      const EnumNameConverter<GarmentColor>(GarmentColor.values);
}

class ProfileColorRow extends DataClass implements Insertable<ProfileColorRow> {
  final String profileId;
  final GarmentColor color;
  const ProfileColorRow({required this.profileId, required this.color});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<String>(profileId);
    {
      map['color'] = Variable<String>(
        $ProfileColorsTable.$convertercolor.toSql(color),
      );
    }
    return map;
  }

  ProfileColorsCompanion toCompanion(bool nullToAbsent) {
    return ProfileColorsCompanion(
      profileId: Value(profileId),
      color: Value(color),
    );
  }

  factory ProfileColorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProfileColorRow(
      profileId: serializer.fromJson<String>(json['profileId']),
      color: $ProfileColorsTable.$convertercolor.fromJson(
        serializer.fromJson<String>(json['color']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<String>(profileId),
      'color': serializer.toJson<String>(
        $ProfileColorsTable.$convertercolor.toJson(color),
      ),
    };
  }

  ProfileColorRow copyWith({String? profileId, GarmentColor? color}) =>
      ProfileColorRow(
        profileId: profileId ?? this.profileId,
        color: color ?? this.color,
      );
  ProfileColorRow copyWithCompanion(ProfileColorsCompanion data) {
    return ProfileColorRow(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      color: data.color.present ? data.color.value : this.color,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProfileColorRow(')
          ..write('profileId: $profileId, ')
          ..write('color: $color')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(profileId, color);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileColorRow &&
          other.profileId == this.profileId &&
          other.color == this.color);
}

class ProfileColorsCompanion extends UpdateCompanion<ProfileColorRow> {
  final Value<String> profileId;
  final Value<GarmentColor> color;
  final Value<int> rowid;
  const ProfileColorsCompanion({
    this.profileId = const Value.absent(),
    this.color = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfileColorsCompanion.insert({
    required String profileId,
    required GarmentColor color,
    this.rowid = const Value.absent(),
  }) : profileId = Value(profileId),
       color = Value(color);
  static Insertable<ProfileColorRow> custom({
    Expression<String>? profileId,
    Expression<String>? color,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (color != null) 'color': color,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfileColorsCompanion copyWith({
    Value<String>? profileId,
    Value<GarmentColor>? color,
    Value<int>? rowid,
  }) {
    return ProfileColorsCompanion(
      profileId: profileId ?? this.profileId,
      color: color ?? this.color,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $ProfileColorsTable.$convertercolor.toSql(color.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfileColorsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('color: $color, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GarmentsTable extends Garments
    with TableInfo<$GarmentsTable, GarmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GarmentCategory, String>
  category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<GarmentCategory>($GarmentsTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<GarmentType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GarmentType>($GarmentsTable.$convertertype);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GarmentStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(GarmentStatus.available.name),
      ).withConverter<GarmentStatus>($GarmentsTable.$converterstatus);
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    category,
    type,
    notes,
    favorite,
    status,
    isDemo,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garments';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GarmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $GarmentsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      type: $GarmentsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      status: $GarmentsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $GarmentsTable createAlias(String alias) {
    return $GarmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GarmentCategory, String, String>
  $convertercategory = const EnumNameConverter<GarmentCategory>(
    GarmentCategory.values,
  );
  static JsonTypeConverter2<GarmentType, String, String> $convertertype =
      const EnumNameConverter<GarmentType>(GarmentType.values);
  static JsonTypeConverter2<GarmentStatus, String, String> $converterstatus =
      const EnumNameConverter<GarmentStatus>(GarmentStatus.values);
}

class GarmentRow extends DataClass implements Insertable<GarmentRow> {
  final String id;
  final String? userId;
  final String name;
  final GarmentCategory category;
  final GarmentType type;
  final String notes;
  final bool favorite;
  final GarmentStatus status;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const GarmentRow({
    required this.id,
    this.userId,
    required this.name,
    required this.category,
    required this.type,
    required this.notes,
    required this.favorite,
    required this.status,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $GarmentsTable.$convertercategory.toSql(category),
      );
    }
    {
      map['type'] = Variable<String>($GarmentsTable.$convertertype.toSql(type));
    }
    map['notes'] = Variable<String>(notes);
    map['favorite'] = Variable<bool>(favorite);
    {
      map['status'] = Variable<String>(
        $GarmentsTable.$converterstatus.toSql(status),
      );
    }
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  GarmentsCompanion toCompanion(bool nullToAbsent) {
    return GarmentsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      category: Value(category),
      type: Value(type),
      notes: Value(notes),
      favorite: Value(favorite),
      status: Value(status),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory GarmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      category: $GarmentsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      type: $GarmentsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      notes: serializer.fromJson<String>(json['notes']),
      favorite: serializer.fromJson<bool>(json['favorite']),
      status: $GarmentsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $GarmentsTable.$convertercategory.toJson(category),
      ),
      'type': serializer.toJson<String>(
        $GarmentsTable.$convertertype.toJson(type),
      ),
      'notes': serializer.toJson<String>(notes),
      'favorite': serializer.toJson<bool>(favorite),
      'status': serializer.toJson<String>(
        $GarmentsTable.$converterstatus.toJson(status),
      ),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  GarmentRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    GarmentCategory? category,
    GarmentType? type,
    String? notes,
    bool? favorite,
    GarmentStatus? status,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => GarmentRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    category: category ?? this.category,
    type: type ?? this.type,
    notes: notes ?? this.notes,
    favorite: favorite ?? this.favorite,
    status: status ?? this.status,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  GarmentRow copyWithCompanion(GarmentsCompanion data) {
    return GarmentRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      type: data.type.present ? data.type.value : this.type,
      notes: data.notes.present ? data.notes.value : this.notes,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      status: data.status.present ? data.status.value : this.status,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('notes: $notes, ')
          ..write('favorite: $favorite, ')
          ..write('status: $status, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    category,
    type,
    notes,
    favorite,
    status,
    isDemo,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.category == this.category &&
          other.type == this.type &&
          other.notes == this.notes &&
          other.favorite == this.favorite &&
          other.status == this.status &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class GarmentsCompanion extends UpdateCompanion<GarmentRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<GarmentCategory> category;
  final Value<GarmentType> type;
  final Value<String> notes;
  final Value<bool> favorite;
  final Value<GarmentStatus> status;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const GarmentsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.type = const Value.absent(),
    this.notes = const Value.absent(),
    this.favorite = const Value.absent(),
    this.status = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GarmentsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    required GarmentCategory category,
    required GarmentType type,
    this.notes = const Value.absent(),
    this.favorite = const Value.absent(),
    this.status = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category),
       type = Value(type),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<GarmentRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? type,
    Expression<String>? notes,
    Expression<bool>? favorite,
    Expression<String>? status,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (type != null) 'type': type,
      if (notes != null) 'notes': notes,
      if (favorite != null) 'favorite': favorite,
      if (status != null) 'status': status,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GarmentsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<GarmentCategory>? category,
    Value<GarmentType>? type,
    Value<String>? notes,
    Value<bool>? favorite,
    Value<GarmentStatus>? status,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return GarmentsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      category: category ?? this.category,
      type: type ?? this.type,
      notes: notes ?? this.notes,
      favorite: favorite ?? this.favorite,
      status: status ?? this.status,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(
        $GarmentsTable.$convertercategory.toSql(category.value),
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $GarmentsTable.$convertertype.toSql(type.value),
      );
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $GarmentsTable.$converterstatus.toSql(status.value),
      );
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('type: $type, ')
          ..write('notes: $notes, ')
          ..write('favorite: $favorite, ')
          ..write('status: $status, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GarmentColorsTable extends GarmentColors
    with TableInfo<$GarmentColorsTable, GarmentColorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentColorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<GarmentColor, String> color =
      GeneratedColumn<String>(
        'color',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GarmentColor>($GarmentColorsTable.$convertercolor);
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [garmentId, color, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garment_colors';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentColorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {garmentId, color};
  @override
  GarmentColorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentColorRow(
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      color: $GarmentColorsTable.$convertercolor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}color'],
        )!,
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $GarmentColorsTable createAlias(String alias) {
    return $GarmentColorsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GarmentColor, String, String> $convertercolor =
      const EnumNameConverter<GarmentColor>(GarmentColor.values);
}

class GarmentColorRow extends DataClass implements Insertable<GarmentColorRow> {
  final String garmentId;
  final GarmentColor color;
  final int position;
  const GarmentColorRow({
    required this.garmentId,
    required this.color,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['garment_id'] = Variable<String>(garmentId);
    {
      map['color'] = Variable<String>(
        $GarmentColorsTable.$convertercolor.toSql(color),
      );
    }
    map['position'] = Variable<int>(position);
    return map;
  }

  GarmentColorsCompanion toCompanion(bool nullToAbsent) {
    return GarmentColorsCompanion(
      garmentId: Value(garmentId),
      color: Value(color),
      position: Value(position),
    );
  }

  factory GarmentColorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentColorRow(
      garmentId: serializer.fromJson<String>(json['garmentId']),
      color: $GarmentColorsTable.$convertercolor.fromJson(
        serializer.fromJson<String>(json['color']),
      ),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'garmentId': serializer.toJson<String>(garmentId),
      'color': serializer.toJson<String>(
        $GarmentColorsTable.$convertercolor.toJson(color),
      ),
      'position': serializer.toJson<int>(position),
    };
  }

  GarmentColorRow copyWith({
    String? garmentId,
    GarmentColor? color,
    int? position,
  }) => GarmentColorRow(
    garmentId: garmentId ?? this.garmentId,
    color: color ?? this.color,
    position: position ?? this.position,
  );
  GarmentColorRow copyWithCompanion(GarmentColorsCompanion data) {
    return GarmentColorRow(
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      color: data.color.present ? data.color.value : this.color,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentColorRow(')
          ..write('garmentId: $garmentId, ')
          ..write('color: $color, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(garmentId, color, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentColorRow &&
          other.garmentId == this.garmentId &&
          other.color == this.color &&
          other.position == this.position);
}

class GarmentColorsCompanion extends UpdateCompanion<GarmentColorRow> {
  final Value<String> garmentId;
  final Value<GarmentColor> color;
  final Value<int> position;
  final Value<int> rowid;
  const GarmentColorsCompanion({
    this.garmentId = const Value.absent(),
    this.color = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GarmentColorsCompanion.insert({
    required String garmentId,
    required GarmentColor color,
    required int position,
    this.rowid = const Value.absent(),
  }) : garmentId = Value(garmentId),
       color = Value(color),
       position = Value(position);
  static Insertable<GarmentColorRow> custom({
    Expression<String>? garmentId,
    Expression<String>? color,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (garmentId != null) 'garment_id': garmentId,
      if (color != null) 'color': color,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GarmentColorsCompanion copyWith({
    Value<String>? garmentId,
    Value<GarmentColor>? color,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return GarmentColorsCompanion(
      garmentId: garmentId ?? this.garmentId,
      color: color ?? this.color,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (color.present) {
      map['color'] = Variable<String>(
        $GarmentColorsTable.$convertercolor.toSql(color.value),
      );
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentColorsCompanion(')
          ..write('garmentId: $garmentId, ')
          ..write('color: $color, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GarmentSeasonsTable extends GarmentSeasons
    with TableInfo<$GarmentSeasonsTable, GarmentSeasonRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentSeasonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Season, String> season =
      GeneratedColumn<String>(
        'season',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Season>($GarmentSeasonsTable.$converterseason);
  @override
  List<GeneratedColumn> get $columns => [garmentId, season];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garment_seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentSeasonRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {garmentId, season};
  @override
  GarmentSeasonRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentSeasonRow(
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      season: $GarmentSeasonsTable.$converterseason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}season'],
        )!,
      ),
    );
  }

  @override
  $GarmentSeasonsTable createAlias(String alias) {
    return $GarmentSeasonsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Season, String, String> $converterseason =
      const EnumNameConverter<Season>(Season.values);
}

class GarmentSeasonRow extends DataClass
    implements Insertable<GarmentSeasonRow> {
  final String garmentId;
  final Season season;
  const GarmentSeasonRow({required this.garmentId, required this.season});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['garment_id'] = Variable<String>(garmentId);
    {
      map['season'] = Variable<String>(
        $GarmentSeasonsTable.$converterseason.toSql(season),
      );
    }
    return map;
  }

  GarmentSeasonsCompanion toCompanion(bool nullToAbsent) {
    return GarmentSeasonsCompanion(
      garmentId: Value(garmentId),
      season: Value(season),
    );
  }

  factory GarmentSeasonRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentSeasonRow(
      garmentId: serializer.fromJson<String>(json['garmentId']),
      season: $GarmentSeasonsTable.$converterseason.fromJson(
        serializer.fromJson<String>(json['season']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'garmentId': serializer.toJson<String>(garmentId),
      'season': serializer.toJson<String>(
        $GarmentSeasonsTable.$converterseason.toJson(season),
      ),
    };
  }

  GarmentSeasonRow copyWith({String? garmentId, Season? season}) =>
      GarmentSeasonRow(
        garmentId: garmentId ?? this.garmentId,
        season: season ?? this.season,
      );
  GarmentSeasonRow copyWithCompanion(GarmentSeasonsCompanion data) {
    return GarmentSeasonRow(
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      season: data.season.present ? data.season.value : this.season,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentSeasonRow(')
          ..write('garmentId: $garmentId, ')
          ..write('season: $season')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(garmentId, season);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentSeasonRow &&
          other.garmentId == this.garmentId &&
          other.season == this.season);
}

class GarmentSeasonsCompanion extends UpdateCompanion<GarmentSeasonRow> {
  final Value<String> garmentId;
  final Value<Season> season;
  final Value<int> rowid;
  const GarmentSeasonsCompanion({
    this.garmentId = const Value.absent(),
    this.season = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GarmentSeasonsCompanion.insert({
    required String garmentId,
    required Season season,
    this.rowid = const Value.absent(),
  }) : garmentId = Value(garmentId),
       season = Value(season);
  static Insertable<GarmentSeasonRow> custom({
    Expression<String>? garmentId,
    Expression<String>? season,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (garmentId != null) 'garment_id': garmentId,
      if (season != null) 'season': season,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GarmentSeasonsCompanion copyWith({
    Value<String>? garmentId,
    Value<Season>? season,
    Value<int>? rowid,
  }) {
    return GarmentSeasonsCompanion(
      garmentId: garmentId ?? this.garmentId,
      season: season ?? this.season,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (season.present) {
      map['season'] = Variable<String>(
        $GarmentSeasonsTable.$converterseason.toSql(season.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentSeasonsCompanion(')
          ..write('garmentId: $garmentId, ')
          ..write('season: $season, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GarmentOccasionsTable extends GarmentOccasions
    with TableInfo<$GarmentOccasionsTable, GarmentOccasionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentOccasionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Occasion, String> occasion =
      GeneratedColumn<String>(
        'occasion',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Occasion>($GarmentOccasionsTable.$converteroccasion);
  @override
  List<GeneratedColumn> get $columns => [garmentId, occasion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garment_occasions';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentOccasionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {garmentId, occasion};
  @override
  GarmentOccasionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentOccasionRow(
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      occasion: $GarmentOccasionsTable.$converteroccasion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}occasion'],
        )!,
      ),
    );
  }

  @override
  $GarmentOccasionsTable createAlias(String alias) {
    return $GarmentOccasionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Occasion, String, String> $converteroccasion =
      const EnumNameConverter<Occasion>(Occasion.values);
}

class GarmentOccasionRow extends DataClass
    implements Insertable<GarmentOccasionRow> {
  final String garmentId;
  final Occasion occasion;
  const GarmentOccasionRow({required this.garmentId, required this.occasion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['garment_id'] = Variable<String>(garmentId);
    {
      map['occasion'] = Variable<String>(
        $GarmentOccasionsTable.$converteroccasion.toSql(occasion),
      );
    }
    return map;
  }

  GarmentOccasionsCompanion toCompanion(bool nullToAbsent) {
    return GarmentOccasionsCompanion(
      garmentId: Value(garmentId),
      occasion: Value(occasion),
    );
  }

  factory GarmentOccasionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentOccasionRow(
      garmentId: serializer.fromJson<String>(json['garmentId']),
      occasion: $GarmentOccasionsTable.$converteroccasion.fromJson(
        serializer.fromJson<String>(json['occasion']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'garmentId': serializer.toJson<String>(garmentId),
      'occasion': serializer.toJson<String>(
        $GarmentOccasionsTable.$converteroccasion.toJson(occasion),
      ),
    };
  }

  GarmentOccasionRow copyWith({String? garmentId, Occasion? occasion}) =>
      GarmentOccasionRow(
        garmentId: garmentId ?? this.garmentId,
        occasion: occasion ?? this.occasion,
      );
  GarmentOccasionRow copyWithCompanion(GarmentOccasionsCompanion data) {
    return GarmentOccasionRow(
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentOccasionRow(')
          ..write('garmentId: $garmentId, ')
          ..write('occasion: $occasion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(garmentId, occasion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentOccasionRow &&
          other.garmentId == this.garmentId &&
          other.occasion == this.occasion);
}

class GarmentOccasionsCompanion extends UpdateCompanion<GarmentOccasionRow> {
  final Value<String> garmentId;
  final Value<Occasion> occasion;
  final Value<int> rowid;
  const GarmentOccasionsCompanion({
    this.garmentId = const Value.absent(),
    this.occasion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GarmentOccasionsCompanion.insert({
    required String garmentId,
    required Occasion occasion,
    this.rowid = const Value.absent(),
  }) : garmentId = Value(garmentId),
       occasion = Value(occasion);
  static Insertable<GarmentOccasionRow> custom({
    Expression<String>? garmentId,
    Expression<String>? occasion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (garmentId != null) 'garment_id': garmentId,
      if (occasion != null) 'occasion': occasion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GarmentOccasionsCompanion copyWith({
    Value<String>? garmentId,
    Value<Occasion>? occasion,
    Value<int>? rowid,
  }) {
    return GarmentOccasionsCompanion(
      garmentId: garmentId ?? this.garmentId,
      occasion: occasion ?? this.occasion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(
        $GarmentOccasionsTable.$converteroccasion.toSql(occasion.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentOccasionsCompanion(')
          ..write('garmentId: $garmentId, ')
          ..write('occasion: $occasion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GarmentImagesTable extends GarmentImages
    with TableInfo<$GarmentImagesTable, GarmentImageRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GarmentImagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<PhotoVariant, String> variant =
      GeneratedColumn<String>(
        'variant',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PhotoVariant>($GarmentImagesTable.$convertervariant);
  static const VerificationMeta _localPathMeta = const VerificationMeta(
    'localPath',
  );
  @override
  late final GeneratedColumn<String> localPath = GeneratedColumn<String>(
    'local_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remoteKeyMeta = const VerificationMeta(
    'remoteKey',
  );
  @override
  late final GeneratedColumn<String> remoteKey = GeneratedColumn<String>(
    'remote_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    garmentId,
    variant,
    localPath,
    remoteKey,
    width,
    height,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'garment_images';
  @override
  VerificationContext validateIntegrity(
    Insertable<GarmentImageRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    if (data.containsKey('local_path')) {
      context.handle(
        _localPathMeta,
        localPath.isAcceptableOrUnknown(data['local_path']!, _localPathMeta),
      );
    } else if (isInserting) {
      context.missing(_localPathMeta);
    }
    if (data.containsKey('remote_key')) {
      context.handle(
        _remoteKeyMeta,
        remoteKey.isAcceptableOrUnknown(data['remote_key']!, _remoteKeyMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {garmentId, variant},
  ];
  @override
  GarmentImageRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GarmentImageRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      variant: $GarmentImagesTable.$convertervariant.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}variant'],
        )!,
      ),
      localPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_path'],
      )!,
      remoteKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_key'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GarmentImagesTable createAlias(String alias) {
    return $GarmentImagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PhotoVariant, String, String> $convertervariant =
      const EnumNameConverter<PhotoVariant>(PhotoVariant.values);
}

class GarmentImageRow extends DataClass implements Insertable<GarmentImageRow> {
  final String id;
  final String garmentId;
  final PhotoVariant variant;

  /// Ruta relativa a la carpeta privada de fotos.
  final String localPath;

  /// Clave en Supabase Storage; vacía hasta sincronizar.
  final String? remoteKey;
  final int width;
  final int height;
  final int sizeBytes;
  final DateTime createdAt;
  const GarmentImageRow({
    required this.id,
    required this.garmentId,
    required this.variant,
    required this.localPath,
    this.remoteKey,
    required this.width,
    required this.height,
    required this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['garment_id'] = Variable<String>(garmentId);
    {
      map['variant'] = Variable<String>(
        $GarmentImagesTable.$convertervariant.toSql(variant),
      );
    }
    map['local_path'] = Variable<String>(localPath);
    if (!nullToAbsent || remoteKey != null) {
      map['remote_key'] = Variable<String>(remoteKey);
    }
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GarmentImagesCompanion toCompanion(bool nullToAbsent) {
    return GarmentImagesCompanion(
      id: Value(id),
      garmentId: Value(garmentId),
      variant: Value(variant),
      localPath: Value(localPath),
      remoteKey: remoteKey == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteKey),
      width: Value(width),
      height: Value(height),
      sizeBytes: Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory GarmentImageRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GarmentImageRow(
      id: serializer.fromJson<String>(json['id']),
      garmentId: serializer.fromJson<String>(json['garmentId']),
      variant: $GarmentImagesTable.$convertervariant.fromJson(
        serializer.fromJson<String>(json['variant']),
      ),
      localPath: serializer.fromJson<String>(json['localPath']),
      remoteKey: serializer.fromJson<String?>(json['remoteKey']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'garmentId': serializer.toJson<String>(garmentId),
      'variant': serializer.toJson<String>(
        $GarmentImagesTable.$convertervariant.toJson(variant),
      ),
      'localPath': serializer.toJson<String>(localPath),
      'remoteKey': serializer.toJson<String?>(remoteKey),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GarmentImageRow copyWith({
    String? id,
    String? garmentId,
    PhotoVariant? variant,
    String? localPath,
    Value<String?> remoteKey = const Value.absent(),
    int? width,
    int? height,
    int? sizeBytes,
    DateTime? createdAt,
  }) => GarmentImageRow(
    id: id ?? this.id,
    garmentId: garmentId ?? this.garmentId,
    variant: variant ?? this.variant,
    localPath: localPath ?? this.localPath,
    remoteKey: remoteKey.present ? remoteKey.value : this.remoteKey,
    width: width ?? this.width,
    height: height ?? this.height,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  GarmentImageRow copyWithCompanion(GarmentImagesCompanion data) {
    return GarmentImageRow(
      id: data.id.present ? data.id.value : this.id,
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      variant: data.variant.present ? data.variant.value : this.variant,
      localPath: data.localPath.present ? data.localPath.value : this.localPath,
      remoteKey: data.remoteKey.present ? data.remoteKey.value : this.remoteKey,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GarmentImageRow(')
          ..write('id: $id, ')
          ..write('garmentId: $garmentId, ')
          ..write('variant: $variant, ')
          ..write('localPath: $localPath, ')
          ..write('remoteKey: $remoteKey, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    garmentId,
    variant,
    localPath,
    remoteKey,
    width,
    height,
    sizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GarmentImageRow &&
          other.id == this.id &&
          other.garmentId == this.garmentId &&
          other.variant == this.variant &&
          other.localPath == this.localPath &&
          other.remoteKey == this.remoteKey &&
          other.width == this.width &&
          other.height == this.height &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class GarmentImagesCompanion extends UpdateCompanion<GarmentImageRow> {
  final Value<String> id;
  final Value<String> garmentId;
  final Value<PhotoVariant> variant;
  final Value<String> localPath;
  final Value<String?> remoteKey;
  final Value<int> width;
  final Value<int> height;
  final Value<int> sizeBytes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const GarmentImagesCompanion({
    this.id = const Value.absent(),
    this.garmentId = const Value.absent(),
    this.variant = const Value.absent(),
    this.localPath = const Value.absent(),
    this.remoteKey = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GarmentImagesCompanion.insert({
    required String id,
    required String garmentId,
    required PhotoVariant variant,
    required String localPath,
    this.remoteKey = const Value.absent(),
    required int width,
    required int height,
    required int sizeBytes,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       garmentId = Value(garmentId),
       variant = Value(variant),
       localPath = Value(localPath),
       width = Value(width),
       height = Value(height),
       sizeBytes = Value(sizeBytes),
       createdAt = Value(createdAt);
  static Insertable<GarmentImageRow> custom({
    Expression<String>? id,
    Expression<String>? garmentId,
    Expression<String>? variant,
    Expression<String>? localPath,
    Expression<String>? remoteKey,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? sizeBytes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (garmentId != null) 'garment_id': garmentId,
      if (variant != null) 'variant': variant,
      if (localPath != null) 'local_path': localPath,
      if (remoteKey != null) 'remote_key': remoteKey,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GarmentImagesCompanion copyWith({
    Value<String>? id,
    Value<String>? garmentId,
    Value<PhotoVariant>? variant,
    Value<String>? localPath,
    Value<String?>? remoteKey,
    Value<int>? width,
    Value<int>? height,
    Value<int>? sizeBytes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return GarmentImagesCompanion(
      id: id ?? this.id,
      garmentId: garmentId ?? this.garmentId,
      variant: variant ?? this.variant,
      localPath: localPath ?? this.localPath,
      remoteKey: remoteKey ?? this.remoteKey,
      width: width ?? this.width,
      height: height ?? this.height,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (variant.present) {
      map['variant'] = Variable<String>(
        $GarmentImagesTable.$convertervariant.toSql(variant.value),
      );
    }
    if (localPath.present) {
      map['local_path'] = Variable<String>(localPath.value);
    }
    if (remoteKey.present) {
      map['remote_key'] = Variable<String>(remoteKey.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GarmentImagesCompanion(')
          ..write('id: $id, ')
          ..write('garmentId: $garmentId, ')
          ..write('variant: $variant, ')
          ..write('localPath: $localPath, ')
          ..write('remoteKey: $remoteKey, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitsTable extends Outfits with TableInfo<$OutfitsTable, OutfitRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Occasion, String> occasion =
      GeneratedColumn<String>(
        'occasion',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Occasion>($OutfitsTable.$converteroccasion);
  @override
  late final GeneratedColumnWithTypeConverter<OutfitOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OutfitOrigin>($OutfitsTable.$converterorigin);
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<int> rating = GeneratedColumn<int>(
    'rating',
    aliasedName,
    false,
    check: () => ComparableExpr(rating).isBetweenValues(0, 5),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isDemoMeta = const VerificationMeta('isDemo');
  @override
  late final GeneratedColumn<bool> isDemo = GeneratedColumn<bool>(
    'is_demo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_demo" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    occasion,
    origin,
    favorite,
    rating,
    isDemo,
    createdAt,
    updatedAt,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    }
    if (data.containsKey('is_demo')) {
      context.handle(
        _isDemoMeta,
        isDemo.isAcceptableOrUnknown(data['is_demo']!, _isDemoMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutfitRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      occasion: $OutfitsTable.$converteroccasion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}occasion'],
        )!,
      ),
      origin: $OutfitsTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating'],
      )!,
      isDemo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_demo'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
    );
  }

  @override
  $OutfitsTable createAlias(String alias) {
    return $OutfitsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Occasion, String, String> $converteroccasion =
      const EnumNameConverter<Occasion>(Occasion.values);
  static JsonTypeConverter2<OutfitOrigin, String, String> $converterorigin =
      const EnumNameConverter<OutfitOrigin>(OutfitOrigin.values);
}

class OutfitRow extends DataClass implements Insertable<OutfitRow> {
  final String id;
  final String? userId;
  final String name;
  final Occasion occasion;
  final OutfitOrigin origin;
  final bool favorite;
  final int rating;
  final bool isDemo;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  const OutfitRow({
    required this.id,
    this.userId,
    required this.name,
    required this.occasion,
    required this.origin,
    required this.favorite,
    required this.rating,
    required this.isDemo,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['name'] = Variable<String>(name);
    {
      map['occasion'] = Variable<String>(
        $OutfitsTable.$converteroccasion.toSql(occasion),
      );
    }
    {
      map['origin'] = Variable<String>(
        $OutfitsTable.$converterorigin.toSql(origin),
      );
    }
    map['favorite'] = Variable<bool>(favorite);
    map['rating'] = Variable<int>(rating);
    map['is_demo'] = Variable<bool>(isDemo);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    return map;
  }

  OutfitsCompanion toCompanion(bool nullToAbsent) {
    return OutfitsCompanion(
      id: Value(id),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      name: Value(name),
      occasion: Value(occasion),
      origin: Value(origin),
      favorite: Value(favorite),
      rating: Value(rating),
      isDemo: Value(isDemo),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
    );
  }

  factory OutfitRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitRow(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String?>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      occasion: $OutfitsTable.$converteroccasion.fromJson(
        serializer.fromJson<String>(json['occasion']),
      ),
      origin: $OutfitsTable.$converterorigin.fromJson(
        serializer.fromJson<String>(json['origin']),
      ),
      favorite: serializer.fromJson<bool>(json['favorite']),
      rating: serializer.fromJson<int>(json['rating']),
      isDemo: serializer.fromJson<bool>(json['isDemo']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String?>(userId),
      'name': serializer.toJson<String>(name),
      'occasion': serializer.toJson<String>(
        $OutfitsTable.$converteroccasion.toJson(occasion),
      ),
      'origin': serializer.toJson<String>(
        $OutfitsTable.$converterorigin.toJson(origin),
      ),
      'favorite': serializer.toJson<bool>(favorite),
      'rating': serializer.toJson<int>(rating),
      'isDemo': serializer.toJson<bool>(isDemo),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
    };
  }

  OutfitRow copyWith({
    String? id,
    Value<String?> userId = const Value.absent(),
    String? name,
    Occasion? occasion,
    OutfitOrigin? origin,
    bool? favorite,
    int? rating,
    bool? isDemo,
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
  }) => OutfitRow(
    id: id ?? this.id,
    userId: userId.present ? userId.value : this.userId,
    name: name ?? this.name,
    occasion: occasion ?? this.occasion,
    origin: origin ?? this.origin,
    favorite: favorite ?? this.favorite,
    rating: rating ?? this.rating,
    isDemo: isDemo ?? this.isDemo,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
  );
  OutfitRow copyWithCompanion(OutfitsCompanion data) {
    return OutfitRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
      origin: data.origin.present ? data.origin.value : this.origin,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      rating: data.rating.present ? data.rating.value : this.rating,
      isDemo: data.isDemo.present ? data.isDemo.value : this.isDemo,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('occasion: $occasion, ')
          ..write('origin: $origin, ')
          ..write('favorite: $favorite, ')
          ..write('rating: $rating, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    occasion,
    origin,
    favorite,
    rating,
    isDemo,
    createdAt,
    updatedAt,
    deletedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.occasion == this.occasion &&
          other.origin == this.origin &&
          other.favorite == this.favorite &&
          other.rating == this.rating &&
          other.isDemo == this.isDemo &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt);
}

class OutfitsCompanion extends UpdateCompanion<OutfitRow> {
  final Value<String> id;
  final Value<String?> userId;
  final Value<String> name;
  final Value<Occasion> occasion;
  final Value<OutfitOrigin> origin;
  final Value<bool> favorite;
  final Value<int> rating;
  final Value<bool> isDemo;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<int> rowid;
  const OutfitsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.occasion = const Value.absent(),
    this.origin = const Value.absent(),
    this.favorite = const Value.absent(),
    this.rating = const Value.absent(),
    this.isDemo = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitsCompanion.insert({
    required String id,
    this.userId = const Value.absent(),
    required String name,
    required Occasion occasion,
    required OutfitOrigin origin,
    this.favorite = const Value.absent(),
    this.rating = const Value.absent(),
    this.isDemo = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       occasion = Value(occasion),
       origin = Value(origin),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<OutfitRow> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? occasion,
    Expression<String>? origin,
    Expression<bool>? favorite,
    Expression<int>? rating,
    Expression<bool>? isDemo,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (occasion != null) 'occasion': occasion,
      if (origin != null) 'origin': origin,
      if (favorite != null) 'favorite': favorite,
      if (rating != null) 'rating': rating,
      if (isDemo != null) 'is_demo': isDemo,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitsCompanion copyWith({
    Value<String>? id,
    Value<String?>? userId,
    Value<String>? name,
    Value<Occasion>? occasion,
    Value<OutfitOrigin>? origin,
    Value<bool>? favorite,
    Value<int>? rating,
    Value<bool>? isDemo,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<int>? rowid,
  }) {
    return OutfitsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      occasion: occasion ?? this.occasion,
      origin: origin ?? this.origin,
      favorite: favorite ?? this.favorite,
      rating: rating ?? this.rating,
      isDemo: isDemo ?? this.isDemo,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(
        $OutfitsTable.$converteroccasion.toSql(occasion.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $OutfitsTable.$converterorigin.toSql(origin.value),
      );
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (rating.present) {
      map['rating'] = Variable<int>(rating.value);
    }
    if (isDemo.present) {
      map['is_demo'] = Variable<bool>(isDemo.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('occasion: $occasion, ')
          ..write('origin: $origin, ')
          ..write('favorite: $favorite, ')
          ..write('rating: $rating, ')
          ..write('isDemo: $isDemo, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitItemsTable extends OutfitItems
    with TableInfo<$OutfitItemsTable, OutfitItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [outfitId, garmentId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {outfitId, garmentId};
  @override
  OutfitItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitItemRow(
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $OutfitItemsTable createAlias(String alias) {
    return $OutfitItemsTable(attachedDatabase, alias);
  }
}

class OutfitItemRow extends DataClass implements Insertable<OutfitItemRow> {
  final String outfitId;
  final String garmentId;
  final int position;
  const OutfitItemRow({
    required this.outfitId,
    required this.garmentId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['outfit_id'] = Variable<String>(outfitId);
    map['garment_id'] = Variable<String>(garmentId);
    map['position'] = Variable<int>(position);
    return map;
  }

  OutfitItemsCompanion toCompanion(bool nullToAbsent) {
    return OutfitItemsCompanion(
      outfitId: Value(outfitId),
      garmentId: Value(garmentId),
      position: Value(position),
    );
  }

  factory OutfitItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitItemRow(
      outfitId: serializer.fromJson<String>(json['outfitId']),
      garmentId: serializer.fromJson<String>(json['garmentId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'outfitId': serializer.toJson<String>(outfitId),
      'garmentId': serializer.toJson<String>(garmentId),
      'position': serializer.toJson<int>(position),
    };
  }

  OutfitItemRow copyWith({
    String? outfitId,
    String? garmentId,
    int? position,
  }) => OutfitItemRow(
    outfitId: outfitId ?? this.outfitId,
    garmentId: garmentId ?? this.garmentId,
    position: position ?? this.position,
  );
  OutfitItemRow copyWithCompanion(OutfitItemsCompanion data) {
    return OutfitItemRow(
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemRow(')
          ..write('outfitId: $outfitId, ')
          ..write('garmentId: $garmentId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(outfitId, garmentId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitItemRow &&
          other.outfitId == this.outfitId &&
          other.garmentId == this.garmentId &&
          other.position == this.position);
}

class OutfitItemsCompanion extends UpdateCompanion<OutfitItemRow> {
  final Value<String> outfitId;
  final Value<String> garmentId;
  final Value<int> position;
  final Value<int> rowid;
  const OutfitItemsCompanion({
    this.outfitId = const Value.absent(),
    this.garmentId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitItemsCompanion.insert({
    required String outfitId,
    required String garmentId,
    required int position,
    this.rowid = const Value.absent(),
  }) : outfitId = Value(outfitId),
       garmentId = Value(garmentId),
       position = Value(position);
  static Insertable<OutfitItemRow> custom({
    Expression<String>? outfitId,
    Expression<String>? garmentId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (outfitId != null) 'outfit_id': outfitId,
      if (garmentId != null) 'garment_id': garmentId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitItemsCompanion copyWith({
    Value<String>? outfitId,
    Value<String>? garmentId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return OutfitItemsCompanion(
      outfitId: outfitId ?? this.outfitId,
      garmentId: garmentId ?? this.garmentId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemsCompanion(')
          ..write('outfitId: $outfitId, ')
          ..write('garmentId: $garmentId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitWearsTable extends OutfitWears
    with TableInfo<$OutfitWearsTable, OutfitWearRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitWearsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _wornOnMeta = const VerificationMeta('wornOn');
  @override
  late final GeneratedColumn<String> wornOn = GeneratedColumn<String>(
    'worn_on',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, outfitId, wornOn, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_wears';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitWearRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('worn_on')) {
      context.handle(
        _wornOnMeta,
        wornOn.isAcceptableOrUnknown(data['worn_on']!, _wornOnMeta),
      );
    } else if (isInserting) {
      context.missing(_wornOnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {outfitId, wornOn},
  ];
  @override
  OutfitWearRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitWearRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      wornOn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}worn_on'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutfitWearsTable createAlias(String alias) {
    return $OutfitWearsTable(attachedDatabase, alias);
  }
}

class OutfitWearRow extends DataClass implements Insertable<OutfitWearRow> {
  final String id;
  final String outfitId;

  /// Día local en formato `YYYY-MM-DD`.
  final String wornOn;
  final DateTime createdAt;
  const OutfitWearRow({
    required this.id,
    required this.outfitId,
    required this.wornOn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['outfit_id'] = Variable<String>(outfitId);
    map['worn_on'] = Variable<String>(wornOn);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutfitWearsCompanion toCompanion(bool nullToAbsent) {
    return OutfitWearsCompanion(
      id: Value(id),
      outfitId: Value(outfitId),
      wornOn: Value(wornOn),
      createdAt: Value(createdAt),
    );
  }

  factory OutfitWearRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitWearRow(
      id: serializer.fromJson<String>(json['id']),
      outfitId: serializer.fromJson<String>(json['outfitId']),
      wornOn: serializer.fromJson<String>(json['wornOn']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'outfitId': serializer.toJson<String>(outfitId),
      'wornOn': serializer.toJson<String>(wornOn),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutfitWearRow copyWith({
    String? id,
    String? outfitId,
    String? wornOn,
    DateTime? createdAt,
  }) => OutfitWearRow(
    id: id ?? this.id,
    outfitId: outfitId ?? this.outfitId,
    wornOn: wornOn ?? this.wornOn,
    createdAt: createdAt ?? this.createdAt,
  );
  OutfitWearRow copyWithCompanion(OutfitWearsCompanion data) {
    return OutfitWearRow(
      id: data.id.present ? data.id.value : this.id,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      wornOn: data.wornOn.present ? data.wornOn.value : this.wornOn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitWearRow(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('wornOn: $wornOn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, outfitId, wornOn, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitWearRow &&
          other.id == this.id &&
          other.outfitId == this.outfitId &&
          other.wornOn == this.wornOn &&
          other.createdAt == this.createdAt);
}

class OutfitWearsCompanion extends UpdateCompanion<OutfitWearRow> {
  final Value<String> id;
  final Value<String> outfitId;
  final Value<String> wornOn;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutfitWearsCompanion({
    this.id = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.wornOn = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitWearsCompanion.insert({
    required String id,
    required String outfitId,
    required String wornOn,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       outfitId = Value(outfitId),
       wornOn = Value(wornOn),
       createdAt = Value(createdAt);
  static Insertable<OutfitWearRow> custom({
    Expression<String>? id,
    Expression<String>? outfitId,
    Expression<String>? wornOn,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outfitId != null) 'outfit_id': outfitId,
      if (wornOn != null) 'worn_on': wornOn,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitWearsCompanion copyWith({
    Value<String>? id,
    Value<String>? outfitId,
    Value<String>? wornOn,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return OutfitWearsCompanion(
      id: id ?? this.id,
      outfitId: outfitId ?? this.outfitId,
      wornOn: wornOn ?? this.wornOn,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (wornOn.present) {
      map['worn_on'] = Variable<String>(wornOn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitWearsCompanion(')
          ..write('id: $id, ')
          ..write('outfitId: $outfitId, ')
          ..write('wornOn: $wornOn, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitWearItemsTable extends OutfitWearItems
    with TableInfo<$OutfitWearItemsTable, OutfitWearItemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitWearItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _wearIdMeta = const VerificationMeta('wearId');
  @override
  late final GeneratedColumn<String> wearId = GeneratedColumn<String>(
    'wear_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfit_wears (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _garmentIdMeta = const VerificationMeta(
    'garmentId',
  );
  @override
  late final GeneratedColumn<String> garmentId = GeneratedColumn<String>(
    'garment_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES garments (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [wearId, garmentId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_wear_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitWearItemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('wear_id')) {
      context.handle(
        _wearIdMeta,
        wearId.isAcceptableOrUnknown(data['wear_id']!, _wearIdMeta),
      );
    } else if (isInserting) {
      context.missing(_wearIdMeta);
    }
    if (data.containsKey('garment_id')) {
      context.handle(
        _garmentIdMeta,
        garmentId.isAcceptableOrUnknown(data['garment_id']!, _garmentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_garmentIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {wearId, garmentId};
  @override
  OutfitWearItemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitWearItemRow(
      wearId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wear_id'],
      )!,
      garmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}garment_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $OutfitWearItemsTable createAlias(String alias) {
    return $OutfitWearItemsTable(attachedDatabase, alias);
  }
}

class OutfitWearItemRow extends DataClass
    implements Insertable<OutfitWearItemRow> {
  final String wearId;
  final String garmentId;
  final int position;
  const OutfitWearItemRow({
    required this.wearId,
    required this.garmentId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['wear_id'] = Variable<String>(wearId);
    map['garment_id'] = Variable<String>(garmentId);
    map['position'] = Variable<int>(position);
    return map;
  }

  OutfitWearItemsCompanion toCompanion(bool nullToAbsent) {
    return OutfitWearItemsCompanion(
      wearId: Value(wearId),
      garmentId: Value(garmentId),
      position: Value(position),
    );
  }

  factory OutfitWearItemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitWearItemRow(
      wearId: serializer.fromJson<String>(json['wearId']),
      garmentId: serializer.fromJson<String>(json['garmentId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'wearId': serializer.toJson<String>(wearId),
      'garmentId': serializer.toJson<String>(garmentId),
      'position': serializer.toJson<int>(position),
    };
  }

  OutfitWearItemRow copyWith({
    String? wearId,
    String? garmentId,
    int? position,
  }) => OutfitWearItemRow(
    wearId: wearId ?? this.wearId,
    garmentId: garmentId ?? this.garmentId,
    position: position ?? this.position,
  );
  OutfitWearItemRow copyWithCompanion(OutfitWearItemsCompanion data) {
    return OutfitWearItemRow(
      wearId: data.wearId.present ? data.wearId.value : this.wearId,
      garmentId: data.garmentId.present ? data.garmentId.value : this.garmentId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitWearItemRow(')
          ..write('wearId: $wearId, ')
          ..write('garmentId: $garmentId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wearId, garmentId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitWearItemRow &&
          other.wearId == this.wearId &&
          other.garmentId == this.garmentId &&
          other.position == this.position);
}

class OutfitWearItemsCompanion extends UpdateCompanion<OutfitWearItemRow> {
  final Value<String> wearId;
  final Value<String> garmentId;
  final Value<int> position;
  final Value<int> rowid;
  const OutfitWearItemsCompanion({
    this.wearId = const Value.absent(),
    this.garmentId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitWearItemsCompanion.insert({
    required String wearId,
    required String garmentId,
    required int position,
    this.rowid = const Value.absent(),
  }) : wearId = Value(wearId),
       garmentId = Value(garmentId),
       position = Value(position);
  static Insertable<OutfitWearItemRow> custom({
    Expression<String>? wearId,
    Expression<String>? garmentId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (wearId != null) 'wear_id': wearId,
      if (garmentId != null) 'garment_id': garmentId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitWearItemsCompanion copyWith({
    Value<String>? wearId,
    Value<String>? garmentId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return OutfitWearItemsCompanion(
      wearId: wearId ?? this.wearId,
      garmentId: garmentId ?? this.garmentId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (wearId.present) {
      map['wear_id'] = Variable<String>(wearId.value);
    }
    if (garmentId.present) {
      map['garment_id'] = Variable<String>(garmentId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitWearItemsCompanion(')
          ..write('wearId: $wearId, ')
          ..write('garmentId: $garmentId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitPlansTable extends OutfitPlans
    with TableInfo<$OutfitPlansTable, OutfitPlanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _plannedForMeta = const VerificationMeta(
    'plannedFor',
  );
  @override
  late final GeneratedColumn<String> plannedFor = GeneratedColumn<String>(
    'planned_for',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outfitIdMeta = const VerificationMeta(
    'outfitId',
  );
  @override
  late final GeneratedColumn<String> outfitId = GeneratedColumn<String>(
    'outfit_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfits (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [plannedFor, outfitId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitPlanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('planned_for')) {
      context.handle(
        _plannedForMeta,
        plannedFor.isAcceptableOrUnknown(data['planned_for']!, _plannedForMeta),
      );
    } else if (isInserting) {
      context.missing(_plannedForMeta);
    }
    if (data.containsKey('outfit_id')) {
      context.handle(
        _outfitIdMeta,
        outfitId.isAcceptableOrUnknown(data['outfit_id']!, _outfitIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outfitIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {plannedFor};
  @override
  OutfitPlanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitPlanRow(
      plannedFor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}planned_for'],
      )!,
      outfitId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outfit_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $OutfitPlansTable createAlias(String alias) {
    return $OutfitPlansTable(attachedDatabase, alias);
  }
}

class OutfitPlanRow extends DataClass implements Insertable<OutfitPlanRow> {
  /// Día local en formato `YYYY-MM-DD`.
  final String plannedFor;
  final String outfitId;
  final DateTime createdAt;
  const OutfitPlanRow({
    required this.plannedFor,
    required this.outfitId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['planned_for'] = Variable<String>(plannedFor);
    map['outfit_id'] = Variable<String>(outfitId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  OutfitPlansCompanion toCompanion(bool nullToAbsent) {
    return OutfitPlansCompanion(
      plannedFor: Value(plannedFor),
      outfitId: Value(outfitId),
      createdAt: Value(createdAt),
    );
  }

  factory OutfitPlanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitPlanRow(
      plannedFor: serializer.fromJson<String>(json['plannedFor']),
      outfitId: serializer.fromJson<String>(json['outfitId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'plannedFor': serializer.toJson<String>(plannedFor),
      'outfitId': serializer.toJson<String>(outfitId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  OutfitPlanRow copyWith({
    String? plannedFor,
    String? outfitId,
    DateTime? createdAt,
  }) => OutfitPlanRow(
    plannedFor: plannedFor ?? this.plannedFor,
    outfitId: outfitId ?? this.outfitId,
    createdAt: createdAt ?? this.createdAt,
  );
  OutfitPlanRow copyWithCompanion(OutfitPlansCompanion data) {
    return OutfitPlanRow(
      plannedFor: data.plannedFor.present
          ? data.plannedFor.value
          : this.plannedFor,
      outfitId: data.outfitId.present ? data.outfitId.value : this.outfitId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitPlanRow(')
          ..write('plannedFor: $plannedFor, ')
          ..write('outfitId: $outfitId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(plannedFor, outfitId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitPlanRow &&
          other.plannedFor == this.plannedFor &&
          other.outfitId == this.outfitId &&
          other.createdAt == this.createdAt);
}

class OutfitPlansCompanion extends UpdateCompanion<OutfitPlanRow> {
  final Value<String> plannedFor;
  final Value<String> outfitId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const OutfitPlansCompanion({
    this.plannedFor = const Value.absent(),
    this.outfitId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitPlansCompanion.insert({
    required String plannedFor,
    required String outfitId,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : plannedFor = Value(plannedFor),
       outfitId = Value(outfitId),
       createdAt = Value(createdAt);
  static Insertable<OutfitPlanRow> custom({
    Expression<String>? plannedFor,
    Expression<String>? outfitId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (plannedFor != null) 'planned_for': plannedFor,
      if (outfitId != null) 'outfit_id': outfitId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitPlansCompanion copyWith({
    Value<String>? plannedFor,
    Value<String>? outfitId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return OutfitPlansCompanion(
      plannedFor: plannedFor ?? this.plannedFor,
      outfitId: outfitId ?? this.outfitId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (plannedFor.present) {
      map['planned_for'] = Variable<String>(plannedFor.value);
    }
    if (outfitId.present) {
      map['outfit_id'] = Variable<String>(outfitId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitPlansCompanion(')
          ..write('plannedFor: $plannedFor, ')
          ..write('outfitId: $outfitId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutfitFeedbacksTable extends OutfitFeedbacks
    with TableInfo<$OutfitFeedbacksTable, OutfitFeedbackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitFeedbacksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _comboKeyMeta = const VerificationMeta(
    'comboKey',
  );
  @override
  late final GeneratedColumn<String> comboKey = GeneratedColumn<String>(
    'combo_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [comboKey, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_feedbacks';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutfitFeedbackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('combo_key')) {
      context.handle(
        _comboKeyMeta,
        comboKey.isAcceptableOrUnknown(data['combo_key']!, _comboKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_comboKeyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {comboKey};
  @override
  OutfitFeedbackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutfitFeedbackRow(
      comboKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}combo_key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $OutfitFeedbacksTable createAlias(String alias) {
    return $OutfitFeedbacksTable(attachedDatabase, alias);
  }
}

class OutfitFeedbackRow extends DataClass
    implements Insertable<OutfitFeedbackRow> {
  /// Ids de las prendas ordenados y separados por comas.
  final String comboKey;

  /// 1 = me gusta, -1 = no me gusta.
  final int value;
  final DateTime updatedAt;
  const OutfitFeedbackRow({
    required this.comboKey,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['combo_key'] = Variable<String>(comboKey);
    map['value'] = Variable<int>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  OutfitFeedbacksCompanion toCompanion(bool nullToAbsent) {
    return OutfitFeedbacksCompanion(
      comboKey: Value(comboKey),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory OutfitFeedbackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutfitFeedbackRow(
      comboKey: serializer.fromJson<String>(json['comboKey']),
      value: serializer.fromJson<int>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'comboKey': serializer.toJson<String>(comboKey),
      'value': serializer.toJson<int>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  OutfitFeedbackRow copyWith({
    String? comboKey,
    int? value,
    DateTime? updatedAt,
  }) => OutfitFeedbackRow(
    comboKey: comboKey ?? this.comboKey,
    value: value ?? this.value,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  OutfitFeedbackRow copyWithCompanion(OutfitFeedbacksCompanion data) {
    return OutfitFeedbackRow(
      comboKey: data.comboKey.present ? data.comboKey.value : this.comboKey,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutfitFeedbackRow(')
          ..write('comboKey: $comboKey, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(comboKey, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutfitFeedbackRow &&
          other.comboKey == this.comboKey &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class OutfitFeedbacksCompanion extends UpdateCompanion<OutfitFeedbackRow> {
  final Value<String> comboKey;
  final Value<int> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const OutfitFeedbacksCompanion({
    this.comboKey = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutfitFeedbacksCompanion.insert({
    required String comboKey,
    required int value,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : comboKey = Value(comboKey),
       value = Value(value),
       updatedAt = Value(updatedAt);
  static Insertable<OutfitFeedbackRow> custom({
    Expression<String>? comboKey,
    Expression<int>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (comboKey != null) 'combo_key': comboKey,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutfitFeedbacksCompanion copyWith({
    Value<String>? comboKey,
    Value<int>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return OutfitFeedbacksCompanion(
      comboKey: comboKey ?? this.comboKey,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (comboKey.present) {
      map['combo_key'] = Variable<String>(comboKey.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitFeedbacksCompanion(')
          ..write('comboKey: $comboKey, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AnnieDatabase extends GeneratedDatabase {
  _$AnnieDatabase(QueryExecutor e) : super(e);
  $AnnieDatabaseManager get managers => $AnnieDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $ProfileStylesTable profileStyles = $ProfileStylesTable(this);
  late final $ProfileColorsTable profileColors = $ProfileColorsTable(this);
  late final $GarmentsTable garments = $GarmentsTable(this);
  late final $GarmentColorsTable garmentColors = $GarmentColorsTable(this);
  late final $GarmentSeasonsTable garmentSeasons = $GarmentSeasonsTable(this);
  late final $GarmentOccasionsTable garmentOccasions = $GarmentOccasionsTable(
    this,
  );
  late final $GarmentImagesTable garmentImages = $GarmentImagesTable(this);
  late final $OutfitsTable outfits = $OutfitsTable(this);
  late final $OutfitItemsTable outfitItems = $OutfitItemsTable(this);
  late final $OutfitWearsTable outfitWears = $OutfitWearsTable(this);
  late final $OutfitWearItemsTable outfitWearItems = $OutfitWearItemsTable(
    this,
  );
  late final $OutfitPlansTable outfitPlans = $OutfitPlansTable(this);
  late final $OutfitFeedbacksTable outfitFeedbacks = $OutfitFeedbacksTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index garmentsCategoryIdx = Index(
    'garments_category_idx',
    'CREATE INDEX garments_category_idx ON garments (category)',
  );
  late final Index garmentsDeletedIdx = Index(
    'garments_deleted_idx',
    'CREATE INDEX garments_deleted_idx ON garments (deleted_at)',
  );
  late final Index outfitItemsGarmentIdx = Index(
    'outfit_items_garment_idx',
    'CREATE INDEX outfit_items_garment_idx ON outfit_items (garment_id)',
  );
  late final Index outfitWearsDayIdx = Index(
    'outfit_wears_day_idx',
    'CREATE INDEX outfit_wears_day_idx ON outfit_wears (worn_on)',
  );
  late final Index outfitWearItemsGarmentIdx = Index(
    'outfit_wear_items_garment_idx',
    'CREATE INDEX outfit_wear_items_garment_idx ON outfit_wear_items (garment_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    profileStyles,
    profileColors,
    garments,
    garmentColors,
    garmentSeasons,
    garmentOccasions,
    garmentImages,
    outfits,
    outfitItems,
    outfitWears,
    outfitWearItems,
    outfitPlans,
    outfitFeedbacks,
    appSettings,
    garmentsCategoryIdx,
    garmentsDeletedIdx,
    outfitItemsGarmentIdx,
    outfitWearsDayIdx,
    outfitWearItemsGarmentIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('profile_styles', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'profiles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('profile_colors', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'garments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('garment_colors', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'garments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('garment_seasons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'garments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('garment_occasions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'garments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('garment_images', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'garments',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_wears', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfit_wears',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_wear_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'outfits',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('outfit_plans', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  Value<String?> userId,
  required String name,
  required String email,
  required DateTime memberSince,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> name,
  Value<String> email,
  Value<DateTime> memberSince,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AnnieDatabase, $ProfilesTable, ProfileRow> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProfileStylesTable, List<ProfileStyleRow>>
  _profileStylesRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.profileStyles,
    aliasName: 'profiles__id__profile_styles__profile_id',
  );

  $$ProfileStylesTableProcessedTableManager get profileStylesRefs {
    final manager = $$ProfileStylesTableTableManager(
      $_db,
      $_db.profileStyles,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_profileStylesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProfileColorsTable, List<ProfileColorRow>>
  _profileColorsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.profileColors,
    aliasName: 'profiles__id__profile_colors__profile_id',
  );

  $$ProfileColorsTableProcessedTableManager get profileColorsRefs {
    final manager = $$ProfileColorsTableTableManager(
      $_db,
      $_db.profileColors,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_profileColorsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AnnieDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get memberSince => $composableBuilder(
    column: $table.memberSince,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> profileStylesRefs(
    Expression<bool> Function($$ProfileStylesTableFilterComposer f) f,
  ) {
    final $$ProfileStylesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileStyles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfileStylesTableFilterComposer(
            $db: $db,
            $table: $db.profileStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> profileColorsRefs(
    Expression<bool> Function($$ProfileColorsTableFilterComposer f) f,
  ) {
    final $$ProfileColorsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileColors,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfileColorsTableFilterComposer(
            $db: $db,
            $table: $db.profileColors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AnnieDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get memberSince => $composableBuilder(
    column: $table.memberSince,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<DateTime> get memberSince => $composableBuilder(
    column: $table.memberSince,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> profileStylesRefs<T extends Object>(
    Expression<T> Function($$ProfileStylesTableAnnotationComposer a) f,
  ) {
    final $$ProfileStylesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileStyles,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfileStylesTableAnnotationComposer(
            $db: $db,
            $table: $db.profileStyles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> profileColorsRefs<T extends Object>(
    Expression<T> Function($$ProfileColorsTableAnnotationComposer a) f,
  ) {
    final $$ProfileColorsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profileColors,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfileColorsTableAnnotationComposer(
            $db: $db,
            $table: $db.profileColors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $ProfilesTable,
          ProfileRow,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (ProfileRow, $$ProfilesTableReferences),
          ProfileRow,
          PrefetchHooks Function({
            bool profileStylesRefs,
            bool profileColorsRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AnnieDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<DateTime> memberSince = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                userId: userId,
                name: name,
                email: email,
                memberSince: memberSince,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                required String email,
                required DateTime memberSince,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                email: email,
                memberSince: memberSince,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, ProfileRow>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileStylesRefs = false, profileColorsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (profileStylesRefs) db.profileStyles,
                    if (profileColorsRefs) db.profileColors,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (profileStylesRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          ProfileStyleRow,
                          $ProfileStylesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._profileStylesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).profileStylesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (profileColorsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProfileRow,
                          $ProfilesTable,
                          ProfileColorRow,
                          $ProfileColorsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._profileColorsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).profileColorsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $ProfilesTable,
      ProfileRow,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (ProfileRow, $$ProfilesTableReferences),
      ProfileRow,
      PrefetchHooks Function({bool profileStylesRefs, bool profileColorsRefs})
    >;
typedef $$ProfileStylesTableCreateCompanionBuilder =
    ProfileStylesCompanion Function({
      required String profileId,
      required StylePreference style,
      Value<int> rowid,
    });
typedef $$ProfileStylesTableUpdateCompanionBuilder =
    ProfileStylesCompanion Function({
      Value<String> profileId,
      Value<StylePreference> style,
      Value<int> rowid,
    });

final class $$ProfileStylesTableReferences
    extends
        BaseReferences<_$AnnieDatabase, $ProfileStylesTable, ProfileStyleRow> {
  $$ProfileStylesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AnnieDatabase db) =>
      db.profiles.createAlias('profile_styles__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProfileStylesTableFilterComposer
    extends Composer<_$AnnieDatabase, $ProfileStylesTable> {
  $$ProfileStylesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<StylePreference, StylePreference, String>
  get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileStylesTableOrderingComposer
    extends Composer<_$AnnieDatabase, $ProfileStylesTable> {
  $$ProfileStylesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileStylesTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $ProfileStylesTable> {
  $$ProfileStylesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<StylePreference, String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileStylesTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $ProfileStylesTable,
          ProfileStyleRow,
          $$ProfileStylesTableFilterComposer,
          $$ProfileStylesTableOrderingComposer,
          $$ProfileStylesTableAnnotationComposer,
          $$ProfileStylesTableCreateCompanionBuilder,
          $$ProfileStylesTableUpdateCompanionBuilder,
          (ProfileStyleRow, $$ProfileStylesTableReferences),
          ProfileStyleRow,
          PrefetchHooks Function({bool profileId})
        > {
  $$ProfileStylesTableTableManager(
    _$AnnieDatabase db,
    $ProfileStylesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileStylesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileStylesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileStylesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<StylePreference> style = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfileStylesCompanion(
                profileId: profileId,
                style: style,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required StylePreference style,
                Value<int> rowid = const Value.absent(),
              }) => ProfileStylesCompanion.insert(
                profileId: profileId,
                style: style,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfileStylesTable, ProfileStyleRow>(table),
                  $$ProfileStylesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ProfileStylesTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ProfileStylesTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProfileStylesTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $ProfileStylesTable,
      ProfileStyleRow,
      $$ProfileStylesTableFilterComposer,
      $$ProfileStylesTableOrderingComposer,
      $$ProfileStylesTableAnnotationComposer,
      $$ProfileStylesTableCreateCompanionBuilder,
      $$ProfileStylesTableUpdateCompanionBuilder,
      (ProfileStyleRow, $$ProfileStylesTableReferences),
      ProfileStyleRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$ProfileColorsTableCreateCompanionBuilder =
    ProfileColorsCompanion Function({
      required String profileId,
      required GarmentColor color,
      Value<int> rowid,
    });
typedef $$ProfileColorsTableUpdateCompanionBuilder =
    ProfileColorsCompanion Function({
      Value<String> profileId,
      Value<GarmentColor> color,
      Value<int> rowid,
    });

final class $$ProfileColorsTableReferences
    extends
        BaseReferences<_$AnnieDatabase, $ProfileColorsTable, ProfileColorRow> {
  $$ProfileColorsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AnnieDatabase db) =>
      db.profiles.createAlias('profile_colors__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProfileColorsTableFilterComposer
    extends Composer<_$AnnieDatabase, $ProfileColorsTable> {
  $$ProfileColorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<GarmentColor, GarmentColor, String>
  get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileColorsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $ProfileColorsTable> {
  $$ProfileColorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileColorsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $ProfileColorsTable> {
  $$ProfileColorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<GarmentColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProfileColorsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $ProfileColorsTable,
          ProfileColorRow,
          $$ProfileColorsTableFilterComposer,
          $$ProfileColorsTableOrderingComposer,
          $$ProfileColorsTableAnnotationComposer,
          $$ProfileColorsTableCreateCompanionBuilder,
          $$ProfileColorsTableUpdateCompanionBuilder,
          (ProfileColorRow, $$ProfileColorsTableReferences),
          ProfileColorRow,
          PrefetchHooks Function({bool profileId})
        > {
  $$ProfileColorsTableTableManager(
    _$AnnieDatabase db,
    $ProfileColorsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfileColorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfileColorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfileColorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> profileId = const Value.absent(),
                Value<GarmentColor> color = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfileColorsCompanion(
                profileId: profileId,
                color: color,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String profileId,
                required GarmentColor color,
                Value<int> rowid = const Value.absent(),
              }) => ProfileColorsCompanion.insert(
                profileId: profileId,
                color: color,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfileColorsTable, ProfileColorRow>(table),
                  $$ProfileColorsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ProfileColorsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ProfileColorsTableReferences
                            ._profileIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ProfileColorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $ProfileColorsTable,
      ProfileColorRow,
      $$ProfileColorsTableFilterComposer,
      $$ProfileColorsTableOrderingComposer,
      $$ProfileColorsTableAnnotationComposer,
      $$ProfileColorsTableCreateCompanionBuilder,
      $$ProfileColorsTableUpdateCompanionBuilder,
      (ProfileColorRow, $$ProfileColorsTableReferences),
      ProfileColorRow,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$GarmentsTableCreateCompanionBuilder = GarmentsCompanion Function({
  required String id,
  Value<String?> userId,
  required String name,
  required GarmentCategory category,
  required GarmentType type,
  Value<String> notes,
  Value<bool> favorite,
  Value<GarmentStatus> status,
  Value<bool> isDemo,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$GarmentsTableUpdateCompanionBuilder = GarmentsCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> name,
  Value<GarmentCategory> category,
  Value<GarmentType> type,
  Value<String> notes,
  Value<bool> favorite,
  Value<GarmentStatus> status,
  Value<bool> isDemo,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$GarmentsTableReferences
    extends BaseReferences<_$AnnieDatabase, $GarmentsTable, GarmentRow> {
  $$GarmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$GarmentColorsTable, List<GarmentColorRow>>
  _garmentColorsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.garmentColors,
    aliasName: 'garments__id__garment_colors__garment_id',
  );

  $$GarmentColorsTableProcessedTableManager get garmentColorsRefs {
    final manager = $$GarmentColorsTableTableManager(
      $_db,
      $_db.garmentColors,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_garmentColorsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GarmentSeasonsTable, List<GarmentSeasonRow>>
  _garmentSeasonsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.garmentSeasons,
    aliasName: 'garments__id__garment_seasons__garment_id',
  );

  $$GarmentSeasonsTableProcessedTableManager get garmentSeasonsRefs {
    final manager = $$GarmentSeasonsTableTableManager(
      $_db,
      $_db.garmentSeasons,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_garmentSeasonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GarmentOccasionsTable, List<GarmentOccasionRow>>
  _garmentOccasionsRefsTable(_$AnnieDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.garmentOccasions,
        aliasName: 'garments__id__garment_occasions__garment_id',
      );

  $$GarmentOccasionsTableProcessedTableManager get garmentOccasionsRefs {
    final manager = $$GarmentOccasionsTableTableManager(
      $_db,
      $_db.garmentOccasions,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _garmentOccasionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GarmentImagesTable, List<GarmentImageRow>>
  _garmentImagesRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.garmentImages,
    aliasName: 'garments__id__garment_images__garment_id',
  );

  $$GarmentImagesTableProcessedTableManager get garmentImagesRefs {
    final manager = $$GarmentImagesTableTableManager(
      $_db,
      $_db.garmentImages,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_garmentImagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutfitItemsTable, List<OutfitItemRow>>
  _outfitItemsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'garments__id__outfit_items__garment_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutfitWearItemsTable, List<OutfitWearItemRow>>
  _outfitWearItemsRefsTable(_$AnnieDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.outfitWearItems,
        aliasName: 'garments__id__outfit_wear_items__garment_id',
      );

  $$OutfitWearItemsTableProcessedTableManager get outfitWearItemsRefs {
    final manager = $$OutfitWearItemsTableTableManager(
      $_db,
      $_db.outfitWearItems,
    ).filter((f) => f.garmentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _outfitWearItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GarmentsTableFilterComposer
    extends Composer<_$AnnieDatabase, $GarmentsTable> {
  $$GarmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GarmentCategory, GarmentCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<GarmentType, GarmentType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GarmentStatus, GarmentStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> garmentColorsRefs(
    Expression<bool> Function($$GarmentColorsTableFilterComposer f) f,
  ) {
    final $$GarmentColorsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentColors,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentColorsTableFilterComposer(
            $db: $db,
            $table: $db.garmentColors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> garmentSeasonsRefs(
    Expression<bool> Function($$GarmentSeasonsTableFilterComposer f) f,
  ) {
    final $$GarmentSeasonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentSeasons,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentSeasonsTableFilterComposer(
            $db: $db,
            $table: $db.garmentSeasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> garmentOccasionsRefs(
    Expression<bool> Function($$GarmentOccasionsTableFilterComposer f) f,
  ) {
    final $$GarmentOccasionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentOccasions,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentOccasionsTableFilterComposer(
            $db: $db,
            $table: $db.garmentOccasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> garmentImagesRefs(
    Expression<bool> Function($$GarmentImagesTableFilterComposer f) f,
  ) {
    final $$GarmentImagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentImages,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentImagesTableFilterComposer(
            $db: $db,
            $table: $db.garmentImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitWearItemsRefs(
    Expression<bool> Function($$OutfitWearItemsTableFilterComposer f) f,
  ) {
    final $$OutfitWearItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWearItems,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitWearItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GarmentsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $GarmentsTable> {
  $$GarmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GarmentsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $GarmentsTable> {
  $$GarmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GarmentCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GarmentType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GarmentStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> garmentColorsRefs<T extends Object>(
    Expression<T> Function($$GarmentColorsTableAnnotationComposer a) f,
  ) {
    final $$GarmentColorsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentColors,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentColorsTableAnnotationComposer(
            $db: $db,
            $table: $db.garmentColors,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> garmentSeasonsRefs<T extends Object>(
    Expression<T> Function($$GarmentSeasonsTableAnnotationComposer a) f,
  ) {
    final $$GarmentSeasonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentSeasons,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentSeasonsTableAnnotationComposer(
            $db: $db,
            $table: $db.garmentSeasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> garmentOccasionsRefs<T extends Object>(
    Expression<T> Function($$GarmentOccasionsTableAnnotationComposer a) f,
  ) {
    final $$GarmentOccasionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentOccasions,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentOccasionsTableAnnotationComposer(
            $db: $db,
            $table: $db.garmentOccasions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> garmentImagesRefs<T extends Object>(
    Expression<T> Function($$GarmentImagesTableAnnotationComposer a) f,
  ) {
    final $$GarmentImagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.garmentImages,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentImagesTableAnnotationComposer(
            $db: $db,
            $table: $db.garmentImages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitWearItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitWearItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitWearItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWearItems,
      getReferencedColumn: (t) => t.garmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitWearItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GarmentsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $GarmentsTable,
          GarmentRow,
          $$GarmentsTableFilterComposer,
          $$GarmentsTableOrderingComposer,
          $$GarmentsTableAnnotationComposer,
          $$GarmentsTableCreateCompanionBuilder,
          $$GarmentsTableUpdateCompanionBuilder,
          (GarmentRow, $$GarmentsTableReferences),
          GarmentRow,
          PrefetchHooks Function({
            bool garmentColorsRefs,
            bool garmentSeasonsRefs,
            bool garmentOccasionsRefs,
            bool garmentImagesRefs,
            bool outfitItemsRefs,
            bool outfitWearItemsRefs,
          })
        > {
  $$GarmentsTableTableManager(_$AnnieDatabase db, $GarmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<GarmentCategory> category = const Value.absent(),
                Value<GarmentType> type = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<GarmentStatus> status = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentsCompanion(
                id: id,
                userId: userId,
                name: name,
                category: category,
                type: type,
                notes: notes,
                favorite: favorite,
                status: status,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                required GarmentCategory category,
                required GarmentType type,
                Value<String> notes = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<GarmentStatus> status = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                category: category,
                type: type,
                notes: notes,
                favorite: favorite,
                status: status,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentsTable, GarmentRow>(table),
                  $$GarmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                garmentColorsRefs = false,
                garmentSeasonsRefs = false,
                garmentOccasionsRefs = false,
                garmentImagesRefs = false,
                outfitItemsRefs = false,
                outfitWearItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (garmentColorsRefs) db.garmentColors,
                    if (garmentSeasonsRefs) db.garmentSeasons,
                    if (garmentOccasionsRefs) db.garmentOccasions,
                    if (garmentImagesRefs) db.garmentImages,
                    if (outfitItemsRefs) db.outfitItems,
                    if (outfitWearItemsRefs) db.outfitWearItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (garmentColorsRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          GarmentColorRow,
                          $GarmentColorsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._garmentColorsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).garmentColorsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                      if (garmentSeasonsRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          GarmentSeasonRow,
                          $GarmentSeasonsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._garmentSeasonsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).garmentSeasonsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                      if (garmentOccasionsRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          GarmentOccasionRow,
                          $GarmentOccasionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._garmentOccasionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).garmentOccasionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                      if (garmentImagesRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          GarmentImageRow,
                          $GarmentImagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._garmentImagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).garmentImagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                      if (outfitItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          OutfitItemRow,
                          $OutfitItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._outfitItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                      if (outfitWearItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          GarmentRow,
                          $GarmentsTable,
                          OutfitWearItemRow,
                          $OutfitWearItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GarmentsTableReferences
                              ._outfitWearItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GarmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitWearItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'garment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GarmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $GarmentsTable,
      GarmentRow,
      $$GarmentsTableFilterComposer,
      $$GarmentsTableOrderingComposer,
      $$GarmentsTableAnnotationComposer,
      $$GarmentsTableCreateCompanionBuilder,
      $$GarmentsTableUpdateCompanionBuilder,
      (GarmentRow, $$GarmentsTableReferences),
      GarmentRow,
      PrefetchHooks Function({
        bool garmentColorsRefs,
        bool garmentSeasonsRefs,
        bool garmentOccasionsRefs,
        bool garmentImagesRefs,
        bool outfitItemsRefs,
        bool outfitWearItemsRefs,
      })
    >;
typedef $$GarmentColorsTableCreateCompanionBuilder =
    GarmentColorsCompanion Function({
      required String garmentId,
      required GarmentColor color,
      required int position,
      Value<int> rowid,
    });
typedef $$GarmentColorsTableUpdateCompanionBuilder =
    GarmentColorsCompanion Function({
      Value<String> garmentId,
      Value<GarmentColor> color,
      Value<int> position,
      Value<int> rowid,
    });

final class $$GarmentColorsTableReferences
    extends
        BaseReferences<_$AnnieDatabase, $GarmentColorsTable, GarmentColorRow> {
  $$GarmentColorsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('garment_colors__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GarmentColorsTableFilterComposer
    extends Composer<_$AnnieDatabase, $GarmentColorsTable> {
  $$GarmentColorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<GarmentColor, GarmentColor, String>
  get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentColorsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $GarmentColorsTable> {
  $$GarmentColorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentColorsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $GarmentColorsTable> {
  $$GarmentColorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<GarmentColor, String> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentColorsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $GarmentColorsTable,
          GarmentColorRow,
          $$GarmentColorsTableFilterComposer,
          $$GarmentColorsTableOrderingComposer,
          $$GarmentColorsTableAnnotationComposer,
          $$GarmentColorsTableCreateCompanionBuilder,
          $$GarmentColorsTableUpdateCompanionBuilder,
          (GarmentColorRow, $$GarmentColorsTableReferences),
          GarmentColorRow,
          PrefetchHooks Function({bool garmentId})
        > {
  $$GarmentColorsTableTableManager(
    _$AnnieDatabase db,
    $GarmentColorsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentColorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentColorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentColorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> garmentId = const Value.absent(),
                Value<GarmentColor> color = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentColorsCompanion(
                garmentId: garmentId,
                color: color,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String garmentId,
                required GarmentColor color,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => GarmentColorsCompanion.insert(
                garmentId: garmentId,
                color: color,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentColorsTable, GarmentColorRow>(table),
                  $$GarmentColorsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$GarmentColorsTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$GarmentColorsTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GarmentColorsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $GarmentColorsTable,
      GarmentColorRow,
      $$GarmentColorsTableFilterComposer,
      $$GarmentColorsTableOrderingComposer,
      $$GarmentColorsTableAnnotationComposer,
      $$GarmentColorsTableCreateCompanionBuilder,
      $$GarmentColorsTableUpdateCompanionBuilder,
      (GarmentColorRow, $$GarmentColorsTableReferences),
      GarmentColorRow,
      PrefetchHooks Function({bool garmentId})
    >;
typedef $$GarmentSeasonsTableCreateCompanionBuilder =
    GarmentSeasonsCompanion Function({
      required String garmentId,
      required Season season,
      Value<int> rowid,
    });
typedef $$GarmentSeasonsTableUpdateCompanionBuilder =
    GarmentSeasonsCompanion Function({
      Value<String> garmentId,
      Value<Season> season,
      Value<int> rowid,
    });

final class $$GarmentSeasonsTableReferences
    extends
        BaseReferences<
          _$AnnieDatabase,
          $GarmentSeasonsTable,
          GarmentSeasonRow
        > {
  $$GarmentSeasonsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('garment_seasons__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GarmentSeasonsTableFilterComposer
    extends Composer<_$AnnieDatabase, $GarmentSeasonsTable> {
  $$GarmentSeasonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Season, Season, String> get season =>
      $composableBuilder(
        column: $table.season,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentSeasonsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $GarmentSeasonsTable> {
  $$GarmentSeasonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentSeasonsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $GarmentSeasonsTable> {
  $$GarmentSeasonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Season, String> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentSeasonsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $GarmentSeasonsTable,
          GarmentSeasonRow,
          $$GarmentSeasonsTableFilterComposer,
          $$GarmentSeasonsTableOrderingComposer,
          $$GarmentSeasonsTableAnnotationComposer,
          $$GarmentSeasonsTableCreateCompanionBuilder,
          $$GarmentSeasonsTableUpdateCompanionBuilder,
          (GarmentSeasonRow, $$GarmentSeasonsTableReferences),
          GarmentSeasonRow,
          PrefetchHooks Function({bool garmentId})
        > {
  $$GarmentSeasonsTableTableManager(
    _$AnnieDatabase db,
    $GarmentSeasonsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentSeasonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentSeasonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentSeasonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> garmentId = const Value.absent(),
                Value<Season> season = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentSeasonsCompanion(
                garmentId: garmentId,
                season: season,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String garmentId,
                required Season season,
                Value<int> rowid = const Value.absent(),
              }) => GarmentSeasonsCompanion.insert(
                garmentId: garmentId,
                season: season,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentSeasonsTable, GarmentSeasonRow>(table),
                  $$GarmentSeasonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$GarmentSeasonsTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$GarmentSeasonsTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GarmentSeasonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $GarmentSeasonsTable,
      GarmentSeasonRow,
      $$GarmentSeasonsTableFilterComposer,
      $$GarmentSeasonsTableOrderingComposer,
      $$GarmentSeasonsTableAnnotationComposer,
      $$GarmentSeasonsTableCreateCompanionBuilder,
      $$GarmentSeasonsTableUpdateCompanionBuilder,
      (GarmentSeasonRow, $$GarmentSeasonsTableReferences),
      GarmentSeasonRow,
      PrefetchHooks Function({bool garmentId})
    >;
typedef $$GarmentOccasionsTableCreateCompanionBuilder =
    GarmentOccasionsCompanion Function({
      required String garmentId,
      required Occasion occasion,
      Value<int> rowid,
    });
typedef $$GarmentOccasionsTableUpdateCompanionBuilder =
    GarmentOccasionsCompanion Function({
      Value<String> garmentId,
      Value<Occasion> occasion,
      Value<int> rowid,
    });

final class $$GarmentOccasionsTableReferences
    extends
        BaseReferences<
          _$AnnieDatabase,
          $GarmentOccasionsTable,
          GarmentOccasionRow
        > {
  $$GarmentOccasionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('garment_occasions__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GarmentOccasionsTableFilterComposer
    extends Composer<_$AnnieDatabase, $GarmentOccasionsTable> {
  $$GarmentOccasionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Occasion, Occasion, String> get occasion =>
      $composableBuilder(
        column: $table.occasion,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentOccasionsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $GarmentOccasionsTable> {
  $$GarmentOccasionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnOrderings(column),
  );

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentOccasionsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $GarmentOccasionsTable> {
  $$GarmentOccasionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Occasion, String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentOccasionsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $GarmentOccasionsTable,
          GarmentOccasionRow,
          $$GarmentOccasionsTableFilterComposer,
          $$GarmentOccasionsTableOrderingComposer,
          $$GarmentOccasionsTableAnnotationComposer,
          $$GarmentOccasionsTableCreateCompanionBuilder,
          $$GarmentOccasionsTableUpdateCompanionBuilder,
          (GarmentOccasionRow, $$GarmentOccasionsTableReferences),
          GarmentOccasionRow,
          PrefetchHooks Function({bool garmentId})
        > {
  $$GarmentOccasionsTableTableManager(
    _$AnnieDatabase db,
    $GarmentOccasionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentOccasionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentOccasionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentOccasionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> garmentId = const Value.absent(),
                Value<Occasion> occasion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentOccasionsCompanion(
                garmentId: garmentId,
                occasion: occasion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String garmentId,
                required Occasion occasion,
                Value<int> rowid = const Value.absent(),
              }) => GarmentOccasionsCompanion.insert(
                garmentId: garmentId,
                occasion: occasion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentOccasionsTable, GarmentOccasionRow>(
                    table,
                  ),
                  $$GarmentOccasionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$GarmentOccasionsTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$GarmentOccasionsTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GarmentOccasionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $GarmentOccasionsTable,
      GarmentOccasionRow,
      $$GarmentOccasionsTableFilterComposer,
      $$GarmentOccasionsTableOrderingComposer,
      $$GarmentOccasionsTableAnnotationComposer,
      $$GarmentOccasionsTableCreateCompanionBuilder,
      $$GarmentOccasionsTableUpdateCompanionBuilder,
      (GarmentOccasionRow, $$GarmentOccasionsTableReferences),
      GarmentOccasionRow,
      PrefetchHooks Function({bool garmentId})
    >;
typedef $$GarmentImagesTableCreateCompanionBuilder =
    GarmentImagesCompanion Function({
      required String id,
      required String garmentId,
      required PhotoVariant variant,
      required String localPath,
      Value<String?> remoteKey,
      required int width,
      required int height,
      required int sizeBytes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$GarmentImagesTableUpdateCompanionBuilder =
    GarmentImagesCompanion Function({
      Value<String> id,
      Value<String> garmentId,
      Value<PhotoVariant> variant,
      Value<String> localPath,
      Value<String?> remoteKey,
      Value<int> width,
      Value<int> height,
      Value<int> sizeBytes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$GarmentImagesTableReferences
    extends
        BaseReferences<_$AnnieDatabase, $GarmentImagesTable, GarmentImageRow> {
  $$GarmentImagesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('garment_images__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GarmentImagesTableFilterComposer
    extends Composer<_$AnnieDatabase, $GarmentImagesTable> {
  $$GarmentImagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PhotoVariant, PhotoVariant, String>
  get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteKey => $composableBuilder(
    column: $table.remoteKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentImagesTableOrderingComposer
    extends Composer<_$AnnieDatabase, $GarmentImagesTable> {
  $$GarmentImagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variant => $composableBuilder(
    column: $table.variant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localPath => $composableBuilder(
    column: $table.localPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteKey => $composableBuilder(
    column: $table.remoteKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentImagesTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $GarmentImagesTable> {
  $$GarmentImagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<PhotoVariant, String> get variant =>
      $composableBuilder(column: $table.variant, builder: (column) => column);

  GeneratedColumn<String> get localPath =>
      $composableBuilder(column: $table.localPath, builder: (column) => column);

  GeneratedColumn<String> get remoteKey =>
      $composableBuilder(column: $table.remoteKey, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GarmentImagesTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $GarmentImagesTable,
          GarmentImageRow,
          $$GarmentImagesTableFilterComposer,
          $$GarmentImagesTableOrderingComposer,
          $$GarmentImagesTableAnnotationComposer,
          $$GarmentImagesTableCreateCompanionBuilder,
          $$GarmentImagesTableUpdateCompanionBuilder,
          (GarmentImageRow, $$GarmentImagesTableReferences),
          GarmentImageRow,
          PrefetchHooks Function({bool garmentId})
        > {
  $$GarmentImagesTableTableManager(
    _$AnnieDatabase db,
    $GarmentImagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GarmentImagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GarmentImagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GarmentImagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> garmentId = const Value.absent(),
                Value<PhotoVariant> variant = const Value.absent(),
                Value<String> localPath = const Value.absent(),
                Value<String?> remoteKey = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GarmentImagesCompanion(
                id: id,
                garmentId: garmentId,
                variant: variant,
                localPath: localPath,
                remoteKey: remoteKey,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String garmentId,
                required PhotoVariant variant,
                required String localPath,
                Value<String?> remoteKey = const Value.absent(),
                required int width,
                required int height,
                required int sizeBytes,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => GarmentImagesCompanion.insert(
                id: id,
                garmentId: garmentId,
                variant: variant,
                localPath: localPath,
                remoteKey: remoteKey,
                width: width,
                height: height,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GarmentImagesTable, GarmentImageRow>(table),
                  $$GarmentImagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$GarmentImagesTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$GarmentImagesTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$GarmentImagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $GarmentImagesTable,
      GarmentImageRow,
      $$GarmentImagesTableFilterComposer,
      $$GarmentImagesTableOrderingComposer,
      $$GarmentImagesTableAnnotationComposer,
      $$GarmentImagesTableCreateCompanionBuilder,
      $$GarmentImagesTableUpdateCompanionBuilder,
      (GarmentImageRow, $$GarmentImagesTableReferences),
      GarmentImageRow,
      PrefetchHooks Function({bool garmentId})
    >;
typedef $$OutfitsTableCreateCompanionBuilder = OutfitsCompanion Function({
  required String id,
  Value<String?> userId,
  required String name,
  required Occasion occasion,
  required OutfitOrigin origin,
  Value<bool> favorite,
  Value<int> rating,
  Value<bool> isDemo,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});
typedef $$OutfitsTableUpdateCompanionBuilder = OutfitsCompanion Function({
  Value<String> id,
  Value<String?> userId,
  Value<String> name,
  Value<Occasion> occasion,
  Value<OutfitOrigin> origin,
  Value<bool> favorite,
  Value<int> rating,
  Value<bool> isDemo,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<int> rowid,
});

final class $$OutfitsTableReferences
    extends BaseReferences<_$AnnieDatabase, $OutfitsTable, OutfitRow> {
  $$OutfitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutfitItemsTable, List<OutfitItemRow>>
  _outfitItemsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'outfits__id__outfit_items__outfit_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutfitWearsTable, List<OutfitWearRow>>
  _outfitWearsRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitWears,
    aliasName: 'outfits__id__outfit_wears__outfit_id',
  );

  $$OutfitWearsTableProcessedTableManager get outfitWearsRefs {
    final manager = $$OutfitWearsTableTableManager(
      $_db,
      $_db.outfitWears,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitWearsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutfitPlansTable, List<OutfitPlanRow>>
  _outfitPlansRefsTable(_$AnnieDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitPlans,
    aliasName: 'outfits__id__outfit_plans__outfit_id',
  );

  $$OutfitPlansTableProcessedTableManager get outfitPlansRefs {
    final manager = $$OutfitPlansTableTableManager(
      $_db,
      $_db.outfitPlans,
    ).filter((f) => f.outfitId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutfitsTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitsTable> {
  $$OutfitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Occasion, Occasion, String> get occasion =>
      $composableBuilder(
        column: $table.occasion,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<OutfitOrigin, OutfitOrigin, String>
  get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitWearsRefs(
    Expression<bool> Function($$OutfitWearsTableFilterComposer f) f,
  ) {
    final $$OutfitWearsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWears,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearsTableFilterComposer(
            $db: $db,
            $table: $db.outfitWears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outfitPlansRefs(
    Expression<bool> Function($$OutfitPlansTableFilterComposer f) f,
  ) {
    final $$OutfitPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitPlans,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitPlansTableFilterComposer(
            $db: $db,
            $table: $db.outfitPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitsTable> {
  $$OutfitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDemo => $composableBuilder(
    column: $table.isDemo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutfitsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitsTable> {
  $$OutfitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Occasion, String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OutfitOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<int> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<bool> get isDemo =>
      $composableBuilder(column: $table.isDemo, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitWearsRefs<T extends Object>(
    Expression<T> Function($$OutfitWearsTableAnnotationComposer a) f,
  ) {
    final $$OutfitWearsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWears,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitWears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outfitPlansRefs<T extends Object>(
    Expression<T> Function($$OutfitPlansTableAnnotationComposer a) f,
  ) {
    final $$OutfitPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitPlans,
      getReferencedColumn: (t) => t.outfitId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitsTable,
          OutfitRow,
          $$OutfitsTableFilterComposer,
          $$OutfitsTableOrderingComposer,
          $$OutfitsTableAnnotationComposer,
          $$OutfitsTableCreateCompanionBuilder,
          $$OutfitsTableUpdateCompanionBuilder,
          (OutfitRow, $$OutfitsTableReferences),
          OutfitRow,
          PrefetchHooks Function({
            bool outfitItemsRefs,
            bool outfitWearsRefs,
            bool outfitPlansRefs,
          })
        > {
  $$OutfitsTableTableManager(_$AnnieDatabase db, $OutfitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Occasion> occasion = const Value.absent(),
                Value<OutfitOrigin> origin = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion(
                id: id,
                userId: userId,
                name: name,
                occasion: occasion,
                origin: origin,
                favorite: favorite,
                rating: rating,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> userId = const Value.absent(),
                required String name,
                required Occasion occasion,
                required OutfitOrigin origin,
                Value<bool> favorite = const Value.absent(),
                Value<int> rating = const Value.absent(),
                Value<bool> isDemo = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                occasion: occasion,
                origin: origin,
                favorite: favorite,
                rating: rating,
                isDemo: isDemo,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitsTable, OutfitRow>(table),
                  $$OutfitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                outfitItemsRefs = false,
                outfitWearsRefs = false,
                outfitPlansRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outfitItemsRefs) db.outfitItems,
                    if (outfitWearsRefs) db.outfitWears,
                    if (outfitPlansRefs) db.outfitPlans,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outfitItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          OutfitRow,
                          $OutfitsTable,
                          OutfitItemRow,
                          $OutfitItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OutfitsTableReferences
                              ._outfitItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutfitsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'outfit_id',
                          typedResults: items,
                        ),
                      if (outfitWearsRefs)
                        await $_getPrefetchedDataByColumns<
                          OutfitRow,
                          $OutfitsTable,
                          OutfitWearRow,
                          $OutfitWearsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OutfitsTableReferences
                              ._outfitWearsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutfitsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitWearsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'outfit_id',
                          typedResults: items,
                        ),
                      if (outfitPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          OutfitRow,
                          $OutfitsTable,
                          OutfitPlanRow,
                          $OutfitPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$OutfitsTableReferences
                              ._outfitPlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutfitsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'outfit_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OutfitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitsTable,
      OutfitRow,
      $$OutfitsTableFilterComposer,
      $$OutfitsTableOrderingComposer,
      $$OutfitsTableAnnotationComposer,
      $$OutfitsTableCreateCompanionBuilder,
      $$OutfitsTableUpdateCompanionBuilder,
      (OutfitRow, $$OutfitsTableReferences),
      OutfitRow,
      PrefetchHooks Function({
        bool outfitItemsRefs,
        bool outfitWearsRefs,
        bool outfitPlansRefs,
      })
    >;
typedef $$OutfitItemsTableCreateCompanionBuilder =
    OutfitItemsCompanion Function({
      required String outfitId,
      required String garmentId,
      required int position,
      Value<int> rowid,
    });
typedef $$OutfitItemsTableUpdateCompanionBuilder =
    OutfitItemsCompanion Function({
      Value<String> outfitId,
      Value<String> garmentId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$OutfitItemsTableReferences
    extends BaseReferences<_$AnnieDatabase, $OutfitItemsTable, OutfitItemRow> {
  $$OutfitItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutfitsTable _outfitIdTable(_$AnnieDatabase db) =>
      db.outfits.createAlias('outfit_items__outfit_id__outfits__id');

  $$OutfitsTableProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $$OutfitsTableTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('outfit_items__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutfitItemsTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$OutfitsTableFilterComposer get outfitId {
    final $$OutfitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitsTableOrderingComposer get outfitId {
    final $$OutfitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$OutfitsTableAnnotationComposer get outfitId {
    final $$OutfitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitItemsTable,
          OutfitItemRow,
          $$OutfitItemsTableFilterComposer,
          $$OutfitItemsTableOrderingComposer,
          $$OutfitItemsTableAnnotationComposer,
          $$OutfitItemsTableCreateCompanionBuilder,
          $$OutfitItemsTableUpdateCompanionBuilder,
          (OutfitItemRow, $$OutfitItemsTableReferences),
          OutfitItemRow,
          PrefetchHooks Function({bool outfitId, bool garmentId})
        > {
  $$OutfitItemsTableTableManager(_$AnnieDatabase db, $OutfitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> outfitId = const Value.absent(),
                Value<String> garmentId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitItemsCompanion(
                outfitId: outfitId,
                garmentId: garmentId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String outfitId,
                required String garmentId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => OutfitItemsCompanion.insert(
                outfitId: outfitId,
                garmentId: garmentId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitItemsTable, OutfitItemRow>(table),
                  $$OutfitItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitId = false, garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (outfitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.outfitId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._outfitIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._outfitIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutfitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitItemsTable,
      OutfitItemRow,
      $$OutfitItemsTableFilterComposer,
      $$OutfitItemsTableOrderingComposer,
      $$OutfitItemsTableAnnotationComposer,
      $$OutfitItemsTableCreateCompanionBuilder,
      $$OutfitItemsTableUpdateCompanionBuilder,
      (OutfitItemRow, $$OutfitItemsTableReferences),
      OutfitItemRow,
      PrefetchHooks Function({bool outfitId, bool garmentId})
    >;
typedef $$OutfitWearsTableCreateCompanionBuilder =
    OutfitWearsCompanion Function({
      required String id,
      required String outfitId,
      required String wornOn,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$OutfitWearsTableUpdateCompanionBuilder =
    OutfitWearsCompanion Function({
      Value<String> id,
      Value<String> outfitId,
      Value<String> wornOn,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$OutfitWearsTableReferences
    extends BaseReferences<_$AnnieDatabase, $OutfitWearsTable, OutfitWearRow> {
  $$OutfitWearsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutfitsTable _outfitIdTable(_$AnnieDatabase db) =>
      db.outfits.createAlias('outfit_wears__outfit_id__outfits__id');

  $$OutfitsTableProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $$OutfitsTableTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OutfitWearItemsTable, List<OutfitWearItemRow>>
  _outfitWearItemsRefsTable(_$AnnieDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.outfitWearItems,
        aliasName: 'outfit_wears__id__outfit_wear_items__wear_id',
      );

  $$OutfitWearItemsTableProcessedTableManager get outfitWearItemsRefs {
    final manager = $$OutfitWearItemsTableTableManager(
      $_db,
      $_db.outfitWearItems,
    ).filter((f) => f.wearId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _outfitWearItemsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutfitWearsTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitWearsTable> {
  $$OutfitWearsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wornOn => $composableBuilder(
    column: $table.wornOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$OutfitsTableFilterComposer get outfitId {
    final $$OutfitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> outfitWearItemsRefs(
    Expression<bool> Function($$OutfitWearItemsTableFilterComposer f) f,
  ) {
    final $$OutfitWearItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWearItems,
      getReferencedColumn: (t) => t.wearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitWearItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitWearsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitWearsTable> {
  $$OutfitWearsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wornOn => $composableBuilder(
    column: $table.wornOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitsTableOrderingComposer get outfitId {
    final $$OutfitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitWearsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitWearsTable> {
  $$OutfitWearsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get wornOn =>
      $composableBuilder(column: $table.wornOn, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$OutfitsTableAnnotationComposer get outfitId {
    final $$OutfitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> outfitWearItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitWearItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitWearItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitWearItems,
      getReferencedColumn: (t) => t.wearId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitWearItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitWearsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitWearsTable,
          OutfitWearRow,
          $$OutfitWearsTableFilterComposer,
          $$OutfitWearsTableOrderingComposer,
          $$OutfitWearsTableAnnotationComposer,
          $$OutfitWearsTableCreateCompanionBuilder,
          $$OutfitWearsTableUpdateCompanionBuilder,
          (OutfitWearRow, $$OutfitWearsTableReferences),
          OutfitWearRow,
          PrefetchHooks Function({bool outfitId, bool outfitWearItemsRefs})
        > {
  $$OutfitWearsTableTableManager(_$AnnieDatabase db, $OutfitWearsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitWearsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitWearsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitWearsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> outfitId = const Value.absent(),
                Value<String> wornOn = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitWearsCompanion(
                id: id,
                outfitId: outfitId,
                wornOn: wornOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String outfitId,
                required String wornOn,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => OutfitWearsCompanion.insert(
                id: id,
                outfitId: outfitId,
                wornOn: wornOn,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitWearsTable, OutfitWearRow>(table),
                  $$OutfitWearsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({outfitId = false, outfitWearItemsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outfitWearItemsRefs) db.outfitWearItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (outfitId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.outfitId,
                            referencedTable: $$OutfitWearsTableReferences
                                ._outfitIdTable(db),
                            referencedColumn: $$OutfitWearsTableReferences
                                ._outfitIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outfitWearItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          OutfitWearRow,
                          $OutfitWearsTable,
                          OutfitWearItemRow,
                          $OutfitWearItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$OutfitWearsTableReferences
                              ._outfitWearItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutfitWearsTableReferences(
                                db,
                                table,
                                p0,
                              ).outfitWearItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'wear_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OutfitWearsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitWearsTable,
      OutfitWearRow,
      $$OutfitWearsTableFilterComposer,
      $$OutfitWearsTableOrderingComposer,
      $$OutfitWearsTableAnnotationComposer,
      $$OutfitWearsTableCreateCompanionBuilder,
      $$OutfitWearsTableUpdateCompanionBuilder,
      (OutfitWearRow, $$OutfitWearsTableReferences),
      OutfitWearRow,
      PrefetchHooks Function({bool outfitId, bool outfitWearItemsRefs})
    >;
typedef $$OutfitWearItemsTableCreateCompanionBuilder =
    OutfitWearItemsCompanion Function({
      required String wearId,
      required String garmentId,
      required int position,
      Value<int> rowid,
    });
typedef $$OutfitWearItemsTableUpdateCompanionBuilder =
    OutfitWearItemsCompanion Function({
      Value<String> wearId,
      Value<String> garmentId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$OutfitWearItemsTableReferences
    extends
        BaseReferences<
          _$AnnieDatabase,
          $OutfitWearItemsTable,
          OutfitWearItemRow
        > {
  $$OutfitWearItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $OutfitWearsTable _wearIdTable(_$AnnieDatabase db) => db.outfitWears
      .createAlias('outfit_wear_items__wear_id__outfit_wears__id');

  $$OutfitWearsTableProcessedTableManager get wearId {
    final $_column = $_itemColumn<String>('wear_id')!;

    final manager = $$OutfitWearsTableTableManager(
      $_db,
      $_db.outfitWears,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_wearIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GarmentsTable _garmentIdTable(_$AnnieDatabase db) =>
      db.garments.createAlias('outfit_wear_items__garment_id__garments__id');

  $$GarmentsTableProcessedTableManager get garmentId {
    final $_column = $_itemColumn<String>('garment_id')!;

    final manager = $$GarmentsTableTableManager(
      $_db,
      $_db.garments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_garmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutfitWearItemsTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitWearItemsTable> {
  $$OutfitWearItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$OutfitWearsTableFilterComposer get wearId {
    final $$OutfitWearsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wearId,
      referencedTable: $db.outfitWears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearsTableFilterComposer(
            $db: $db,
            $table: $db.outfitWears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableFilterComposer get garmentId {
    final $$GarmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableFilterComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitWearItemsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitWearItemsTable> {
  $$OutfitWearItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitWearsTableOrderingComposer get wearId {
    final $$OutfitWearsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wearId,
      referencedTable: $db.outfitWears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearsTableOrderingComposer(
            $db: $db,
            $table: $db.outfitWears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableOrderingComposer get garmentId {
    final $$GarmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableOrderingComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitWearItemsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitWearItemsTable> {
  $$OutfitWearItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$OutfitWearsTableAnnotationComposer get wearId {
    final $$OutfitWearsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.wearId,
      referencedTable: $db.outfitWears,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitWearsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitWears,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GarmentsTableAnnotationComposer get garmentId {
    final $$GarmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.garmentId,
      referencedTable: $db.garments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GarmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.garments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitWearItemsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitWearItemsTable,
          OutfitWearItemRow,
          $$OutfitWearItemsTableFilterComposer,
          $$OutfitWearItemsTableOrderingComposer,
          $$OutfitWearItemsTableAnnotationComposer,
          $$OutfitWearItemsTableCreateCompanionBuilder,
          $$OutfitWearItemsTableUpdateCompanionBuilder,
          (OutfitWearItemRow, $$OutfitWearItemsTableReferences),
          OutfitWearItemRow,
          PrefetchHooks Function({bool wearId, bool garmentId})
        > {
  $$OutfitWearItemsTableTableManager(
    _$AnnieDatabase db,
    $OutfitWearItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitWearItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitWearItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitWearItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> wearId = const Value.absent(),
                Value<String> garmentId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitWearItemsCompanion(
                wearId: wearId,
                garmentId: garmentId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String wearId,
                required String garmentId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => OutfitWearItemsCompanion.insert(
                wearId: wearId,
                garmentId: garmentId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitWearItemsTable, OutfitWearItemRow>(table),
                  $$OutfitWearItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({wearId = false, garmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (wearId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.wearId,
                        referencedTable: $$OutfitWearItemsTableReferences
                            ._wearIdTable(db),
                        referencedColumn: $$OutfitWearItemsTableReferences
                            ._wearIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (garmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.garmentId,
                        referencedTable: $$OutfitWearItemsTableReferences
                            ._garmentIdTable(db),
                        referencedColumn: $$OutfitWearItemsTableReferences
                            ._garmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutfitWearItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitWearItemsTable,
      OutfitWearItemRow,
      $$OutfitWearItemsTableFilterComposer,
      $$OutfitWearItemsTableOrderingComposer,
      $$OutfitWearItemsTableAnnotationComposer,
      $$OutfitWearItemsTableCreateCompanionBuilder,
      $$OutfitWearItemsTableUpdateCompanionBuilder,
      (OutfitWearItemRow, $$OutfitWearItemsTableReferences),
      OutfitWearItemRow,
      PrefetchHooks Function({bool wearId, bool garmentId})
    >;
typedef $$OutfitPlansTableCreateCompanionBuilder =
    OutfitPlansCompanion Function({
      required String plannedFor,
      required String outfitId,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$OutfitPlansTableUpdateCompanionBuilder =
    OutfitPlansCompanion Function({
      Value<String> plannedFor,
      Value<String> outfitId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$OutfitPlansTableReferences
    extends BaseReferences<_$AnnieDatabase, $OutfitPlansTable, OutfitPlanRow> {
  $$OutfitPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutfitsTable _outfitIdTable(_$AnnieDatabase db) =>
      db.outfits.createAlias('outfit_plans__outfit_id__outfits__id');

  $$OutfitsTableProcessedTableManager get outfitId {
    final $_column = $_itemColumn<String>('outfit_id')!;

    final manager = $$OutfitsTableTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outfitIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutfitPlansTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitPlansTable> {
  $$OutfitPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get plannedFor => $composableBuilder(
    column: $table.plannedFor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$OutfitsTableFilterComposer get outfitId {
    final $$OutfitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitPlansTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitPlansTable> {
  $$OutfitPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get plannedFor => $composableBuilder(
    column: $table.plannedFor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitsTableOrderingComposer get outfitId {
    final $$OutfitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitPlansTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitPlansTable> {
  $$OutfitPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get plannedFor => $composableBuilder(
    column: $table.plannedFor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$OutfitsTableAnnotationComposer get outfitId {
    final $$OutfitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outfitId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitPlansTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitPlansTable,
          OutfitPlanRow,
          $$OutfitPlansTableFilterComposer,
          $$OutfitPlansTableOrderingComposer,
          $$OutfitPlansTableAnnotationComposer,
          $$OutfitPlansTableCreateCompanionBuilder,
          $$OutfitPlansTableUpdateCompanionBuilder,
          (OutfitPlanRow, $$OutfitPlansTableReferences),
          OutfitPlanRow,
          PrefetchHooks Function({bool outfitId})
        > {
  $$OutfitPlansTableTableManager(_$AnnieDatabase db, $OutfitPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> plannedFor = const Value.absent(),
                Value<String> outfitId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitPlansCompanion(
                plannedFor: plannedFor,
                outfitId: outfitId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String plannedFor,
                required String outfitId,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => OutfitPlansCompanion.insert(
                plannedFor: plannedFor,
                outfitId: outfitId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitPlansTable, OutfitPlanRow>(table),
                  $$OutfitPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (outfitId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.outfitId,
                        referencedTable: $$OutfitPlansTableReferences
                            ._outfitIdTable(db),
                        referencedColumn: $$OutfitPlansTableReferences
                            ._outfitIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutfitPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitPlansTable,
      OutfitPlanRow,
      $$OutfitPlansTableFilterComposer,
      $$OutfitPlansTableOrderingComposer,
      $$OutfitPlansTableAnnotationComposer,
      $$OutfitPlansTableCreateCompanionBuilder,
      $$OutfitPlansTableUpdateCompanionBuilder,
      (OutfitPlanRow, $$OutfitPlansTableReferences),
      OutfitPlanRow,
      PrefetchHooks Function({bool outfitId})
    >;
typedef $$OutfitFeedbacksTableCreateCompanionBuilder =
    OutfitFeedbacksCompanion Function({
      required String comboKey,
      required int value,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$OutfitFeedbacksTableUpdateCompanionBuilder =
    OutfitFeedbacksCompanion Function({
      Value<String> comboKey,
      Value<int> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$OutfitFeedbacksTableFilterComposer
    extends Composer<_$AnnieDatabase, $OutfitFeedbacksTable> {
  $$OutfitFeedbacksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get comboKey => $composableBuilder(
    column: $table.comboKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutfitFeedbacksTableOrderingComposer
    extends Composer<_$AnnieDatabase, $OutfitFeedbacksTable> {
  $$OutfitFeedbacksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get comboKey => $composableBuilder(
    column: $table.comboKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutfitFeedbacksTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $OutfitFeedbacksTable> {
  $$OutfitFeedbacksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get comboKey =>
      $composableBuilder(column: $table.comboKey, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$OutfitFeedbacksTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $OutfitFeedbacksTable,
          OutfitFeedbackRow,
          $$OutfitFeedbacksTableFilterComposer,
          $$OutfitFeedbacksTableOrderingComposer,
          $$OutfitFeedbacksTableAnnotationComposer,
          $$OutfitFeedbacksTableCreateCompanionBuilder,
          $$OutfitFeedbacksTableUpdateCompanionBuilder,
          (
            OutfitFeedbackRow,
            BaseReferences<
              _$AnnieDatabase,
              $OutfitFeedbacksTable,
              OutfitFeedbackRow
            >,
          ),
          OutfitFeedbackRow,
          PrefetchHooks Function()
        > {
  $$OutfitFeedbacksTableTableManager(
    _$AnnieDatabase db,
    $OutfitFeedbacksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitFeedbacksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitFeedbacksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitFeedbacksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> comboKey = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutfitFeedbacksCompanion(
                comboKey: comboKey,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String comboKey,
                required int value,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => OutfitFeedbacksCompanion.insert(
                comboKey: comboKey,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitFeedbacksTable, OutfitFeedbackRow>(table),
                  BaseReferences<
                    _$AnnieDatabase,
                    $OutfitFeedbacksTable,
                    OutfitFeedbackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutfitFeedbacksTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $OutfitFeedbacksTable,
      OutfitFeedbackRow,
      $$OutfitFeedbacksTableFilterComposer,
      $$OutfitFeedbacksTableOrderingComposer,
      $$OutfitFeedbacksTableAnnotationComposer,
      $$OutfitFeedbacksTableCreateCompanionBuilder,
      $$OutfitFeedbacksTableUpdateCompanionBuilder,
      (
        OutfitFeedbackRow,
        BaseReferences<
          _$AnnieDatabase,
          $OutfitFeedbacksTable,
          OutfitFeedbackRow
        >,
      ),
      OutfitFeedbackRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AnnieDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AnnieDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AnnieDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AnnieDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AnnieDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AnnieDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AnnieDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AnnieDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AnnieDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;

class $AnnieDatabaseManager {
  final _$AnnieDatabase _db;
  $AnnieDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$ProfileStylesTableTableManager get profileStyles =>
      $$ProfileStylesTableTableManager(_db, _db.profileStyles);
  $$ProfileColorsTableTableManager get profileColors =>
      $$ProfileColorsTableTableManager(_db, _db.profileColors);
  $$GarmentsTableTableManager get garments =>
      $$GarmentsTableTableManager(_db, _db.garments);
  $$GarmentColorsTableTableManager get garmentColors =>
      $$GarmentColorsTableTableManager(_db, _db.garmentColors);
  $$GarmentSeasonsTableTableManager get garmentSeasons =>
      $$GarmentSeasonsTableTableManager(_db, _db.garmentSeasons);
  $$GarmentOccasionsTableTableManager get garmentOccasions =>
      $$GarmentOccasionsTableTableManager(_db, _db.garmentOccasions);
  $$GarmentImagesTableTableManager get garmentImages =>
      $$GarmentImagesTableTableManager(_db, _db.garmentImages);
  $$OutfitsTableTableManager get outfits =>
      $$OutfitsTableTableManager(_db, _db.outfits);
  $$OutfitItemsTableTableManager get outfitItems =>
      $$OutfitItemsTableTableManager(_db, _db.outfitItems);
  $$OutfitWearsTableTableManager get outfitWears =>
      $$OutfitWearsTableTableManager(_db, _db.outfitWears);
  $$OutfitWearItemsTableTableManager get outfitWearItems =>
      $$OutfitWearItemsTableTableManager(_db, _db.outfitWearItems);
  $$OutfitPlansTableTableManager get outfitPlans =>
      $$OutfitPlansTableTableManager(_db, _db.outfitPlans);
  $$OutfitFeedbacksTableTableManager get outfitFeedbacks =>
      $$OutfitFeedbacksTableTableManager(_db, _db.outfitFeedbacks);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
