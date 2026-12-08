import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/annie_widgets.dart';
import '../account_providers.dart';

enum _Mode { signIn, signUp }

/// Pantalla obligatoria de acceso: sin sesión no se entra a la app.
/// `AppHome` la muestra mientras no haya cuenta y la quita sola en cuanto
/// la sesión se inicia.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  static const minPasswordLength = 8;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  var _mode = _Mode.signIn;
  var _busy = false;
  var _showPassword = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _info = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(accountActionsProvider);
    try {
      final result = _mode == _Mode.signIn
          ? await actions.signIn(_email.text, _password.text)
          : await actions.signUp(_email.text, _password.text);
      if (result.confirmEmail) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _mode = _Mode.signIn;
          _password.clear();
          _confirm.clear();
          _info =
              'Te enviamos un correo para confirmar la cuenta. Ábrelo y '
              'luego inicia sesión aquí.';
        });
        return;
      }
      // Con la sesión iniciada, AppHome reemplaza esta pantalla por la app.
      if (result.syncWarning != null) {
        messenger.showSnackBar(
          SnackBar(content: Text('Sesión iniciada. ${result.syncWarning}')),
        );
      }
    } on AuthFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = failure.message;
      });
    }
  }

  void _switchMode() => setState(() {
    _mode = _mode == _Mode.signIn ? _Mode.signUp : _Mode.signIn;
    _error = null;
    _info = null;
    _confirm.clear();
    _form.currentState?.reset();
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final signUp = _mode == _Mode.signUp;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              children: [
                _AuthHero(height: constraints.maxHeight * 0.36),
                Transform.translate(
                  offset: const Offset(0, -AppSpacing.xxxl),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 440),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: _card(context, signUp),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(BuildContext context, bool signUp) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        boxShadow: AppShadows.soft(context),
      ),
      child: AutofillGroup(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                signUp ? 'Crea tu cuenta' : 'Hola de nuevo',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                signUp
                    ? 'Regístrate con tu correo para empezar a usar ANNIE.'
                    : 'Inicia sesión para entrar a tu armario.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              TextFormField(
                controller: _email,
                enabled: !_busy,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Correo',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
                    return 'Escribe un correo válido.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _password,
                enabled: !_busy,
                obscureText: !_showPassword,
                autofillHints: [
                  signUp ? AutofillHints.newPassword : AutofillHints.password,
                ],
                textInputAction: signUp
                    ? TextInputAction.next
                    : TextInputAction.done,
                onFieldSubmitted: signUp ? null : (_) => _submit(),
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  helperText: signUp
                      ? 'Al menos $minPasswordLength caracteres.'
                      : null,
                  suffixIcon: IconButton(
                    tooltip: _showPassword
                        ? 'Ocultar contraseña'
                        : 'Mostrar contraseña',
                    onPressed: () =>
                        setState(() => _showPassword = !_showPassword),
                    icon: Icon(
                      _showPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  final password = value ?? '';
                  if (password.isEmpty) return 'Escribe tu contraseña.';
                  if (signUp && password.length < minPasswordLength) {
                    return 'Usa al menos $minPasswordLength caracteres.';
                  }
                  return null;
                },
              ),
              if (signUp) ...[
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _confirm,
                  enabled: !_busy,
                  obscureText: !_showPassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Repite la contraseña',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                  validator: (value) => value != _password.text
                      ? 'Las contraseñas no coinciden.'
                      : null,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _ErrorBanner(message: _error!),
              ],
              if (_info != null) ...[
                const SizedBox(height: AppSpacing.md),
                AnnieNotice(
                  message: _info!,
                  icon: Icons.mark_email_read_outlined,
                ),
              ],
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        )
                      : Text(signUp ? 'Crear cuenta' : 'Iniciar sesión'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    signUp ? '¿Ya tienes cuenta?' : '¿No tienes cuenta?',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: _busy ? null : _switchMode,
                    child: Text(signUp ? 'Inicia sesión' : 'Regístrate'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cabecera con la marca sobre el degradado de ANNIE.
class _AuthHero extends StatelessWidget {
  const _AuthHero({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: height.clamp(240, 360)),
      decoration: BoxDecoration(gradient: AppGradients.heroFor(context)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(right: -50, top: -60, child: _Bubble(size: 200)),
          const Positioned(left: -40, bottom: -30, child: _Bubble(size: 140)),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xxxl + AppSpacing.xl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AnnieLogoMark(),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'ANNIE',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      letterSpacing: 6,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Tu armario inteligente',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo circular de ANNIE (gancho de ropa).
class AnnieLogoMark extends StatelessWidget {
  const AnnieLogoMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.18),
      border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
    ),
    child: Icon(Icons.checkroom_rounded, color: Colors.white, size: size * 0.5),
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.1),
    ),
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.regular),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: scheme.error, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mientras se lee la sesión guardada al abrir la app.
class AuthLoadingScreen extends StatelessWidget {
  const AuthLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: BoxDecoration(gradient: AppGradients.heroFor(context)),
      alignment: Alignment.center,
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnnieLogoMark(size: 88),
          SizedBox(height: AppSpacing.xl),
          SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: Colors.white,
            ),
          ),
        ],
      ),
    ),
  );
}
