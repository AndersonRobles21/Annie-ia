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
  (
    label: 'Perfil',
    icon: Icons.person_outline,
    selected: Icons.person,
  ),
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
    return SafeArea(
      top: false,
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: colors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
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
          Text(
            'ANNIE',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colors.primary,
              letterSpacing: 1.4,
              fontFamily: 'serif',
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? colors.primaryContainer : Colors.transparent,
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
                  color: foreground,
                  fontSize: 11,
                  letterSpacing: 0,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: wide ? 56 : 44,
                height: wide ? 56 : 36,
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.hero.withValues(alpha: 0.16),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(Icons.add, color: colors.onPrimary, size: 24),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Agregar',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.primary,
                  fontSize: 11,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
