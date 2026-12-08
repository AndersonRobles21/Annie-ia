import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/avatar_look.dart';
import '../domain/avatar_style.dart';
import 'avatar_view.dart';

/// Abre el avatar a pantalla completa para verlo de cerca.
Future<void> showAvatarZoom(
  BuildContext context, {
  required AvatarStyle style,
  required AvatarLook look,
  required AvatarPose pose,
  bool startOnFace = false,
}) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => AvatarZoomScreen(
      style: style,
      look: look,
      pose: pose,
      startOnFace: startOnFace,
    ),
  ),
);

/// Avatar a pantalla completa: se acerca con dos dedos (o la rueda del
/// mouse), con doble toque, o con «Ver cara».
class AvatarZoomScreen extends StatefulWidget {
  const AvatarZoomScreen({
    super.key,
    required this.style,
    required this.look,
    required this.pose,
    this.startOnFace = false,
  });

  final AvatarStyle style;
  final AvatarLook look;
  final AvatarPose pose;
  final bool startOnFace;

  @override
  State<AvatarZoomScreen> createState() => _AvatarZoomScreenState();
}

class _AvatarZoomScreenState extends State<AvatarZoomScreen>
    with SingleTickerProviderStateMixin {
  static const _faceScale = 3.6;

  final _transform = TransformationController();
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  Animation<Matrix4>? _tween;
  Size _viewport = Size.zero;
  Offset? _doubleTapAt;
  bool _initialFocusApplied = false;

  @override
  void initState() {
    super.initState();
    _animation.addListener(() {
      final tween = _tween;
      if (tween != null) _transform.value = tween.value;
    });
  }

  @override
  void dispose() {
    _animation.dispose();
    _transform.dispose();
    super.dispose();
  }

  bool get _zoomed => _transform.value.getMaxScaleOnAxis() > 1.05;

  void _animateTo(Matrix4 target) {
    _tween = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurvedAnimation(parent: _animation, curve: Curves.easeOutCubic));
    _animation.forward(from: 0);
  }

  /// Matriz que agranda [scale] veces y deja [focus] en el centro.
  Matrix4 _focusOn(Offset focus, double scale) {
    final center = _viewport.center(Offset.zero);
    return Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(
      center.dx - focus.dx * scale,
      center.dy - focus.dy * scale,
      0,
    );
  }

  /// Centro de la cara del avatar, en coordenadas de la pantalla sin zoom.
  Offset _faceCenter() {
    final figure = _figureRect();
    // Coordenadas del lienzo del avatar (300 × 520): la cara está en y≈66
    // del dibujo, que la estatura escala desde los pies (y=472) y el largo
    // de piernas sube; luego se baja el margen superior (40).
    final lift = widget.style.proportions[BodySlider.legLength] * 16;
    final y = 40 + 472 + (66 - lift - 472) * widget.style.height.factor;
    return figure.topLeft +
        Offset(figure.width * 0.5, figure.height * (y / 520));
  }

  Rect _figureRect() {
    final height = (_viewport.width / avatarAspectRatio).clamp(
      0.0,
      _viewport.height,
    );
    final size = Size(height * avatarAspectRatio, height);
    return Alignment.center.inscribe(size, Offset.zero & _viewport);
  }

  void _toggleFace() => _animateTo(
    _zoomed ? Matrix4.identity() : _focusOn(_faceCenter(), _faceScale),
  );

  void _onDoubleTap() {
    final at = _doubleTapAt;
    if (_zoomed || at == null) {
      _animateTo(Matrix4.identity());
    } else {
      _animateTo(_focusOn(at, 3));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tu avatar de cerca'),
        actions: [
          ValueListenableBuilder(
            valueListenable: _transform,
            builder: (context, _, _) => TextButton.icon(
              onPressed: _toggleFace,
              icon: Icon(_zoomed ? Icons.zoom_out_map : Icons.face_outlined),
              label: Text(_zoomed ? 'Ver completo' : 'Ver cara'),
            ),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AppGradients.soft(context)),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    _viewport = constraints.biggest;
                    if (widget.startOnFace && !_initialFocusApplied) {
                      _initialFocusApplied = true;
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && _viewport != Size.zero) {
                          _animateTo(_focusOn(_faceCenter(), _faceScale));
                        }
                      });
                    }
                    return GestureDetector(
                      onDoubleTapDown: (d) => _doubleTapAt = d.localPosition,
                      onDoubleTap: _onDoubleTap,
                      child: InteractiveViewer(
                        transformationController: _transform,
                        minScale: 1,
                        maxScale: 8,
                        boundaryMargin: const EdgeInsets.all(40),
                        onInteractionStart: (_) => _animation.stop(),
                        child: SizedBox.fromSize(
                          size: _viewport,
                          child: Center(
                            child: AvatarFigure(
                              look: widget.look,
                              style: widget.style,
                              pose: widget.pose,
                              alive: true,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  'Pellizca o toca dos veces para acercar',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
