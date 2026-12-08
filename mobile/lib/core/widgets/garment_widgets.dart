import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/outfits/domain/outfit.dart';
import '../../features/outfits/domain/outfit_calendar.dart';
import '../../features/wardrobe/domain/garment.dart';
import '../data/annie_catalog.dart';
import '../data/annie_providers.dart';
import '../theme/app_theme.dart';

class GarmentMedia extends ConsumerWidget {
  const GarmentMedia({
    super.key,
    required this.garment,
    this.square = false,
    this.fullSize = false,
    this.semanticLabel,
  });

  final Garment garment;
  final bool square;

  /// Usa la variante de detalle; por defecto se usa la miniatura, que basta
  /// para cuadrículas y listas y consume mucha menos memoria.
  final bool fullSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sourceColor = garment.colors.first.value;
    final background = Color.lerp(
      theme.colorScheme.surfaceContainer,
      sourceColor,
      theme.brightness == Brightness.dark ? 0.2 : 0.24,
    )!;
    final photo = garment.photo;
    final image = photo == null
        ? null
        : ref
              .watch(photoStoreProvider)
              .imageFor(fullSize ? photo.displayPath : photo.thumbPath);
    return AspectRatio(
      aspectRatio: square ? 1 : 4 / 5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.65),
              radius: 1.2,
              colors: [
                Color.lerp(background, theme.colorScheme.surface, 0.45)!,
                background,
              ],
            ),
          ),
          child: image != null
              ? LayoutBuilder(
                  builder: (context, constraints) {
                    // Decodifica la foto al tamaño en pantalla y no al del
                    // archivo: menos memoria y decodificación más rápida.
                    final dpr = MediaQuery.devicePixelRatioOf(context);
                    final width = constraints.maxWidth.isFinite
                        ? (constraints.maxWidth * dpr).round()
                        : null;
                    return Image(
                      image: ResizeImage.resizeIfNeeded(width, null, image),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      semanticLabel: semanticLabel ?? garment.name,
                      frameBuilder: _fadeIn,
                      errorBuilder: (context, error, stackTrace) =>
                          GarmentArt(type: garment.type, color: sourceColor),
                    );
                  },
                )
              : GarmentArt(type: garment.type, color: sourceColor),
        ),
      ),
    );
  }
}

/// Aparece suave al terminar de cargar; si ya estaba en caché se muestra sin
/// animación.
Widget _fadeIn(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded) return child;
  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: const Duration(milliseconds: 180),
    curve: Curves.easeOut,
    child: child,
  );
}

class GarmentArt extends StatelessWidget {
  const GarmentArt({
    super.key,
    required this.type,
    required this.color,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.stretch = false,
  });

  final GarmentType type;
  final Color color;
  final EdgeInsets padding;

