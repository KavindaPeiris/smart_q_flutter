import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/owner_models.dart';

/// Owner dashboard — UI matched to Smart Q web screenshots (glass cards, sections).
class OwnerDashboardScreen extends ConsumerStatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  ConsumerState<OwnerDashboardScreen> createState() =>
      _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends ConsumerState<OwnerDashboardScreen> {
  OwnerDashboardData? _data;
  bool _loading = true;
  String? _error;

  // Expandable sections
  bool _showQueue = true;
  bool _showFeedback = true;
  bool _showDoctors = true;
  bool _showStaff = true;
  bool _showSettings = true;
  bool _showRooms = true;
  bool _showReset = true;
  bool _showAdmins = true;

  final _staffName = TextEditingController();
  final _staffEmail = TextEditingController();
  final _staffPass = TextEditingController();
  final _adminName = TextEditingController();
  final _adminEmail = TextEditingController();
  final _adminPass = TextEditingController();
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPhone = TextEditingController();
  final _bizName = TextEditingController();
  final _bizLocation = TextEditingController();
  final _avgMins = TextEditingController(text: '10');
  final _roomName = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _staffName.dispose();
    _staffEmail.dispose();
    _staffPass.dispose();
    _adminName.dispose();
    _adminEmail.dispose();
    _adminPass.dispose();
    _ownerName.dispose();
    _ownerEmail.dispose();
    _ownerPhone.dispose();
    _bizName.dispose();
    _bizLocation.dispose();
    _avgMins.dispose();
    _roomName.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final session = ref.read(sessionProvider);
    // TODO: GET /api/... owner dashboard when mobile API is ready
    await Future.delayed(const Duration(milliseconds: 400));
    final data = demoOwnerDashboard(
      name: session?.name.isNotEmpty == true ? session!.name : 'Kavinda',
      email: session?.email.isNotEmpty == true
          ? session!.email
          : 'kavinda@gmail.com',
    );
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
      _ownerName.text = data.ownerName;
      _ownerEmail.text = data.email;
      _ownerPhone.text = data.phone;
      final p = data.primary;
      if (p != null) {
        _bizName.text = p.name;
        _bizLocation.text = p.location;
        _avgMins.text = '${p.avgServiceMinutes}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;

    return Scaffold(
      backgroundColor: const Color(0xFFF0EEF8),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE8E4F5),
              Color(0xFFF5F0EA),
              Color(0xFFE4EEF5),
            ],
          ),
        ),
        child: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : data == null
                  ? Center(child: Text(_error ?? 'Failed to load'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: CustomScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        slivers: [
                          _TopBar(
                            plan: data.plan,
                            onBilling: () => context.push('/owner/billing'),
                            onHistory: () => context.push('/owner/history'),
                            onLogout: () async {
                              await ref.read(sessionProvider.notifier).logout();
                              if (context.mounted) context.go('/');
                            },
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _SignedInCard(name: data.ownerName),
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: _PillButton(
                                      label: 'Catalog & prices',
                                      onTap: () {},
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    'OWNER DASHBOARD',
                                    style: TextStyle(
                                      fontSize: 11,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    data.primary?.name ?? 'Business',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      height: 1.15,
                                      color: Color(0xFF1E1B2E),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    children: [
                                      _Chip(
                                        icon: Icons.place_outlined,
                                        label: data.primary?.location ?? '',
                                        bg: const Color(0xFFE8F8F0),
                                        fg: const Color(0xFF0D9488),
                                      ),
                                      _Chip(
                                        label: data.primary?.type ?? 'Clinic',
                                        bg: const Color(0xFFFFF3E0),
                                        fg: const Color(0xFFC2410C),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // Chart: New in queue (7 days)
                                  _GlassCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'New in queue (7 days)',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          height: 72,
                                          child: _WeekBars(
                                            values: data.newInQueueLast7Days,
                                            labels: const [
                                              'Fr',
                                              'Sa',
                                              'Su',
                                              'Mo',
                                              'Tu',
                                              'We',
                                              'Th'
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Served vs booked gauge
                                  _GlassCard(
                                    child: Column(
                                      children: [
                                        Text(
                                          'Served vs booked today',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        SizedBox(
                                          height: 90,
                                          width: 140,
                                          child: CustomPaint(
                                            painter: _GaugePainter(
                                              percent: data.servedPct / 100,
                                            ),
                                            child: Center(
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 28),
                                                child: Text(
                                                  '${data.servedPct.toStringAsFixed(0)}%',
                                                  style: const TextStyle(
                                                    fontSize: 22,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '${data.completedToday}/${data.bookedToday} served today',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Serving now
                                  _GlassCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Serving now',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          '${data.servingNow}',
                                          style: const TextStyle(
                                            fontSize: 48,
                                            fontWeight: FontWeight.w800,
                                            height: 1.1,
                                          ),
                                        ),
                                        Text(
                                          '${data.waitingPool} waiting in pool',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        TextButton(
                                          onPressed: () {},
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            foregroundColor:
                                                const Color(0xFF5B4DB8),
                                          ),
                                          child: const Text('→ Live queue'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),

                                  // Booked today
                                  _GlassCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Booked today',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          '${data.bookedToday}',
                                          style: const TextStyle(
                                            fontSize: 48,
                                            fontWeight: FontWeight.w800,
                                            height: 1.1,
                                          ),
                                        ),
                                        Text(
                                          '${data.completedToday} completed',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              context.push('/owner/history'),
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            foregroundColor:
                                                const Color(0xFF5B4DB8),
                                          ),
                                          child: const Text('→ History'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // My businesses
                                  const Text(
                                    'My businesses',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  ...data.businesses.map(
                                    (b) => Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: _BusinessCard(business: b),
                                    ),
                                  ),
                                  _DashedAddButton(
                                    label: 'Register another business',
                                    onTap: () {},
                                  ),
                                  const SizedBox(height: 16),

                                  // Queue panel
                                  _SectionCard(
                                    title:
                                        '${data.primary?.name ?? 'Business'} — Queue',
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _SmallChip(
                                          label: 'Hide',
                                          onTap: () => setState(
                                              () => _showQueue = !_showQueue),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          '${data.primary?.waiting ?? 0} Waiting',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    child: _showQueue
                                        ? Text(
                                            'No queue lines yet. Add staff to create counters.',
                                            style: TextStyle(
                                              color: Colors.grey.shade600,
                                              fontSize: 13,
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Served + Feedback
                                  _SectionCard(
                                    title: 'Served + Feedback',
                                    subtitle:
                                        'Recent served customers & ratings',
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showFeedback = !_showFeedback),
                                    ),
                                    child: _showFeedback
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Divider(),
                                              Text(
                                                'SERVED LIST',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.grey.shade700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'No served customers yet',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                'LATEST FEEDBACK',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.grey.shade700,
                                                  letterSpacing: 0.5,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'No feedback yet',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Doctors
                                  _SectionCard(
                                    title: 'Doctors',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showDoctors = !_showDoctors),
                                    ),
                                    child: _showDoctors
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Doctors manage their own accounts. Search, propose a schedule, send a request — they appear on your queue once they accept.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontSize: 13,
                                                  height: 1.4,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'No doctors on this clinic yet.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                'Specialty',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              DropdownButtonFormField<String>(
                                                value: null,
                                                decoration:
                                                    _inputDecoration(
                                                        'Select specialty first...'),
                                                items: const [
                                                  DropdownMenuItem(
                                                    value: 'gp',
                                                    child: Text('General'),
                                                  ),
                                                  DropdownMenuItem(
                                                    value: 'dental',
                                                    child: Text('Dental'),
                                                  ),
                                                ],
                                                onChanged: (_) {},
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Staff
                                  _SectionCard(
                                    title: 'Staff',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showStaff = !_showStaff),
                                    ),
                                    child: _showStaff
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                data.staff.isEmpty
                                                    ? 'No staff yet.'
                                                    : '',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              const Text(
                                                'Add staff',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text('Name',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _staffName,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Email',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _staffEmail,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Password',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _staffPass,
                                                obscureText: true,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  Checkbox(
                                                    value: false,
                                                    onChanged: (_) {},
                                                  ),
                                                  Expanded(
                                                    child: Text(
                                                      'Allow catalog & price list updates',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: Colors
                                                            .grey.shade700,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              SizedBox(
                                                width: double.infinity,
                                                height: 48,
                                                child: ElevatedButton(
                                                  onPressed: () {},
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(
                                                            0xFF1E1B2E),
                                                    foregroundColor:
                                                        Colors.white,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(24),
                                                    ),
                                                    elevation: 0,
                                                  ),
                                                  child: const Text('Add staff'),
                                                ),
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Settings
                                  _SectionCard(
                                    title: 'Settings',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showSettings = !_showSettings),
                                    ),
                                    child: _showSettings
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text('Your name (Owner)',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _ownerName,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Email',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _ownerEmail,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Phone',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _ownerPhone,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 12),
                                              _OutlineBtn(
                                                label: 'Save profile',
                                                onTap: () {},
                                              ),
                                              const SizedBox(height: 16),
                                              Text('Business name',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _bizName,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Location',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _bizLocation,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Avg service minutes',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _avgMins,
                                                keyboardType:
                                                    TextInputType.number,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 12),
                                              _OutlineBtn(
                                                label: 'Save settings',
                                                onTap: () {},
                                              ),
                                              const SizedBox(height: 16),
                                              Text(
                                                'To remove a business, submit a request for platform admin approval. One-click delete is disabled.',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey.shade600,
                                                  height: 1.35,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              _OutlineBtn(
                                                label:
                                                    'Request business removal...',
                                                onTap: () {},
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Rooms
                                  _SectionCard(
                                    title: 'Rooms (0)',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showRooms = !_showRooms),
                                    ),
                                    child: _showRooms
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Add room numbers and permanently assign doctors. Shown on live board and doctor profile.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontSize: 13,
                                                  height: 1.35,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                'No rooms yet.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Room number / name',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _roomName,
                                                decoration: _inputDecoration(
                                                    'e.g. Room 12'),
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Queue reset
                                  _SectionCard(
                                    title: 'Queue reset',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showReset = !_showReset),
                                    ),
                                    child: _showReset
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'No automatic reset. Who can reset the queue list:',
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              const Text(
                                                '• Owner (you) — whole business queue',
                                                style: TextStyle(fontSize: 13),
                                              ),
                                              Text(
                                                'No accepted doctors yet.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade500,
                                                  fontSize: 13,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              _OutlineBtn(
                                                label:
                                                    'Reset whole business queue (Owner)',
                                                onTap: () {},
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(height: 12),

                                  // Admin accounts
                                  _SectionCard(
                                    title: 'Admin accounts',
                                    leadingExpand: true,
                                    trailing: _SmallChip(
                                      label: 'Hide',
                                      onTap: () => setState(
                                          () => _showAdmins = !_showAdmins),
                                    ),
                                    child: _showAdmins
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Can run the business like you (queue, staff, settings). Cannot add businesses or edit history.',
                                                style: TextStyle(
                                                  color: Colors.grey.shade600,
                                                  fontSize: 13,
                                                  height: 1.35,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text('Name', style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _adminName,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Email',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _adminEmail,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 10),
                                              Text('Password',
                                                  style: _labelStyle),
                                              const SizedBox(height: 4),
                                              TextField(
                                                controller: _adminPass,
                                                obscureText: true,
                                                decoration:
                                                    _inputDecoration(''),
                                              ),
                                              const SizedBox(height: 12),
                                              SizedBox(
                                                height: 44,
                                                child: ElevatedButton(
                                                  onPressed: () {},
                                                  style:
                                                      ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(
                                                            0xFF7C6BF0),
                                                    foregroundColor:
                                                        Colors.white,
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius
                                                              .circular(22),
                                                    ),
                                                    elevation: 0,
                                                  ),
                                                  child:
                                                      const Text('Add admin'),
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              ...data.admins.map(
                                                (a) => ListTile(
                                                  contentPadding:
                                                      EdgeInsets.zero,
                                                  title: Text(
                                                    a.name,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  subtitle: Text(a.email),
                                                  trailing: TextButton(
                                                    onPressed: () {},
                                                    child:
                                                        const Text('Remove'),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF0D9488),
        child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
      ),
    );
  }

  TextStyle get _labelStyle => TextStyle(
        fontSize: 13,
        color: Colors.grey.shade700,
      );

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint.isEmpty ? null : hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF7C6BF0), width: 1.5),
      ),
    );
  }
}

// ─── Widgets ───────────────────────────────────────────────

class _TopBar extends StatelessWidget {
  final String plan;
  final VoidCallback onBilling;
  final VoidCallback onHistory;
  final VoidCallback onLogout;

  const _TopBar({
    required this.plan,
    required this.onBilling,
    required this.onHistory,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      pinned: true,
      backgroundColor: Colors.white.withOpacity(0.85),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.menu, color: Color(0xFF1E1B2E)),
        onPressed: () {},
      ),
      title: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: const Color(0xFF7C6BF0),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Text(
                'Q',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Smart Q',
            style: TextStyle(
              color: Color(0xFF1E1B2E),
              fontWeight: FontWeight.w700,
              fontSize: 17,
            ),
          ),
        ],
      ),
      actions: const [],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _RoundIcon(Icons.dark_mode_outlined, onTap: () {}),
                const SizedBox(width: 6),
                _PillMini(label: 'EN', onTap: () {}),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    plan,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF059669),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                _PillMini(label: 'Billing', onTap: onBilling),
                const SizedBox(width: 6),
                _PillMini(label: 'History', onTap: onHistory),
                const SizedBox(width: 6),
                _PillMini(label: 'Log out', onTap: onLogout),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SignedInCard extends StatelessWidget {
  final String name;
  const _SignedInCard({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.75),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.8)),
      ),
      child: Text(
        'Signed in as $name',
        style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.88),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final bool leadingExpand;

  const _SectionCard({
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.leadingExpand = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (leadingExpand)
                Icon(Icons.expand_more, size: 20, color: Colors.grey.shade600),
              if (leadingExpand) const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _BusinessCard extends StatelessWidget {
  final OwnerBusinessSummary business;
  const _BusinessCard({required this.business});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: business.isPrimary
              ? const Color(0xFF5EEAD4).withOpacity(0.6)
              : Colors.white,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            business.name,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              _Chip(
                label: business.location,
                bg: const Color(0xFFE0F2FE),
                fg: const Color(0xFF0369A1),
              ),
              _Chip(
                label: business.type,
                bg: const Color(0xFFFFF3E0),
                fg: const Color(0xFFC2410C),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                    label: 'TODAY BOOKED', value: '${business.todayBooked}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniStat(
                    label: 'SERVED TODAY', value: '${business.servedToday}'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                    label: 'SERVING NOW', value: '${business.servingNow}'),
              ),
              const SizedBox(width: 8),
              Expanded(
                child:
                    _MiniStat(label: 'WAITING', value: '${business.waiting}'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _MiniStat(
            label: 'PER CUSTOMER',
            value: '${business.avgServiceMinutes}m',
            full: true,
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              business.status,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                letterSpacing: 1,
                color: business.status == 'ACTIVE'
                    ? const Color(0xFF059669)
                    : Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final bool full;
  const _MiniStat(
      {required this.label, required this.value, this.full = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: full ? double.infinity : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade500,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekBars extends StatelessWidget {
  final List<int> values;
  final List<String> labels;
  const _WeekBars({required this.values, required this.labels});

  @override
  Widget build(BuildContext context) {
    final maxV = values.fold<int>(1, (a, b) => a > b ? a : b);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(labels.length, (i) {
        final v = i < values.length ? values[i] : 0;
        final h = 8.0 + (v / maxV) * 40;
        final active = v > 0;
        return Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFF6366F1)
                      : const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                labels[i],
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double percent;
  _GaugePainter({required this.percent});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.85);
    final radius = size.width * 0.42;
    final bg = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    final fg = Paint()
      ..color = const Color(0xFF94A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      3.14,
      3.14,
      false,
      bg,
    );
    if (percent > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        3.14,
        3.14 * percent,
        false,
        fg,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.percent != percent;
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color bg;
  final Color fg;
  const _Chip({
    required this.label,
    this.icon,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _SmallChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(label, style: const TextStyle(fontSize: 12)),
      ),
    );
  }
}

class _PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.9),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ),
      ),
    );
  }
}

class _PillMini extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _PillMini({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
      ),
    );
  }
}

class _RoundIcon extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _RoundIcon(this.icon, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.grey.shade300),
          color: Colors.white,
        ),
        child: Icon(icon, size: 16),
      ),
    );
  }
}

class _OutlineBtn extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _OutlineBtn({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF1E1B2E),
        side: BorderSide(color: Colors.grey.shade400),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      ),
      child: Text(label),
    );
  }
}

class _DashedAddButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _DashedAddButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _DashBorderPainter(),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            alignment: Alignment.center,
            child: Text(
              '▸  $label',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5EEAD4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final r = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(16),
    );
    final path = Path()..addRRect(r);
    // simple dashed via path metrics
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final next = d + 6;
        canvas.drawPath(metric.extractPath(d, next.clamp(0, metric.length)), paint);
        d += 10;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
