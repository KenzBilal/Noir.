import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/app_bottom_nav.dart';
import 'package:provider/provider.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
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

    final queue = context.watch<QueueProvider>();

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
          child: Center(
            child: Padding(
              padding: spacing.pagePadding,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant, width: 1),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.play_circle_outline, color: scheme.primary, size: 42),
                    const SizedBox(height: 10),
                    Text(
                      queue.currentSong?.title ?? 'NO TRACK LOADED',
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(color: scheme.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      queue.currentSong?.artistName ?? 'Play a song from Home or Search',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: queue.currentSong == null
                          ? null
                          : () => context.push('/now-playing/${queue.currentSong!.id}'),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: scheme.outline, width: 1),
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.all(Radius.circular(2)),
                        ),
                      ),
                      child: Text(
                        'OPEN PLAYER',
                        style: textTheme.labelLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      ),
    );
  }
}
