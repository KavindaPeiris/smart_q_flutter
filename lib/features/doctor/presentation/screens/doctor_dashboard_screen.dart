import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/i18n.dart';
import '../../../shared/presentation/widgets/app_drawer.dart';
import '../../../shared/presentation/widgets/queue_desk.dart';

class DoctorDashboardScreen extends ConsumerStatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  ConsumerState<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends ConsumerState<DoctorDashboardScreen> {
  List<QueueTicket> tickets = [
    const QueueTicket(entryId: 1, queueNumber: 3, customerName: 'Patient A', status: 'waiting'),
    const QueueTicket(entryId: 2, queueNumber: 4, customerName: 'Patient B', status: 'waiting'),
  ];
  int? currentNumber;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    const i18n = I18n('en');
    return RoleScaffold(
      title: i18n.t('dashboard'),
      actions: [
        IconButton(
          icon: const Icon(Icons.person_outline),
          onPressed: () => context.push('/doctor/profile'),
        ),
      ],
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Dr. ${session?.name ?? ''}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                // Pending clinic requests card (from web doctor dashboard)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.local_hospital, color: AppColors.primary),
                    title: const Text('Clinic requests'),
                    subtitle: const Text('Accept / decline pending invitations'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      // TODO: navigate to clinic requests
                    },
                  ),
                ),
              ],
            ),
          ),
          QueueDesk(
            tickets: tickets,
            currentNumber: currentNumber,
            onCallNext: () {
              setState(() {
                final w = tickets.where((t) => t.status == 'waiting').toList();
                if (w.isEmpty) return;
                final n = w.first;
                currentNumber = n.queueNumber;
                tickets = tickets.map((t) {
                  if (t.entryId == n.entryId) {
                    return QueueTicket(
                      entryId: t.entryId,
                      queueNumber: t.queueNumber,
                      customerName: t.customerName,
                      status: 'serving',
                      phone: t.phone,
                    );
                  }
                  return t.status == 'serving'
                      ? QueueTicket(
                          entryId: t.entryId,
                          queueNumber: t.queueNumber,
                          customerName: t.customerName,
                          status: 'served',
                          phone: t.phone,
                        )
                      : t;
                }).toList();
              });
            },
            onServe: (t) => setState(() {
              currentNumber = t.queueNumber;
              tickets = tickets
                  .map((x) => x.entryId == t.entryId
                      ? QueueTicket(
                          entryId: x.entryId,
                          queueNumber: x.queueNumber,
                          customerName: x.customerName,
                          status: 'serving',
                          phone: x.phone,
                        )
                      : x)
                  .toList();
            }),
            onSkip: (t) => setState(() {
              tickets = tickets
                  .map((x) => x.entryId == t.entryId
                      ? QueueTicket(
                          entryId: x.entryId,
                          queueNumber: x.queueNumber,
                          customerName: x.customerName,
                          status: 'skipped',
                          phone: x.phone,
                        )
                      : x)
                  .toList();
            }),
            onDone: (t) => setState(() {
              tickets = tickets
                  .map((x) => x.entryId == t.entryId
                      ? QueueTicket(
                          entryId: x.entryId,
                          queueNumber: x.queueNumber,
                          customerName: x.customerName,
                          status: 'served',
                          phone: x.phone,
                        )
                      : x)
                  .toList();
            }),
          ),
        ],
      ),
    );
  }
}

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return RoleScaffold(
      title: 'Profile',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              leading: Icon(Icons.person),
              title: Text('Profile details'),
              subtitle: Text('Name, specialty, photo — wire to API'),
            ),
          ),
          Card(
            child: ListTile(
              leading: Icon(Icons.schedule),
              title: Text('Free slots'),
              subtitle: Text('Manage availability'),
            ),
          ),
        ],
      ),
    );
  }
}
