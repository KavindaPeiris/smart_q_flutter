/// Models matching web owner dashboard payload shape (fill from API later).

class OwnerBusinessSummary {
  final int businessId;
  final String name;
  final String location;
  final String type; // clinic | garage | salon | ...
  final String status; // ACTIVE | OPEN | CLOSED
  final int todayBooked;
  final int servedToday;
  final int servingNow;
  final int waiting;
  final int avgServiceMinutes;
  final bool isPrimary;

  const OwnerBusinessSummary({
    required this.businessId,
    required this.name,
    required this.location,
    required this.type,
    required this.status,
    this.todayBooked = 0,
    this.servedToday = 0,
    this.servingNow = 0,
    this.waiting = 0,
    this.avgServiceMinutes = 10,
    this.isPrimary = false,
  });
}

class OwnerDashboardData {
  final String ownerName;
  final String email;
  final String phone;
  final String plan; // FREE | BASIC | PRO
  final List<OwnerBusinessSummary> businesses;
  final List<int> newInQueueLast7Days; // length 7, Fri..Thu order as web
  final int servingNow;
  final int waitingPool;
  final int bookedToday;
  final int completedToday;
  final List<StaffRow> staff;
  final List<AdminRow> admins;
  final List<String> rooms;

  const OwnerDashboardData({
    required this.ownerName,
    required this.email,
    this.phone = '',
    this.plan = 'PRO',
    this.businesses = const [],
    this.newInQueueLast7Days = const [0, 0, 0, 0, 0, 0, 0],
    this.servingNow = 0,
    this.waitingPool = 0,
    this.bookedToday = 0,
    this.completedToday = 0,
    this.staff = const [],
    this.admins = const [],
    this.rooms = const [],
  });

  OwnerBusinessSummary? get primary =>
      businesses.cast<OwnerBusinessSummary?>().firstWhere(
            (b) => b?.isPrimary == true,
            orElse: () => businesses.isEmpty ? null : businesses.first,
          );

  double get servedPct {
    if (bookedToday <= 0) return 0;
    return (completedToday / bookedToday * 100).clamp(0, 100);
  }
}

class StaffRow {
  final int id;
  final String name;
  final String email;
  const StaffRow({required this.id, required this.name, required this.email});
}

class AdminRow {
  final int id;
  final String name;
  final String email;
  const AdminRow({required this.id, required this.name, required this.email});
}

/// Demo data shaped like screenshots (IDEAL Labotory etc.)
OwnerDashboardData demoOwnerDashboard({String name = 'Kavinda', String email = 'kavinda@gmail.com'}) {
  return OwnerDashboardData(
    ownerName: name,
    email: email,
    phone: '0773279280',
    plan: 'PRO',
    newInQueueLast7Days: [0, 0, 0, 0, 0, 0, 2],
    servingNow: 0,
    waitingPool: 0,
    bookedToday: 0,
    completedToday: 0,
    businesses: const [
      OwnerBusinessSummary(
        businessId: 1,
        name: 'IDEAL Labotory',
        location: 'Bandarawela',
        type: 'Clinic',
        status: 'ACTIVE',
        todayBooked: 0,
        servedToday: 0,
        servingNow: 0,
        waiting: 0,
        avgServiceMinutes: 10,
        isPrimary: true,
      ),
      OwnerBusinessSummary(
        businessId: 2,
        name: 'IDEAL Nursing Home',
        location: 'Bandarawela',
        type: 'Clinic',
        status: 'OPEN',
        todayBooked: 0,
        servedToday: 0,
        servingNow: 0,
        waiting: 1,
        avgServiceMinutes: 10,
      ),
      OwnerBusinessSummary(
        businessId: 3,
        name: 'IDEAL Salon',
        location: 'Bandarawela',
        type: 'Salon',
        status: 'OPEN',
        todayBooked: 0,
        servedToday: 0,
        servingNow: 0,
        waiting: 3,
        avgServiceMinutes: 20,
      ),
    ],
    admins: const [
      AdminRow(id: 1, name: 'Rashmika', email: 'kavindaadmin@gmail.com'),
    ],
  );
}
