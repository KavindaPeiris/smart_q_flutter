import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/i18n.dart';

class QueueTicket {
  final int entryId;
  final int queueNumber;
  final String customerName;
  final String status; // waiting | serving | served | skipped
  final String? phone;

  const QueueTicket({
    required this.entryId,
    required this.queueNumber,
    required this.customerName,
    required this.status,
    this.phone,
  });
}

/// Live queue desk — Call Next / Serve / Skip (matches web QueueDesk UX)
class QueueDesk extends StatelessWidget {
  final List<QueueTicket> tickets;
  final int? currentNumber;
  final VoidCallback? onCallNext;
  final void Function(QueueTicket)? onServe;
  final void Function(QueueTicket)? onSkip;
  final void Function(QueueTicket)? onDone;
  final bool loading;

  const QueueDesk({
    super.key,
    required this.tickets,
    this.currentNumber,
    this.onCallNext,
    this.onServe,
    this.onSkip,
    this.onDone,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    const i18n = I18n('en');
    final waiting = tickets.where((t) => t.status == 'waiting').toList();
    final serving = tickets.where((t) => t.status == 'serving').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Flap-board style current number
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withOpacity(0.9),
                AppColors.primaryDark,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                i18n.t('current'),
                style: const TextStyle(color: Colors.white70, fontSize: 14, letterSpacing: 2),
              ),
              const SizedBox(height: 4),
              Text(
                currentNumber != null && currentNumber! > 0
                    ? currentNumber.toString().padLeft(3, '0')
                    : '—',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 56,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 4,
                ),
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: FilledButton.icon(
            onPressed: loading || onCallNext == null ? null : onCallNext,
            icon: const Icon(Icons.campaign_rounded),
            label: Text(i18n.t('call_next')),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: AppColors.success,
            ),
          ),
        ),
        const SizedBox(height: 16),

        if (serving.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(i18n.t('serving'), style: Theme.of(context).textTheme.titleSmall),
          ),
          ...serving.map((t) => _TicketTile(
                ticket: t,
                highlight: true,
                onServe: null,
                onSkip: onSkip,
                onDone: onDone,
              )),
        ],

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(
            '${i18n.t('waiting')} (${waiting.length})',
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        if (waiting.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Center(child: Text(i18n.t('no_queue'), style: TextStyle(color: Colors.grey.shade500))),
          )
        else
          ...waiting.map((t) => _TicketTile(
                ticket: t,
                onServe: onServe,
                onSkip: onSkip,
                onDone: null,
              )),
      ],
    );
  }
}

class _TicketTile extends StatelessWidget {
  final QueueTicket ticket;
  final bool highlight;
  final void Function(QueueTicket)? onServe;
  final void Function(QueueTicket)? onSkip;
  final void Function(QueueTicket)? onDone;

  const _TicketTile({
    required this.ticket,
    this.highlight = false,
    this.onServe,
    this.onSkip,
    this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: highlight ? AppColors.primary.withOpacity(0.08) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: highlight ? AppColors.primary : Colors.grey.shade200,
          foregroundColor: highlight ? Colors.white : Colors.black87,
          child: Text(
            '${ticket.queueNumber}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(ticket.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: ticket.phone != null ? Text(ticket.phone!) : null,
        trailing: Wrap(
          spacing: 4,
          children: [
            if (onServe != null)
              IconButton(
                tooltip: 'Serve',
                icon: const Icon(Icons.play_arrow_rounded, color: AppColors.success),
                onPressed: () => onServe!(ticket),
              ),
            if (onDone != null)
              IconButton(
                tooltip: 'Done',
                icon: const Icon(Icons.check_circle_outline, color: AppColors.primary),
                onPressed: () => onDone!(ticket),
              ),
            if (onSkip != null)
              IconButton(
                tooltip: 'Skip',
                icon: const Icon(Icons.skip_next_rounded, color: AppColors.warning),
                onPressed: () => onSkip!(ticket),
              ),
          ],
        ),
      ),
    );
  }
}
