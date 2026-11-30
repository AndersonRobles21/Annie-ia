import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/outfits/domain/outfit.dart';
import '../../features/wardrobe/domain/garment.dart';
import '../data/annie_catalog.dart';
import '../theme/app_theme.dart';

class GarmentMedia extends StatelessWidget {
  const GarmentMedia({
    super.key,
    required this.garment,
    this.square = false,
    this.semanticLabel,
  });

  final Garment garment;
  final bool square;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sourceColor = garment.colors.first.value;
    final background = Color.lerp(
      theme.colorScheme.surfaceContainer,
      sourceColor,
      theme.brightness == Brightness.dark ? 0.2 : 0.24,
    )!;
    final image = garment.photoBytes;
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
              ? Image.memory(
                  image,
                  fit: BoxFit.cover,
                  semanticLabel: semanticLabel ?? garment.name,
                  errorBuilder: (context, error, stackTrace) => GarmentArt(
                    type: garment.type,
                    color: sourceColor,
                  ),
                )
              : GarmentArt(type: garment.type, color: sourceColor),
        ),
      ),
    );
  }
}

class GarmentArt extends StatelessWidget {
  const GarmentArt({super.key, required this.type, required this.color});

  final GarmentType type;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: CustomPaint(
        painter: _GarmentPainter(type, color),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _GarmentPainter extends CustomPainter {
  const _GarmentPainter(this.type, this.color);

  final GarmentType type;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width, size.height) / 200;
    canvas.save();
    canvas.translate((size.width - 200 * scale) / 2, (size.height - 200 * scale) / 2);
    canvas.scale(scale);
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
      GarmentType.tshirt || GarmentType.shirt || GarmentType.sweater ||
      GarmentType.blouse || GarmentType.blazer || GarmentType.coat =>
        _topPath(type),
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
        canvas.drawLine(Offset(x, 44), Offset(100 + (x - 100) * 1.35, 166), detail);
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

class GarmentCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = Theme.of(context).extension<AnnieColors>()!;
    return Semantics(
      button: true,
      label: '${garment.name}, ${garment.category.label}, ${garment.colors.first.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Material(
                    color: colors.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onTap,
                      child: GarmentMedia(garment: garment),
                    ),
                  ),
                ),
                Positioned(
                  top: AppSpacing.sm,
                  right: AppSpacing.sm,
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.9),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: onFavorite,
                      tooltip: garment.favorite
                          ? 'Quitar de favoritos'
                          : 'Agregar a favoritos',
                      icon: Icon(
                        garment.favorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: garment.favorite
                            ? palette.favorite
                            : colors.onSurface,
                        size: 20,
                      ),
                      constraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            garment.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${garment.category.shortLabel} · ${garment.colors.first.label}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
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
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = 3.0;
            final halfWidth = constraints.maxWidth / 2;
            final halfHeight = constraints.maxHeight / 2;
            Widget tile(int index, {required double left, required double top, required double right, required double bottom}) {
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
                  child: GarmentMedia(
                    garment: shown[index],
                    square: true,
                  ),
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
                ..add(tile(1, left: halfWidth, top: 0, right: 0, bottom: halfHeight))
                ..add(tile(2, left: halfWidth, top: halfHeight, right: 0, bottom: 0));
            } else {
              cells
                ..add(tile(0, left: 0, top: 0, right: halfWidth, bottom: halfHeight))
                ..add(tile(1, left: halfWidth, top: 0, right: 0, bottom: halfHeight))
                ..add(tile(2, left: 0, top: halfHeight, right: halfWidth, bottom: 0))
                ..add(tile(3, left: halfWidth, top: halfHeight, right: 0, bottom: 0));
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
    final colors = Theme.of(context).colorScheme;
    final palette = Theme.of(context).extension<AnnieColors>()!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: Material(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onTap,
                    child: OutfitCollage(garments: garments),
                  ),
                ),
              ),
              Positioned(
                top: AppSpacing.sm,
                right: AppSpacing.sm,
                child: Material(
                  color: colors.surface.withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: IconButton(
                    onPressed: onFavorite,
                    tooltip: outfit.favorite
                        ? 'Quitar de favoritos'
                        : 'Agregar a favoritos',
                    icon: Icon(
                      outfit.favorite ? Icons.favorite : Icons.favorite_border,
                      color: outfit.favorite ? palette.favorite : colors.onSurface,
                      size: 20,
                    ),
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          outfit.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          '${outfit.occasion.label} · ${garments.length} prendas',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
