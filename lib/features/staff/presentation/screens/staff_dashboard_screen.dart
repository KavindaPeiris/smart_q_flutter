import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/utils/i18n.dart';
import '../../../shared/presentation/widgets/app_drawer.dart';
import '../../../shared/presentation/widgets/queue_desk.dart';

class StaffDashboardScreen extends ConsumerStatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  ConsumerState<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends ConsumerState<StaffDashboardScreen> {
  List<QueueTicket> tickets = [
    const QueueTicket(entryId: 1, queueNumber: 5, customerName: 'Amal', status: 'waiting'),
    const QueueTicket(entryId: 2, queueNumber: 6, customerName: 'Saman', status: 'waiting'),
  ];
  int? currentNumber;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    const i18n = I18n('en');
    return RoleScaffold(
      title: '${i18n.t('dashboard')} ★', // own slot highlight like web
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${i18n.t('welcome')}, ${session?.name ?? 'Staff'}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          if (session?.counterId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Chip(
                avatar: const Icon(Icons.desk, size: 18),
                label: Text('Counter #${session!.counterId}'),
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
                  if (t.status == 'serving') {
                    return QueueTicket(
                      entryId: t.entryId,
                      queueNumber: t.queueNumber,
                      customerName: t.customerName,
                      status: 'served',
                      phone: t.phone,
                    );
                  }
                  return t;
                }).toList();
              });
            },
            onServe: (t) {
              setState(() {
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
              });
            },
            onSkip: (t) {
              setState(() {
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
              });
            },
            onDone: (t) {
              setState(() {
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
              });
            },
          ),
        ],
      ),
    );
  }
}
