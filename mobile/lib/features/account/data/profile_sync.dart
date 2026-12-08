import 'dart:convert';

import '../../../core/auth/auth_service.dart';
import '../../../core/data/annie_catalog.dart';
import '../../../core/data/annie_repository.dart';
import '../../../core/network/annie_api.dart';
import '../../../core/network/http_response.dart';
import '../../onboarding/onboarding_providers.dart';
import '../../profile/domain/annie_profile.dart';

/// Perfil guardado en la cuenta (`GET/PUT /me`).
class RemoteProfile {
  const RemoteProfile({
    required this.name,
    required this.memberSince,
    required this.styles,
    required this.favoriteColors,
    required this.onboardingDone,
  });

  /// Tolerante: ignora estilos o colores que esta versión no conoce.
  factory RemoteProfile.fromJson(Map<String, Object?> json) => RemoteProfile(
    name: json['name'] as String,
    memberSince: DateTime.parse(json['member_since'] as String).toLocal(),
    styles: _byName(StylePreference.values, json['styles']),
    favoriteColors: _byName(GarmentColor.values, json['favorite_colors']),
    onboardingDone: json['onboarding_done'] == true,
  );

  final String name;
  final DateTime memberSince;
  final Set<StylePreference> styles;
  final Set<GarmentColor> favoriteColors;
  final bool onboardingDone;

  static Set<T> _byName<T extends Enum>(List<T> values, Object? raw) => {
    if (raw is List)
      for (final item in raw)
        for (final value in values)
          if (value.name == item) value,
  };
}

class ProfileSyncException implements Exception {
  const ProfileSyncException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Lleva el perfil entre el dispositivo y la cuenta. Las prendas y outfits
/// todavía no se suben (Fase 4).
class ProfileSync {
  ProfileSync(this._api, this._repository);

  final AnnieApi _api;
  final AnnieRepository _repository;

  /// Perfil de la cuenta, o `null` si aún no subió ninguno.
  Future<RemoteProfile?> fetch() async {
    final response = await _call('GET');
    switch (response.statusCode) {
      case 200:
        return RemoteProfile.fromJson(
          jsonDecode(response.body) as Map<String, Object?>,
        );
      case 404:
        return null;
      default:
        throw _failure(response.statusCode);
    }
  }

  Future<void> push(AnnieProfile profile) async {
    final onboarded =
        await _repository.getSetting(onboardingDoneSettingKey) != null;
    final response = await _call(
      'PUT',
      json: {
        'name': profile.name.trim().isEmpty ? 'Yo' : profile.name.trim(),
        'member_since': profile.memberSince.toUtc().toIso8601String(),
        'styles': [for (final style in profile.styles) style.name],
        'favorite_colors': [
          for (final color in profile.favoriteColors) color.name,
        ],
        'onboarding_done': onboarded,
      },
    );
    if (response.statusCode != 200) throw _failure(response.statusCode);
  }

  /// Al iniciar sesión: si la cuenta ya tiene perfil, manda el de la cuenta
  /// (así un teléfono nuevo recupera nombre, estilo y colores); si no, se
  /// sube el del dispositivo, pero solo si ya pasó la bienvenida (un perfil
  /// por defecto haría que otro dispositivo se saltara la bienvenida). El
  /// correo siempre es el de la cuenta. Devuelve el perfil de la cuenta si
  /// existía.
  Future<RemoteProfile?> syncAfterSignIn(AccountUser user) async {
    var local = await _repository.getProfile();
    local = local.copyWith(email: user.email ?? local.email);
    final remote = await fetch();
    if (remote == null) {
      await _repository.saveProfile(local);
      if (await _repository.getSetting(onboardingDoneSettingKey) != null) {
        await push(local);
      }
      return null;
    }
    await _repository.saveProfile(
      local.copyWith(
        name: remote.name,
        memberSince: remote.memberSince,
        styles: remote.styles,
        favoriteColors: remote.favoriteColors,
      ),
    );
    return remote;
  }

  Future<HttpTextResponse> _call(String method, {Object? json}) async {
    try {
      return await _api.send(method, '/me', json: json);
    } catch (_) {
      throw const ProfileSyncException('No hay conexión con el servidor.');
    }
  }

  static ProfileSyncException _failure(int status) =>
      ProfileSyncException(switch (status) {
        401 => 'La sesión caducó. Vuelve a iniciar sesión.',
        503 => 'El servidor de cuentas no está disponible.',
        _ => 'No se pudo sincronizar el perfil.',
      });
}
