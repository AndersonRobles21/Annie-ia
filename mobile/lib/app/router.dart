import 'package:flutter/material.dart';

import '../features/add_garment/presentation/add_garment_screen.dart';
import '../features/outfits/presentation/outfit_builder_screen.dart';
import '../features/outfits/presentation/outfit_detail_screen.dart';
import '../features/wardrobe/presentation/garment_detail_screen.dart';
import 'navigation_shell.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const addGarment = '/add';
  static const garmentDetail = '/garment';
  static const outfitBuilder = '/outfit/new';
  static const outfitDetail = '/outfit';
}

abstract final class AppRouter {
  static Route<void> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.home),
          builder: (_) => const NavigationShell(),
        );
      case AppRoutes.addGarment:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AddGarmentScreen(),
        );
      case AppRoutes.garmentDetail:
        final id = settings.arguments;
        if (id is! String || id.isEmpty) return _unknownRoute(settings);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => GarmentDetailScreen(garmentId: id),
        );
      case AppRoutes.outfitBuilder:
        final argument = settings.arguments;
        if (argument != null && (argument is! String || argument.isEmpty)) {
          return _unknownRoute(settings);
        }
        final initialGarmentId = argument is String ? argument : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OutfitBuilderScreen(
            initialGarmentId: initialGarmentId,
          ),
        );
      case AppRoutes.outfitDetail:
        final id = settings.arguments;
        if (id is! String || id.isEmpty) return _unknownRoute(settings);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OutfitDetailScreen(outfitId: id),
        );
      default:
        return _unknownRoute(settings);
    }
  }

  static Route<void> _unknownRoute(RouteSettings settings) =>
      MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const Scaffold(
          body: Center(child: Text('No encontramos esta pantalla.')),
        ),
      );
}
