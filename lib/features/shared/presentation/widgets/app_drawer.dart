import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/models/session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/i18n.dart';

/// Side nav — mirrors web SideNav links per role
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  List<({String route, String label, IconData icon})> _links(UserRole role, I18n i18n) {
    switch (role) {
      case UserRole.owner:
      case UserRole.businessAdmin:
        return [
          (route: '/owner/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
          (route: '/owner/history', label: i18n.t('history'), icon: Icons.history_rounded),
          (route: '/owner/billing', label: i18n.t('billing'), icon: Icons.payments_rounded),
          (route: '/owner/ai', label: i18n.t('ai_agent'), icon: Icons.auto_awesome),
          (route: '/account/password', label: i18n.t('change_password'), icon: Icons.lock_outline),
        ];
      case UserRole.staff:
        return [
          (route: '/staff/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
          (route: '/staff/ai', label: i18n.t('ai_agent'), icon: Icons.auto_awesome),
          (route: '/account/password', label: i18n.t('change_password'), icon: Icons.lock_outline),
        ];
      case UserRole.doctor:
        return [
          (route: '/doctor/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
          (route: '/doctor/profile', label: i18n.t('profile'), icon: Icons.person_outline),
          (route: '/account/password', label: i18n.t('change_password'), icon: Icons.lock_outline),
        ];
      case UserRole.mechanic:
        return [
          (route: '/mechanic/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
          (route: '/account/password', label: i18n.t('change_password'), icon: Icons.lock_outline),
        ];
      case UserRole.admin:
        return [
          (route: '/admin/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
          (route: '/admin/subscriptions', label: 'Subscriptions', icon: Icons.card_membership),
          (route: '/admin/archives', label: 'Archives', icon: Icons.archive_outlined),
        ];
      default:
        return [
          (route: '/staff/dashboard', label: i18n.t('dashboard'), icon: Icons.dashboard_rounded),
        ];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    if (session == null) return const SizedBox.shrink();
    const i18n = I18n('en');
    final links = _links(session.role, i18n);
    final loc = GoRouterState.of(context).uri.toString();

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.2),
                    AppColors.accent.withOpacity(0.1),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      session.name.isNotEmpty ? session.name[0].toUpperCase() : '?',
                      style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(session.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                  Text(session.role.label('en'), style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  Text(session.email, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final l in links)
                    ListTile(
                      leading: Icon(l.icon, color: loc.startsWith(l.route) ? AppColors.primary : null),
                      title: Text(
                        l.label,
                        style: TextStyle(
                          fontWeight: loc.startsWith(l.route) ? FontWeight.w700 : FontWeight.w500,
                          color: loc.startsWith(l.route) ? AppColors.primary : null,
                        ),
                      ),
                      selected: loc.startsWith(l.route),
                      onTap: () {
                        Navigator.pop(context);
                        context.go(l.route);
                      },
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: Text(i18n.t('logout'), style: const TextStyle(color: AppColors.danger)),
              onTap: () async {
                await ref.read(sessionProvider.notifier).logout();
                if (context.mounted) context.go('/');
              },
            ),
          ],
        ),
      ),
    );
  }
}

class RoleScaffold extends ConsumerWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const RoleScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      drawer: const AppDrawer(),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}
