import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/auth/auth_repository.dart';
import '../core/models/session.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/otp_screen.dart';
import '../features/auth/presentation/screens/role_select_screen.dart';
import '../features/owner/presentation/screens/owner_dashboard_screen.dart';
import '../features/staff/presentation/screens/staff_dashboard_screen.dart';
import '../features/doctor/presentation/screens/doctor_dashboard_screen.dart';
import '../features/mechanic/presentation/screens/mechanic_dashboard_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: _SessionListenable(ref),
    redirect: (context, state) {
      final loggedIn = session != null;
      final loc = state.matchedLocation;
      final isAuthFlow = loc == '/' || loc == '/login' || loc == '/otp';

      if (!loggedIn && !isAuthFlow) return '/';
      if (loggedIn && isAuthFlow) return session.homeRoute;
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const RoleSelectScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          final role = state.extra as UserRole? ?? UserRole.owner;
          return LoginScreen(role: role);
        },
      ),
      GoRoute(
        path: '/otp',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final role = extra['role'] as UserRole? ?? UserRole.owner;
          final email = extra['email'] as String? ?? '';
          return OtpScreen(role: role, email: email);
        },
      ),
      GoRoute(path: '/owner/dashboard', builder: (_, __) => const OwnerDashboardScreen()),
      GoRoute(
        path: '/owner/history',
        builder: (_, __) => const _PlaceholderScreen(title: 'History'),
      ),
      GoRoute(
        path: '/owner/billing',
        builder: (_, __) => const _PlaceholderScreen(title: 'Billing'),
      ),
      GoRoute(
        path: '/owner/ai',
        builder: (_, __) => const _PlaceholderScreen(title: 'AI Agent'),
      ),
      GoRoute(path: '/staff/dashboard', builder: (_, __) => const StaffDashboardScreen()),
      GoRoute(
        path: '/staff/ai',
        builder: (_, __) => const _PlaceholderScreen(title: 'AI Agent'),
      ),
      GoRoute(path: '/doctor/dashboard', builder: (_, __) => const DoctorDashboardScreen()),
      GoRoute(path: '/doctor/profile', builder: (_, __) => const DoctorProfileScreen()),
      GoRoute(path: '/mechanic/dashboard', builder: (_, __) => const MechanicDashboardScreen()),
      GoRoute(path: '/admin/dashboard', builder: (_, __) => const AdminDashboardScreen()),
      GoRoute(
        path: '/admin/subscriptions',
        builder: (_, __) => const _PlaceholderScreen(title: 'Subscriptions'),
      ),
      GoRoute(
        path: '/admin/archives',
        builder: (_, __) => const _PlaceholderScreen(title: 'Archives'),
      ),
      GoRoute(
        path: '/account/password',
        builder: (_, __) => const _PlaceholderScreen(title: 'Change password'),
      ),
    ],
  );
});

class _SessionListenable extends ChangeNotifier {
  _SessionListenable(this.ref) {
    ref.listen(sessionProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}

class _PlaceholderScreen extends StatelessWidget {
  final String title;
  const _PlaceholderScreen({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title — wire to API / UI next')),
    );
  }
}
