import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/i18n.dart';
import '../../../shared/presentation/widgets/app_drawer.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const i18n = I18n('en');
    return RoleScaffold(
      title: i18n.t('dashboard'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.search),
              title: Text('Search owners'),
              subtitle: Text('View businesses & stats'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.card_membership),
              title: Text('Subscriptions'),
              subtitle: Text('Plans Free / Basic / Pro'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.archive_outlined),
              title: Text('Archives'),
              subtitle: Text('Account & business archives'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.delete_forever, color: Colors.red),
              title: Text('Danger zone'),
              subtitle: Text('Review before remove / reset'),
            ),
          ),
        ],
      ),
    );
  }
}