  /// Ocupa todo el espacio aunque deforme el dibujo (para el maniquí, donde
  /// cada prenda debe cubrir su parte del cuerpo).
  final bool stretch;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: CustomPaint(
        painter: _GarmentPainter(type, color, stretch: stretch),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GarmentPainter extends CustomPainter {
  const _GarmentPainter(this.type, this.color, {this.stretch = false});

  final GarmentType type;
  final Color color;
  final bool stretch;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 200;
    canvas.save();
    if (stretch) {
      canvas.scale(size.width / 200, size.height / 200);
    } else {
      canvas.translate(
        (size.width - 200 * scale) / 2,
        (size.height - 200 * scale) / 2,
      );
      canvas.scale(scale);
    }
    final strokeColor = Color.lerp(color, Colors.black, 0.38)!;
    final fill = Paint()..color = color;
    final outline = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final detail = Paint()
      ..color = color.computeLuminance() > 0.55
          ? const Color(0x55301D38)
          : const Color(0x55FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final path = switch (type) {
      GarmentType.tshirt ||
      GarmentType.shirt ||
      GarmentType.sweater ||
      GarmentType.blouse ||
      GarmentType.blazer ||
      GarmentType.coat => _topPath(type),
      GarmentType.pants || GarmentType.jeans => _pantsPath(),
      GarmentType.skirt => _skirtPath(),
      GarmentType.dress => _dressPath(),
      GarmentType.sneakers || GarmentType.boots => _shoePath(type),
      GarmentType.bag => _bagPath(),
      GarmentType.scarf => _scarfPath(),
    };

    if (type == GarmentType.sneakers || type == GarmentType.boots) {
      _drawShoes(canvas, type, fill, outline, detail);
    } else {
      canvas.drawPath(path, fill);
      canvas.drawPath(path, outline);
      _drawDetails(canvas, type, detail, strokeColor);
    }
    canvas.restore();
  }

  Path _topPath(GarmentType type) {
    final path = Path();
    if (type == GarmentType.coat) {
      path
        ..moveTo(70, 18)
        ..lineTo(130, 18)
        ..lineTo(162, 38)
        ..lineTo(178, 155)
        ..lineTo(154, 160)
        ..lineTo(148, 88)
        ..lineTo(150, 182)
        ..lineTo(50, 182)
        ..lineTo(52, 88)
        ..lineTo(46, 160)
        ..lineTo(22, 155)
        ..lineTo(38, 38)
        ..close();
    } else if (type == GarmentType.blazer) {
      path
        ..moveTo(72, 24)
        ..lineTo(128, 24)
        ..lineTo(158, 42)
        ..lineTo(172, 155)
        ..lineTo(150, 160)
        ..lineTo(144, 84)
        ..lineTo(144, 180)
        ..lineTo(56, 180)
        ..lineTo(56, 84)
        ..lineTo(50, 160)
        ..lineTo(28, 155)
        ..lineTo(42, 42)
        ..close();
    } else {
      path
        ..moveTo(72, 30)
        ..cubicTo(84, 40, 116, 40, 128, 30)
        ..lineTo(158, 44)
        ..lineTo(178, 78)
        ..lineTo(154, 92)
        ..lineTo(146, 82)
        ..lineTo(146, 174)
        ..quadraticBezierTo(146, 180, 140, 180)
        ..lineTo(60, 180)
        ..quadraticBezierTo(54, 180, 54, 174)
        ..lineTo(54, 82)
        ..lineTo(46, 92)
        ..lineTo(22, 78)
        ..lineTo(42, 44)
        ..close();
    }
    return path;
  }

  Path _pantsPath() => Path()
    ..moveTo(64, 22)
    ..lineTo(136, 22)
    ..lineTo(142, 182)
    ..lineTo(110, 182)
    ..lineTo(100, 74)
    ..lineTo(90, 182)
    ..lineTo(58, 182)
    ..close();

  Path _skirtPath() => Path()
    ..moveTo(70, 30)
    ..lineTo(130, 30)
    ..lineTo(158, 172)
    ..lineTo(42, 172)
    ..close();

  Path _dressPath() => Path()
    ..moveTo(82, 20)
    ..lineTo(118, 20)
    ..lineTo(124, 62)
    ..lineTo(116, 92)
    ..lineTo(156, 180)
    ..lineTo(44, 180)
    ..lineTo(84, 92)
    ..lineTo(76, 62)
    ..close();

  Path _shoePath(GarmentType type) {
    if (type == GarmentType.boots) {
      return Path()
        ..moveTo(40, 36)
        ..lineTo(84, 36)
        ..lineTo(86, 104)
        ..lineTo(140, 118)
        ..quadraticBezierTo(158, 124, 158, 140)
        ..lineTo(158, 150)
        ..lineTo(40, 150)
        ..close();
    }
    return Path()
      ..moveTo(24, 120)
      ..lineTo(28, 98)
      ..lineTo(52, 92)
      ..lineTo(72, 108)
      ..lineTo(106, 114)
      ..lineTo(142, 126)
      ..quadraticBezierTo(154, 132, 154, 146)
      ..lineTo(26, 146)
      ..close();
  }

  Path _bagPath() => Path()
    ..moveTo(40, 82)
    ..lineTo(160, 82)
    ..lineTo(170, 170)
    ..quadraticBezierTo(170, 180, 160, 180)
    ..lineTo(40, 180)
    ..quadraticBezierTo(30, 180, 30, 170)
    ..close();

  Path _scarfPath() => Path()
    ..moveTo(58, 44)
    ..cubicTo(58, 20, 142, 20, 142, 44)
    ..cubicTo(142, 68, 122, 78, 100, 78)
    ..cubicTo(78, 78, 58, 68, 58, 44)
    ..moveTo(74, 44)
    ..cubicTo(78, 32, 122, 32, 126, 44)
    ..cubicTo(122, 58, 112, 62, 100, 62)
    ..cubicTo(88, 62, 78, 58, 74, 44)
    ..moveTo(74, 64)
    ..lineTo(98, 72)
    ..lineTo(90, 168)
    ..lineTo(62, 168)
    ..close();

  void _drawDetails(
    Canvas canvas,
    GarmentType type,
    Paint detail,
    Color strokeColor,
  ) {
    if (type == GarmentType.tshirt || type == GarmentType.sweater) {
      final neck = Path()
        ..moveTo(80, 32)
        ..quadraticBezierTo(100, 54, 120, 32);
      canvas.drawPath(neck, detail..strokeWidth = 3);
    }
    if (type == GarmentType.shirt || type == GarmentType.blouse) {
      canvas.drawLine(const Offset(100, 48), const Offset(100, 176), detail);
      final buttons = Paint()..color = strokeColor;
      for (var y = 72.0; y <= 160; y += 24) {
        canvas.drawCircle(Offset(104, y), 2.5, buttons);
      }
    }
    if (type == GarmentType.pants || type == GarmentType.jeans) {
      canvas.drawLine(const Offset(100, 40), const Offset(100, 70), detail);
      canvas.drawLine(const Offset(76, 42), const Offset(72, 174), detail);
      canvas.drawLine(const Offset(124, 42), const Offset(128, 174), detail);
    }
    if (type == GarmentType.skirt) {
      for (var x = 80.0; x <= 120; x += 10) {
        canvas.drawLine(
          Offset(x, 44),
          Offset(100 + (x - 100) * 1.35, 166),
          detail,
        );
      }
    }
    if (type == GarmentType.dress) {
      canvas.drawLine(const Offset(86, 96), const Offset(114, 96), detail);
      canvas.drawLine(const Offset(92, 102), const Offset(76, 174), detail);
      canvas.drawLine(const Offset(108, 102), const Offset(124, 174), detail);
    }
    if (type == GarmentType.blazer || type == GarmentType.coat) {
      final lapel = Paint()
        ..color = Color.lerp(strokeColor, color, 0.35)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawLine(const Offset(84, 28), const Offset(100, 76), lapel);
      canvas.drawLine(const Offset(116, 28), const Offset(100, 76), lapel);
      canvas.drawLine(const Offset(100, 76), const Offset(100, 176), detail);
    }
    if (type == GarmentType.bag) {
      final handle = Path()
        ..moveTo(70, 86)
        ..cubicTo(70, 40, 130, 40, 130, 86);
      canvas.drawPath(handle, detail..strokeWidth = 7);
      canvas.drawCircle(
        const Offset(100, 124),
        5,
        Paint()..color = const Color(0xFFE7C985),
      );
    }
    if (type == GarmentType.scarf) {
      canvas.drawOval(
        const Rect.fromLTWH(88, 62, 24, 18),
        Paint()..color = Color.lerp(color, Colors.black, 0.14)!,
      );
    }
  }

  void _drawShoes(
    Canvas canvas,
    GarmentType type,
    Paint fill,
    Paint outline,
    Paint detail,
  ) {
    if (type == GarmentType.boots) {
      canvas.drawPath(_shoePath(type), fill);
      canvas.drawPath(_shoePath(type), outline);
      canvas.drawPath(_shoePath(type).shift(const Offset(38, 24)), fill);
      canvas.drawPath(_shoePath(type).shift(const Offset(38, 24)), outline);
      canvas.drawLine(const Offset(82, 46), const Offset(82, 100), detail);
    } else {
      canvas.drawPath(_shoePath(type).shift(const Offset(24, -18)), fill);
      canvas.drawPath(_shoePath(type).shift(const Offset(24, -18)), outline);
      canvas.drawPath(_shoePath(type).shift(const Offset(-6, 12)), fill);
      canvas.drawPath(_shoePath(type).shift(const Offset(-6, 12)), outline);
      canvas.drawLine(const Offset(62, 104), const Offset(88, 114), detail);
      canvas.drawLine(const Offset(82, 102), const Offset(102, 114), detail);
    }
  }

  @override
  bool shouldRepaint(_GarmentPainter oldDelegate) =>
      oldDelegate.type != type || oldDelegate.color != color;
}

class GarmentCard extends ConsumerWidget {
  const GarmentCard({
    super.key,
    required this.garment,
    required this.onTap,
    required this.onFavorite,
  });

  final Garment garment;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = Theme.of(context).extension<AnnieColors>()!;
    final forgotten = forgottenDays(
      garment,
      ref.watch(garmentUsageProvider)[garment.id],
      CalendarDay.today(),
    );
    // Prioridad del subtítulo: estado (no disponible) > olvidada > detalle.
    final (subtitle, subtitleIcon) = !garment.isAvailable
        ? (garment.status.label, garment.status.icon)
        : forgotten != null
        ? ('Sin usar hace $forgotten días', Icons.hourglass_empty)
        : (
            '${garment.category.shortLabel} · ${garment.colors.first.label}',
            null,
          );
    return Semantics(
      button: true,
      label:
          '${garment.name}, ${garment.category.label}, ${garment.colors.first.label}',
      child: _SoftCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: GarmentMedia(garment: garment),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm + 2,
                    right: AppSpacing.sm + 2,
                    child: _FavoriteButton(
                      favorite: garment.favorite,
                      onPressed: onFavorite,
                      color: palette.favorite,
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.sm + 4,
                    bottom: AppSpacing.sm + 4,
                    child: _ColorDots(
                      colors: [for (final c in garment.colors) c.value],
                    ),
                  ),
                ],
              ),
            ),
            _CardCaption(
              onTap: onTap,
              title: garment.name,
              subtitle: subtitle,
              subtitleIcon: subtitleIcon,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta blanca redondeada con sombra suave que responde al toque.
class _SoftCard extends StatelessWidget {
  const _SoftCard({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: AppShadows.soft(context),
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          side: dark
              ? BorderSide(color: scheme.outlineVariant)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.favorite,
    required this.onPressed,
    required this.color,
  });

  final bool favorite;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: favorite ? color : scheme.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      elevation: 2,
      shadowColor: Colors.black26,
      child: IconButton(
        onPressed: onPressed,
        tooltip: favorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            favorite ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(favorite),
            color: favorite ? Colors.white : scheme.onSurface,
            size: 19,
          ),
        ),
        constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      ),
    );
  }
}

