import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/utils/i18n.dart';
import '../../../shared/presentation/widgets/app_drawer.dart';
import '../../../shared/presentation/widgets/queue_desk.dart';

class MechanicDashboardScreen extends ConsumerStatefulWidget {
  const MechanicDashboardScreen({super.key});

  @override
  ConsumerState<MechanicDashboardScreen> createState() => _MechanicDashboardScreenState();
}

class _MechanicDashboardScreenState extends ConsumerState<MechanicDashboardScreen> {
  List<QueueTicket> tickets = [
    const QueueTicket(entryId: 1, queueNumber: 1, customerName: 'Car — CAB-1234', status: 'waiting'),
    const QueueTicket(entryId: 2, queueNumber: 2, customerName: 'Van — VAN-88', status: 'waiting'),
  ];
  int? currentNumber;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    const i18n = I18n('en');
    return RoleScaffold(
      title: i18n.t('dashboard'),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              '${i18n.t('welcome')}, ${session?.name ?? 'Mechanic'}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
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
                  return t;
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
