import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../bloc/settings/settings_bloc.dart';
import '../../../bloc/settings/settings_event.dart';
import '../../../bloc/settings/settings_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/l10n.dart';
import '../../common/widgets/responsive_layout.dart';
import 'profile_screen.dart';

class AppearanceScreen extends StatelessWidget {
  const AppearanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.theme)),
      body: CenteredContentContainer(
        maxWidth: 860,
        child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state is! SettingsLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final settings = state.settings;
          final mode = settings.themeMode.clamp(0, 2);
          final selectedPalette = settings
              .themeColorIndexFor(settings.activeIdentity)
              .clamp(0, AppTheme.palettes.length - 1);
          final identity = settings.activeIdentity;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              _IdentityThemeContext(identity: identity),
              const SizedBox(height: 28),
              Text(
                l10n.appearanceMode,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.appearanceModeHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              _ThemeModePicker(selectedMode: mode),
              const SizedBox(height: 28),
              Text(
                l10n.colorPalette,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                l10n.colorPaletteHint,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 620 ? 3 : 2;
                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.02,
                    ),
                    itemCount: AppTheme.palettes.length,
                    itemBuilder: (context, index) => _PaletteCard(
                      palette: AppTheme.palettes[index],
                      selected: index == selectedPalette,
                      onTap: () => context.read<SettingsBloc>().add(
                        UpdateThemeColor(index),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
      ),
    );
  }
}

class _IdentityThemeContext extends StatelessWidget {
  const _IdentityThemeContext({required this.identity});

  final String? identity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ProfileAvatar(identity: identity ?? 'O'),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  identity ?? l10n.defaultIdentity,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.themeForIdentity,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onPrimaryContainer.withAlpha(190),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.palette_outlined, color: colors.primary),
        ],
      ),
    );
  }
}

class _ThemeModePicker extends StatelessWidget {
  const _ThemeModePicker({required this.selectedMode});

  final int selectedMode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = [
      (0, Icons.brightness_auto_outlined, l10n.themeSystem),
      (1, Icons.light_mode_outlined, l10n.themeLight),
      (2, Icons.dark_mode_outlined, l10n.themeDark),
    ];
    return Row(
      children: options
          .map(
            (option) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: option.$1 == 2 ? 0 : 8),
                child: _ThemeModeCard(
                  value: option.$1,
                  icon: option.$2,
                  label: option.$3,
                  selected: selectedMode == option.$1,
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _ThemeModeCard extends StatelessWidget {
  const _ThemeModeCard({
    required this.value,
    required this.icon,
    required this.label,
    required this.selected,
  });

  final int value;
  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colors.primaryContainer : colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.read<SettingsBloc>().add(UpdateThemeMode(value)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? colors.primary : colors.onSurfaceVariant,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaletteCard extends StatelessWidget {
  const _PaletteCard({
    required this.palette,
    required this.selected,
    required this.onTap,
  });

  final ThemePalette palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final background = brightness == Brightness.dark
        ? palette.darkBackground
        : palette.lightBackground;
    final surface = brightness == Brightness.dark
        ? palette.darkSurface
        : palette.lightSurface;
    final foreground =
        ThemeData.estimateBrightnessForColor(surface) == Brightness.dark
        ? Colors.white
        : const Color(0xFF202124);
    final name = palette.nameFor(Localizations.localeOf(context));
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected
                ? palette.seedColor
                : palette.seedColor.withAlpha(95),
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: palette.seedColor,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const Spacer(),
                            if (selected)
                              Icon(
                                Icons.check_circle,
                                color: palette.seedColor,
                                size: 20,
                              ),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          width: 48,
                          height: 7,
                          decoration: BoxDecoration(
                            color: foreground.withAlpha(180),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 72,
                          height: 7,
                          decoration: BoxDecoration(
                            color: palette.seedColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
