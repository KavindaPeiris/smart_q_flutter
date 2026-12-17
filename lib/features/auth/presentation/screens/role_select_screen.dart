import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/models/session.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/i18n.dart';

/// First screen: pick who you are (owner / doctor / staff / mechanic / admin / barber / other)
class RoleSelectScreen extends ConsumerWidget {
  const RoleSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const i18n = I18n('en'); // later from provider
    final roles = [
      (UserRole.owner, Icons.storefront_rounded, AppColors.primary),
      (UserRole.doctor, Icons.medical_services_rounded, const Color(0xFF8B5CF6)),
      (UserRole.staff, Icons.badge_rounded, AppColors.success),
      (UserRole.mechanic, Icons.build_rounded, AppColors.warning),
      (UserRole.admin, Icons.admin_panel_settings_rounded, AppColors.danger),
      (UserRole.barber, Icons.content_cut_rounded, const Color(0xFFEC4899)),
      (UserRole.other, Icons.person_rounded, const Color(0xFF64748B)),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Text(
                i18n.t('app_name'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                i18n.t('select_role'),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.15,
                  ),
                  itemCount: roles.length,
                  itemBuilder: (context, i) {
                    final (role, icon, color) = roles[i];
                    return _RoleCard(
                      label: role.label('en'),
                      icon: icon,
                      color: color,
                      onTap: () => context.push('/login', extra: role),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _RoleCard({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.15),
                color.withOpacity(0.05),
              ],
            ),
            border: Border.all(color: color.withOpacity(0.35)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: color),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: color.withOpacity(0.95),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
