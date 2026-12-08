import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../data/weather_service.dart';
import '../domain/weather.dart';
import '../weather_providers.dart';

/// Búsqueda de la ciudad para el pronóstico (Open-Meteo).
class CitySearchDialog extends StatefulWidget {
  const CitySearchDialog({super.key, required this.service});

  final WeatherService service;

  /// Abre la búsqueda y guarda la ciudad elegida. Devuelve la ciudad o
  /// `null` si se canceló.
  static Future<WeatherCity?> chooseAndSave(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final city = await showDialog<WeatherCity>(
      context: context,
      builder: (context) =>
          CitySearchDialog(service: ref.read(weatherServiceProvider)),
    );
    if (city == null) return null;
    await ref.read(weatherCityProvider.notifier).setCity(city);
    return city;
  }

  @override
  State<CitySearchDialog> createState() => _CitySearchDialogState();
}

class _CitySearchDialogState extends State<CitySearchDialog> {
  final _controller = TextEditingController();
  List<WeatherCity>? _results;
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.length < 2) {
      setState(() => _error = 'Escribe al menos 2 letras.');
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final results = await widget.service.searchCities(query);
      if (!mounted) return;
      setState(() => _results = results);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'No se pudo buscar. Revisa tu conexión e inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    return AlertDialog(
      title: const Text('Tu ciudad'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              autofocus: true,
              textInputAction: TextInputAction.search,
              textCapitalization: TextCapitalization.words,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Ej. Medellín',
                border: const OutlineInputBorder(),
                errorText: _error,
                suffixIcon: _searching
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : IconButton(
                        tooltip: 'Buscar',
                        onPressed: _search,
                        icon: const Icon(Icons.search),
                      ),
              ),
            ),
            if (results != null) ...[
              const SizedBox(height: AppSpacing.sm),
              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(AppSpacing.sm),
                  child: Text('No encontramos esa ciudad.'),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final city in results)
                        ListTile(
                          leading: const Icon(Icons.place_outlined),
                          title: Text(city.name),
                          subtitle: Text(
                            [
                              city.region,
                              city.country,
                            ].where((p) => p.isNotEmpty).join(', '),
                          ),
                          onTap: () => Navigator.of(context).pop(city),
                        ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
      ],
    );
  }
}
