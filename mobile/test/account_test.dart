import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:annie_mobile/app/app.dart';
import 'package:annie_mobile/core/auth/auth_service.dart';
import 'package:annie_mobile/core/auth/supabase_auth_service.dart';
import 'package:annie_mobile/core/data/annie_catalog.dart';
import 'package:annie_mobile/core/data/annie_providers.dart';
import 'package:annie_mobile/core/data/in_memory_annie_repository.dart';
import 'package:annie_mobile/core/network/annie_api.dart';
import 'package:annie_mobile/core/network/http_response.dart';
import 'package:annie_mobile/core/photos/photo_store_memory.dart';
import 'package:annie_mobile/features/account/data/profile_sync.dart';
import 'package:annie_mobile/features/account/presentation/account_screen.dart';
import 'package:annie_mobile/features/onboarding/onboarding_providers.dart';
import 'package:annie_mobile/features/weather/data/weather_service.dart';
import 'package:annie_mobile/features/weather/domain/weather.dart';
import 'package:annie_mobile/features/weather/weather_providers.dart';

void main() {
  group('ProfileSync', () {
    test(
      'una cuenta nueva sube el perfil del dispositivo con su correo',
      () async {
        final repository = InMemoryAnnieRepository(withDemoData: false);
        await repository.setSetting(onboardingDoneSettingKey, 'sí');
        await repository.saveProfile(
          (await repository.getProfile()).copyWith(
            name: 'Laura',
            styles: {StylePreference.minimal},
          ),
        );
        final server = _FakeServer();
        final sync = ProfileSync(server.api(() async => 't'), repository);

        final remote = await sync.syncAfterSignIn(
          const AccountUser(id: 'u1', email: 'laura@example.com'),
        );

        expect(remote, isNull);
        expect(server.profile?['name'], 'Laura');
        expect(server.profile?['styles'], ['minimal']);
        expect(server.profile?['onboarding_done'], isTrue);
        expect(server.lastAuthorization, 'Bearer t');
        expect((await repository.getProfile()).email, 'laura@example.com');
      },
    );

    test(
      'sin bienvenida completada no sube un perfil por defecto a la cuenta',
      () async {
        final repository = InMemoryAnnieRepository(withDemoData: false);
        final server = _FakeServer();
        final sync = ProfileSync(server.api(() async => 't'), repository);

        final remote = await sync.syncAfterSignIn(
          const AccountUser(id: 'u2', email: 'otra@example.com'),
        );

        expect(remote, isNull);
        // Se sube al terminar la bienvenida; así otro dispositivo no se la
        // salta con un perfil vacío.
        expect(server.profile, isNull);
        expect((await repository.getProfile()).email, 'otra@example.com');
      },
    );

    test('si la cuenta ya tenía perfil, se usa en el dispositivo', () async {
      final repository = InMemoryAnnieRepository(withDemoData: false);
      final server = _FakeServer()
        ..profile = {
          'name': 'Laura G.',
          'member_since': '2026-01-02T10:00:00Z',
          'styles': ['boho', 'estilo-futuro'],
          'favorite_colors': ['navy'],
          'onboarding_done': true,
        };
      final sync = ProfileSync(server.api(() async => 't'), repository);

      final remote = await sync.syncAfterSignIn(
        const AccountUser(id: 'u1', email: 'laura@example.com'),
      );

      expect(remote?.onboardingDone, isTrue);
      final local = await repository.getProfile();
      expect(local.name, 'Laura G.');
      expect(local.styles, {StylePreference.boho});
      expect(local.favoriteColors, {GarmentColor.navy});
      expect(local.memberSince.toUtc(), DateTime.utc(2026, 1, 2, 10));
    });

    test('errores del servidor se convierten en mensajes', () async {
      final repository = InMemoryAnnieRepository(withDemoData: false);
      final sync = ProfileSync(
        _FakeServer(status: 503).api(() async => 't'),
        repository,
      );
      await expectLater(sync.fetch(), throwsA(isA<ProfileSyncException>()));
    });
  });

  test('los códigos de error de Supabase tienen mensajes en español', () {
    expect(
      authErrorMessage('invalid_credentials', '400'),
      contains('incorrectos'),
    );
    expect(
      authErrorMessage('user_already_exists', '422'),
      contains('Ya existe'),
    );
    expect(authErrorMessage(null, '429'), contains('Demasiados'));
    expect(authErrorMessage('algo_nuevo', '500'), contains('Inténtalo'));
  });

  group('pantallas de cuenta', () {
    Future<(_FakeAuth, _FakeServer, InMemoryAnnieRepository)> pump(
      WidgetTester tester, {
      bool onboarded = true,
      _FakeServer? server,
      List<String?>? switchedTo,
      List<Override> extraOverrides = const [],
    }) async {
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final auth = _FakeAuth();
      addTearDown(auth.dispose);
      final backend = server ?? _FakeServer();
      final repository = InMemoryAnnieRepository(withDemoData: false);
      // Como en la app: la bienvenida completada queda guardada.
      if (onboarded) {
        await repository.setSetting(onboardingDoneSettingKey, 'sí');
      }
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            annieRepositoryProvider.overrideWithValue(repository),
            photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
            weatherServiceProvider.overrideWithValue(_NoWeather()),
            initialOnboardedProvider.overrideWithValue(onboarded),
            authServiceProvider.overrideWithValue(auth),
            annieApiProvider.overrideWithValue(backend.api(auth.accessToken)),
            if (switchedTo != null)
              localSpaceSwitcherProvider.overrideWithValue(
                (userId) async => switchedTo.add(userId),
              ),
            ...extraOverrides,
          ],
          child: const AnnieApp(),
        ),
      );
      await tester.pumpAndSettle();
      return (auth, backend, repository);
    }

    Future<void> fillAndSubmit(
      WidgetTester tester,
      String email,
      String password,
      String button, {
      String? confirm,
    }) async {
      await tester.enterText(find.byType(TextFormField).at(0), email);
      await tester.enterText(find.byType(TextFormField).at(1), password);
      if (confirm != null) {
        await tester.enterText(find.byType(TextFormField).at(2), confirm);
      }
      await tester.tap(find.widgetWithText(FilledButton, button));
      await tester.pumpAndSettle();
    }

    testWidgets('sin sesión solo se ve el formulario de acceso', (
      tester,
    ) async {
      await pump(tester);

      expect(find.text('Hola de nuevo'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Iniciar sesión'), findsOne);
      expect(find.text('Perfil'), findsNothing);
      expect(find.text('Te damos la bienvenida a ANNIE'), findsNothing);
    });

    testWidgets('iniciar sesión entra a la app y cerrar sesión vuelve al '
        'formulario', (tester) async {
      final (_, server, _) = await pump(tester);

      await fillAndSubmit(
        tester,
        'laura@example.com',
        'secreta123',
        'Iniciar sesión',
      );

      expect(find.text('Hola de nuevo'), findsNothing);
      expect(server.profile, isNotNull);
      await tester.tap(find.text('Perfil').last);
      await tester.pumpAndSettle();
      // En la tarjeta de cuenta y, ya sincronizado, en el perfil.
      expect(find.text('laura@example.com'), findsNWidgets(2));

      await tester.tap(find.widgetWithText(OutlinedButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
      await tester.pumpAndSettle();
      expect(find.text('Hola de nuevo'), findsOneWidget);
      expect(find.text('Perfil'), findsNothing);
    });

    testWidgets('al iniciar sesión usa los datos locales de esa cuenta', (
      tester,
    ) async {
      final switchedTo = <String?>[];
      await pump(tester, switchedTo: switchedTo);

      await fillAndSubmit(
        tester,
        'laura@example.com',
        'secreta123',
        'Iniciar sesión',
      );

      expect(switchedTo, ['u1']);
    });

    testWidgets('no muestra la app hasta tener los datos de la cuenta', (
      tester,
    ) async {
      final opened = Completer<void>();
      final requested = <String?>[];
      await pump(
        tester,
        extraOverrides: [
          localSpaceOwnerProvider.overrideWith(
            (ref) => (userId: ref.watch(_ownerProvider)),
          ),
          localSpaceSwitcherProvider.overrideWith(
            (ref) => (userId) async {
              requested.add(userId);
              await opened.future;
              ref.read(_ownerProvider.notifier).set(userId);
            },
          ),
        ],
      );

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'laura@example.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'secreta123');
      await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }

      // Con sesión, pero los datos abiertos aún son de otra cuenta.
      expect(find.byType(AuthLoadingScreen), findsOneWidget);
      expect(find.text('Perfil'), findsNothing);
      expect(requested, contains('u1'));

      opened.complete();
      await tester.pumpAndSettle();
      expect(find.byType(AuthLoadingScreen), findsNothing);
      expect(find.text('Perfil'), findsWidgets);
    });

    testWidgets('contraseña incorrecta muestra el error y no entra', (
      tester,
    ) async {
      await pump(tester);

      await fillAndSubmit(
        tester,
        'laura@example.com',
        'mala',
        'Iniciar sesión',
      );

      expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
      expect(find.text('Hola de nuevo'), findsOneWidget);
    });

    testWidgets('el registro valida la contraseña y avisa si hay que '
        'confirmar el correo', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Regístrate'));
      await tester.pumpAndSettle();

      await fillAndSubmit(
        tester,
        'nueva@example.com',
        'corta',
        'Crear cuenta',
        confirm: 'corta',
      );
      expect(find.text('Usa al menos 8 caracteres.'), findsOneWidget);

      await fillAndSubmit(
        tester,
        'nueva@example.com',
        'suficiente123',
        'Crear cuenta',
        confirm: 'otra-cosa',
      );
      expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);

      await fillAndSubmit(
        tester,
        'nueva@example.com',
        'suficiente123',
        'Crear cuenta',
        confirm: 'suficiente123',
      );
      expect(find.textContaining('Te enviamos un correo'), findsOneWidget);
      expect(find.text('Hola de nuevo'), findsOneWidget);
    });

    testWidgets('si falla la sincronización la sesión sigue iniciada', (
      tester,
    ) async {
      await pump(tester, server: _FakeServer(status: 503));
      await fillAndSubmit(
        tester,
        'laura@example.com',
        'secreta123',
        'Iniciar sesión',
      );
      expect(
        find.textContaining('servidor de cuentas no está disponible'),
        findsOneWidget,
      );
      expect(find.text('Hola de nuevo'), findsNothing);
    });

    testWidgets('cuenta nueva pasa a la bienvenida tras iniciar sesión', (
      tester,
    ) async {
      await pump(tester, onboarded: false);
      await fillAndSubmit(
        tester,
        'laura@example.com',
        'secreta123',
        'Iniciar sesión',
      );
      expect(find.text('Te damos la bienvenida a ANNIE'), findsOneWidget);
    });

    testWidgets('quien ya tiene cuenta se salta la bienvenida', (tester) async {
      final server = _FakeServer()
        ..profile = {
          'name': 'Laura',
          'member_since': '2026-01-02T10:00:00Z',
          'styles': ['classic'],
          'favorite_colors': [],
          'onboarding_done': true,
        };
      await pump(tester, onboarded: false, server: server);

      await fillAndSubmit(
        tester,
        'laura@example.com',
        'secreta123',
        'Iniciar sesión',
      );

      // Ya no está la bienvenida: se ve la app.
      expect(find.text('Te damos la bienvenida a ANNIE'), findsNothing);
      expect(find.text('Perfil'), findsWidgets);
    });

    testWidgets('sin Supabase no aparece la tarjeta de cuenta', (tester) async {
      tester.view
        ..physicalSize = const Size(800, 3000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            annieRepositoryProvider.overrideWithValue(
              InMemoryAnnieRepository(),
            ),
            photoStoreProvider.overrideWithValue(MemoryPhotoStore()),
            weatherServiceProvider.overrideWithValue(_NoWeather()),
          ],
          child: const AnnieApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Perfil').last);
      await tester.pumpAndSettle();
      expect(find.text('Cerrar sesión'), findsNothing);
    });
  });
}

