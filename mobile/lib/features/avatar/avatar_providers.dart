import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/data/annie_providers.dart';
import 'domain/avatar_style.dart';

const avatarStyleSettingKey = 'avatar_style';

/// Apariencia del avatar guardada por el usuario.
final avatarStyleProvider =
    AsyncNotifierProvider<AvatarStyleController, AvatarStyle>(
      AvatarStyleController.new,
    );

class AvatarStyleController extends AsyncNotifier<AvatarStyle> {
  @override
  Future<AvatarStyle> build() async {
    final raw = await ref
        .watch(annieRepositoryProvider)
        .getSetting(avatarStyleSettingKey);
    if (raw == null || raw.isEmpty) return const AvatarStyle();
    try {
      return AvatarStyle.fromJson(jsonDecode(raw) as Map<String, Object?>);
    } catch (_) {
      return const AvatarStyle(); // Valor dañado: apariencia por defecto.
    }
  }

  /// Aplica un cambio sobre la apariencia actual (no sobre una copia vieja:
  /// varios toques seguidos no se pisan entre sí).
  Future<void> change(AvatarStyle Function(AvatarStyle current) apply) =>
      save(apply(state.value ?? const AvatarStyle()));

  Future<void> save(AvatarStyle style) async {
    state = AsyncData(style);
    await ref
        .read(annieRepositoryProvider)
        .setSetting(avatarStyleSettingKey, jsonEncode(style.toJson()));
  }
}
