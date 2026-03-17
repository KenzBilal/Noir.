import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:noir/providers/providers.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/app_bottom_nav.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final NoirSpacing spacing =
        theme.extension<NoirSpacing>() ??
        const NoirSpacing(
          pagePadding: EdgeInsets.symmetric(horizontal: 24),
          cardGap: 12,
          cornerRadius: 2,
        );

    final int playCount = ref.watch(playHistoryProvider).length;
    final int artistCount = ref.watch(playHistorySongItemsProvider).maybeWhen(
          data: (List songs) => songs.map((dynamic song) => song.artistName).toSet().length,
          orElse: () => 0,
        );
    final int hours = (playCount * 4) ~/ 60;

    return GestureDetector(
      onHorizontalDragEnd: (DragEndDetails details) {
        final double velocity = details.primaryVelocity ?? 0;
        if (velocity > 300 && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: scheme.onPrimary,
        body: SafeArea(
          child: Padding(
            padding: spacing.pagePadding,
            child: ListView(
              children: <Widget>[
                const SizedBox(height: 20),
                Text(
                  'PROFILE',
                  style: textTheme.headlineMedium?.copyWith(
                    color: scheme.primary,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: <Widget>[
                    Expanded(child: _StatCard(value: '$playCount', label: 'SONGS')),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(value: '$artistCount', label: 'ARTISTS')),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(value: '$hours', label: 'HOURS')),
                  ],
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
