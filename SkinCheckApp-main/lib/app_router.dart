import 'package:go_router/go_router.dart';
import 'features/community/post_detail_page.dart';
import 'scaffold_with_navbar.dart';
import 'features/capture/camera_page.dart';
import 'features/result/result_page.dart';
import 'features/community/community_page.dart';
import 'features/settings/settings_page.dart';

final appRouter = GoRouter(
  initialLocation: '/capture',
  routes: [
    // Shell avec barre de nav
    ShellRoute(
      builder: (context, state, child) => ScaffoldWithNavBar(child: child),
      routes: [
        GoRoute(
          path: '/capture',
          builder: (_, __) => const CameraPage(),
          routes: [
            // pages "détails" liées au capture, ex. résultat
            GoRoute(
              path: 'result',
              builder: (ctx, state) {
                final map = state.extra as Map<String, dynamic>;
                return ResultPage(
                  label: map['label'] as String,
                  confidence: map['confidence'] as double,
                  advice: map['advice'] as String,
                  imagePath: map['imagePath'] as String?,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/community',
          builder: (_, __) => const CommunityPage(),
          routes: [
            GoRoute(
              path: 'detail',
              builder: (ctx, state) {
                final map = state.extra as Map<String, dynamic>;
                return PostDetailPage(
                  imageUrl: map['imageUrl'] as String,
                  label: map['label'] as String,
                  confidence: map['confidence'] as double,
                  advice: map['advice'] as String,
                  createdAt: map['createdAt'] as String?,
                );
              },
            ),
          ],
        ),
        GoRoute(
          path: '/settings',
          builder: (_, __) => const SettingsPage(),
        ),
      ],
    ),
  ],
);
