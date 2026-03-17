import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:noir/providers/player_provider.dart';
import 'package:noir/providers/queue_provider.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:noir/screens/artist_screen.dart';
import 'package:noir/screens/home_screen.dart';
import 'package:noir/screens/library_screen.dart';
import 'package:noir/screens/liked_screen.dart';
import 'package:noir/screens/now_playing_screen.dart';
import 'package:noir/screens/player_screen.dart';
import 'package:noir/screens/profile_screen.dart';
import 'package:noir/screens/search_screen.dart';
import 'package:noir/theme/app_theme.dart';
import 'package:noir/widgets/grain_overlay.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String _supabaseUrl = 'https://peziqkpifsthdvxuswbo.supabase.co';
const String _supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InBlemlxa3BpZnN0aGR2eHVzd2JvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzM2MjgxOTUsImV4cCI6MjA4OTIwNDE5NX0.-bSmV2uS2g4Z9scvMnDjPpvPKSV8SFqRDQpzn_Y_v90';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: _supabaseUrl,
    anonKey: _supabaseAnonKey,
  );
  runApp(
    ProviderScope(
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PlayerProvider()),
          ChangeNotifierProvider(create: (_) => QueueProvider()),
        ],
        child: const NoirApp(),
      ),
    ),
  );
}

class NoirApp extends StatelessWidget {
  const NoirApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Noir.',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
      builder: (BuildContext context, Widget? child) {
        return GrainOverlay(child: child ?? const SizedBox.shrink());
      },
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const HomeScreen(),
      ),
    ),
    GoRoute(
      path: '/search',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const SearchScreen(),
      ),
    ),
    GoRoute(
      path: '/library',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const LibraryScreen(),
      ),
    ),
    GoRoute(
      path: '/player',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const PlayerScreen(),
      ),
    ),
    GoRoute(
      path: '/profile',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const ProfileScreen(),
      ),
    ),
    GoRoute(
      path: '/liked',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const LikedScreen(),
      ),
    ),
    GoRoute(
      path: '/now-playing/:id',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: const NowPlayingScreen(),
      ),
    ),
    GoRoute(
      path: '/artist/:id',
      pageBuilder: (BuildContext context, GoRouterState state) => _buildPage(
        state: state,
        child: ArtistScreen(artistId: state.pathParameters['id'] ?? ''),
      ),
    ),
  ],
);

CustomTransitionPage<void> _buildPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    child: child,
    transitionsBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<double> eased = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );

      final Animation<Offset> slide = Tween<Offset>(
        begin: const Offset(0.03, 0),
        end: Offset.zero,
      ).animate(eased);

      return FadeTransition(
        opacity: eased,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}