/// Puntos con los colores de la prenda o del outfit.
class _ColorDots extends StatelessWidget {
  const _ColorDots({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final shown = colors.toSet().take(5).toList();
    if (shown.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest
            .withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < shown.length; i++)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 3),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: shown[i],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.black.withValues(alpha: 0.12),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nombre y descripción bajo una tarjeta; tocarlos abre lo mismo que la
/// imagen, para que toda la tarjeta responda al toque.
class _CardCaption extends StatelessWidget {
  const _CardCaption({
    required this.onTap,
    required this.title,
    required this.subtitle,
    this.subtitleIcon,
  });

  final VoidCallback onTap;
  final String title;
  final String subtitle;
  final IconData? subtitleIcon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final subtitleStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: subtitleIcon == null ? colors.onSurfaceVariant : colors.tertiary,
    );
    return InkWell(
      onTap: onTap,
      excludeFromSemantics: true,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.regular,
          AppSpacing.xs,
          AppSpacing.regular,
          AppSpacing.regular,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                if (subtitleIcon != null) ...[
                  Icon(subtitleIcon, size: 14, color: subtitleStyle?.color),
                  const SizedBox(width: AppSpacing.xs),
                ],
                Expanded(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: subtitleStyle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class OutfitCollage extends StatelessWidget {
  const OutfitCollage({
    super.key,
    required this.garments,
    this.aspectRatio = 1,
  });

  final List<Garment> garments;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    if (garments.isEmpty) {
      return AspectRatio(
        aspectRatio: aspectRatio,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: const Icon(Icons.checkroom_outlined, size: 36),
        ),
      );
    }
    final shown = garments.take(4).toList();
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.lg + 2),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = 2.5;
            final halfWidth = constraints.maxWidth / 2;
            final halfHeight = constraints.maxHeight / 2;
            Widget tile(
              int index, {
              required double left,
              required double top,
              required double right,
              required double bottom,
            }) {
              return Positioned(
                left: left,
                top: top,
                right: right,
                bottom: bottom,
                child: Padding(
                  padding: EdgeInsets.only(
                    left: left == 0 ? 0 : gap,
                    top: top == 0 ? 0 : gap,
                    right: right == 0 ? 0 : gap,
                    bottom: bottom == 0 ? 0 : gap,
                  ),
                  child: GarmentMedia(garment: shown[index], square: true),
                ),
              );
            }

            final cells = <Widget>[];
            if (shown.length == 1) {
              cells.add(tile(0, left: 0, top: 0, right: 0, bottom: 0));
            } else if (shown.length == 2) {
              cells
                ..add(tile(0, left: 0, top: 0, right: halfWidth, bottom: 0))
                ..add(tile(1, left: halfWidth, top: 0, right: 0, bottom: 0));
            } else if (shown.length == 3) {
              cells
                ..add(tile(0, left: 0, top: 0, right: halfWidth, bottom: 0))
                ..add(
                  tile(
                    1,
                    left: halfWidth,
                    top: 0,
                    right: 0,
                    bottom: halfHeight,
                  ),
                )
                ..add(
                  tile(
                    2,
                    left: halfWidth,
                    top: halfHeight,
                    right: 0,
                    bottom: 0,
                  ),
                );
            } else {
              cells
                ..add(
                  tile(
                    0,
                    left: 0,
                    top: 0,
                    right: halfWidth,
                    bottom: halfHeight,
                  ),
                )
                ..add(
                  tile(
                    1,
                    left: halfWidth,
                    top: 0,
                    right: 0,
                    bottom: halfHeight,
                  ),
                )
                ..add(
                  tile(
                    2,
                    left: 0,
                    top: halfHeight,
                    right: halfWidth,
                    bottom: 0,
                  ),
                )
                ..add(
                  tile(
                    3,
                    left: halfWidth,
                    top: halfHeight,
                    right: 0,
                    bottom: 0,
                  ),
                );
            }
            if (garments.length > 4) {
              cells.add(
                Positioned(
                  right: 0,
                  bottom: 0,
                  width: halfWidth,
                  height: halfHeight,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 3, top: 3),
                    child: ColoredBox(
                      color: Theme.of(context).colorScheme.surfaceContainerHigh,
                      child: Center(
                        child: Text(
                          '+${garments.length - 3}',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
            return Stack(clipBehavior: Clip.hardEdge, children: cells);
          },
        ),
      ),
    );
  }
}

class OutfitCard extends StatelessWidget {
  const OutfitCard({
    super.key,
    required this.outfit,
    required this.garments,
    required this.onTap,
    required this.onFavorite,
  });

  final Outfit outfit;
  final List<Garment> garments;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = theme.extension<AnnieColors>()!;
    return Semantics(
      button: true,
      label:
          '${outfit.name}, ${outfit.occasion.label}, '
          '${garments.length} prendas',
      child: _SoftCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: OutfitCollage(garments: garments),
                    ),
                  ),
                  Positioned(
                    top: AppSpacing.sm + 2,
                    right: AppSpacing.sm + 2,
                    child: _FavoriteButton(
                      favorite: outfit.favorite,
                      onPressed: onFavorite,
                      color: palette.favorite,
                    ),
                  ),
                  if (outfit.origin == OutfitOrigin.recommended)
                    Positioned(
                      top: AppSpacing.sm + 4,
                      left: AppSpacing.sm + 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 12,
                              color: theme.colorScheme.onPrimary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'ANNIE',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontSize: 10,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    left: AppSpacing.sm + 4,
                    bottom: AppSpacing.sm + 4,
                    child: _ColorDots(
                      colors: [for (final g in garments) g.colors.first.value],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.regular,
                AppSpacing.xs,
                AppSpacing.regular,
                AppSpacing.regular,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    outfit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Icon(
                        _occasionIcon(outfit.occasion),
                        size: 14,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${outfit.occasion.label} · ${garments.length} '
                          '${garments.length == 1 ? 'prenda' : 'prendas'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (outfit.rating > 0) ...[
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: palette.rating,
                        ),
                        Text(
                          '${outfit.rating}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            letterSpacing: 0,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _occasionIcon(Occasion occasion) => switch (occasion) {
  Occasion.casual => Icons.local_cafe_outlined,
  Occasion.work => Icons.work_outline,
  Occasion.formal => Icons.diamond_outlined,
  Occasion.party => Icons.celebration_outlined,
  Occasion.sport => Icons.directions_run,
};