/// Backend falso con `GET/PUT /me`.
class _FakeServer {
  _FakeServer({this.status = 200});

  final int status;
  Map<String, Object?>? profile;
  String? lastAuthorization;

  AnnieApi api(Future<String?> Function() token) => AnnieApi(
    baseUrl: 'http://api.test/api/v1',
    accessToken: token,
    request: (method, uri, {headers = const {}, jsonBody}) async {
      lastAuthorization = headers['Authorization'];
      if (status != 200) return HttpTextResponse(status, '{}');
      if (uri.path != '/api/v1/me') return const HttpTextResponse(404, '{}');
      if (method == 'PUT') {
        profile = jsonDecode(jsonBody!) as Map<String, Object?>;
        return HttpTextResponse(200, jsonEncode(profile));
      }
      final current = profile;
      return current == null
          ? const HttpTextResponse(404, '{}')
          : HttpTextResponse(200, jsonEncode(current));
    },
  );
}

class _FakeAuth implements AuthService {
  final _changes = StreamController<AccountUser?>.broadcast();
  AccountUser? _user;

  void dispose() => _changes.close();

  @override
  AccountUser? get currentUser => _user;

  @override
  Stream<AccountUser?> get userChanges => _changes.stream;

  @override
  Future<String?> accessToken() async => _user == null ? null : 'token';

  @override
  Future<AccountUser> signIn(String email, String password) async {
    if (password != 'secreta123') {
      throw AuthFailure(authErrorMessage('invalid_credentials', '400'));
    }
    _user = AccountUser(id: 'u1', email: email);
    _changes.add(_user);
    return _user!;
  }

  @override
  Future<SignUpOutcome> signUp(String email, String password) async =>
      SignUpOutcome.confirmEmail;

  @override
  Future<void> signOut() async {
    _user = null;
    _changes.add(null);
  }
}

class _NoWeather implements WeatherService {
  @override
  Future<List<WeatherCity>> searchCities(String query) async => const [];

  @override
  Future<DayForecast> todayForecast(WeatherCity city) =>
      Completer<DayForecast>().future;
}

/// Dueño de los datos locales en la prueba de cambio de cuenta.
final _ownerProvider = NotifierProvider<_Owner, String?>(_Owner.new);

class _Owner extends Notifier<String?> {
  @override
  String? build() => 'otra-cuenta';

  void set(String? userId) => state = userId;
}
