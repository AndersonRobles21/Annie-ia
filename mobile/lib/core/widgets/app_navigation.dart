import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

const _destinations = [
  (label: 'Inicio', icon: Icons.home_outlined, selected: Icons.home_rounded),
  (
    label: 'Armario',
    icon: Icons.checkroom_outlined,
    selected: Icons.checkroom_rounded,
  ),
  (
    label: 'Outfits',
    icon: Icons.auto_awesome_outlined,
    selected: Icons.auto_awesome,
  ),
  (label: 'Perfil', icon: Icons.person_outline, selected: Icons.person),
];

class AnnieBottomNavigation extends StatelessWidget {
  const AnnieBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
        border: dark
            ? Border(top: BorderSide(color: colors.outlineVariant))
            : null,
        boxShadow: [
          BoxShadow(
            color: dark
                ? Colors.black.withValues(alpha: 0.4)
                : AppColors.hero.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var index = 0; index < _destinations.length; index++)
                if (index == 2) ...[
                  Expanded(
                    child: _AddNavigationItem(onAdd: onAdd, wide: false),
                  ),
                  Expanded(
                    child: _NavigationDestination(
                      destination: _destinations[index],
                      selected: selectedIndex == index,
                      onTap: () => onSelected(index),
                    ),
                  ),
                ] else
                  Expanded(
                    child: _NavigationDestination(
                      destination: _destinations[index],
                      selected: selectedIndex == index,
                      onTap: () => onSelected(index),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnnieNavigationRail extends StatelessWidget {
  const AnnieNavigationRail({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.onAdd,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 96,
      height: double.infinity,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        border: Border(right: BorderSide(color: colors.outlineVariant)),
      ),
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.xl),
          ShaderMask(
            shaderCallback: (bounds) => AppGradients.hero.createShader(bounds),
            child: Text(
              'ANNIE',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: Colors.white,
                letterSpacing: 1.6,
                fontFamily: 'serif',
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          _AddNavigationItem(onAdd: onAdd, wide: true),
          const SizedBox(height: AppSpacing.md),
          for (var index = 0; index < _destinations.length; index++)
            _NavigationDestination(
              destination: _destinations[index],
              selected: selectedIndex == index,
              onTap: () => onSelected(index),
              wide: true,
            ),
        ],
      ),
    );
  }
}

class _NavigationDestination extends StatelessWidget {
  const _NavigationDestination({
    required this.destination,
    required this.selected,
    required this.onTap,
    this.wide = false,
  });

  final ({String label, IconData icon, IconData selected}) destination;
  final bool selected;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = selected ? colors.onSurface : colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: wide ? 96 : null,
          height: wide ? 72 : 72,
          child: _ShrinkToFit(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: selected ? 60 : 44,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Icon(
                  selected ? destination.selected : destination.icon,
                  size: 22,
                  color: selected ? colors.onPrimaryContainer : foreground,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                destination.label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: selected ? colors.primary : foreground,
                  fontSize: 11,
                  letterSpacing: 0,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddNavigationItem extends StatelessWidget {
  const _AddNavigationItem({required this.onAdd, required this.wide});

  final VoidCallback onAdd;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Agregar prenda',
      child: InkWell(
        onTap: onAdd,
        child: SizedBox(
          // En la barra lateral el botón mide 56 px: con el texto necesita
          // 76 px, así que 72 px desbordaba.
          height: wide ? 80 : 72,
          child: _ShrinkToFit(
            children: [
              Container(
                width: wide ? 56 : 48,
                height: wide ? 56 : 38,
                decoration: BoxDecoration(
                  gradient: AppGradients.heroFor(context),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  boxShadow: AppShadows.glow(AppColors.rose),
                ),
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Agregar',
                // Una sola línea: en celulares angostos o con letra grande
                // se partía en dos y desbordaba la barra.
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontSize: 11,
                  letterSpacing: 0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Icono y texto centrados que se encogen si no caben. En Chrome la ventana
/// arranca casi sin tamaño (≈1 px) y la columna desbordaba ~50 px en debug.
class _ShrinkToFit extends StatelessWidget {
  const _ShrinkToFit({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
