import 'package:equatable/equatable.dart';

/// Matches web SessionPayload from lib/auth.ts
enum UserRole {
  owner,
  staff,
  doctor,
  mechanic, // doctor account with accountType == mechanic
  admin,
  businessAdmin,
  barber, // future / business-type mapping
  other,
}

extension UserRoleX on UserRole {
  String get apiValue {
    switch (this) {
      case UserRole.owner:
        return 'owner';
      case UserRole.staff:
        return 'staff';
      case UserRole.doctor:
        return 'doctor';
      case UserRole.mechanic:
        return 'mechanic';
      case UserRole.admin:
        return 'admin';
      case UserRole.businessAdmin:
        return 'business_admin';
      case UserRole.barber:
        return 'barber';
      case UserRole.other:
        return 'other';
    }
  }

  String label(String lang) {
    final si = lang == 'si';
    switch (this) {
      case UserRole.owner:
        return si ? 'හිමිකරු' : 'Owner';
      case UserRole.staff:
        return si ? 'කාර්ය මණ්ඩලය' : 'Staff';
      case UserRole.doctor:
        return si ? 'වෛද්‍ය' : 'Doctor';
      case UserRole.mechanic:
        return si ? 'යාන්ත්‍රික' : 'Mechanic';
      case UserRole.admin:
        return si ? 'පරිපාලක' : 'Admin';
      case UserRole.businessAdmin:
        return si ? 'ව්‍යාපාර පරිපාලක' : 'Business Admin';
      case UserRole.barber:
        return si ? 'කරණාවා' : 'Barber';
      case UserRole.other:
        return si ? 'වෙනත්' : 'Other';
    }
  }

  static UserRole fromString(String? v) {
    switch (v) {
      case 'owner':
        return UserRole.owner;
      case 'staff':
        return UserRole.staff;
      case 'doctor':
        return UserRole.doctor;
      case 'mechanic':
        return UserRole.mechanic;
      case 'admin':
        return UserRole.admin;
      case 'business_admin':
        return UserRole.businessAdmin;
      case 'barber':
        return UserRole.barber;
      default:
        return UserRole.other;
    }
  }
}

class AppSession extends Equatable {
  final UserRole role;
  final int id;
  final String name;
  final String email;
  final int? ownerId;
  final int? businessId;
  final int? counterId;
  final String? token; // JWT if API returns it for mobile

  const AppSession({
    required this.role,
    required this.id,
    required this.name,
    required this.email,
    this.ownerId,
    this.businessId,
    this.counterId,
    this.token,
  });

  String get homeRoute {
    switch (role) {
      case UserRole.owner:
      case UserRole.businessAdmin:
        return '/owner/dashboard';
      case UserRole.staff:
        return '/staff/dashboard';
      case UserRole.doctor:
        return '/doctor/dashboard';
      case UserRole.mechanic:
        return '/mechanic/dashboard';
      case UserRole.admin:
        return '/admin/dashboard';
      case UserRole.barber:
      case UserRole.other:
        return '/staff/dashboard';
    }
  }

  Map<String, dynamic> toJson() => {
        'role': role.apiValue,
        'id': id,
        'name': name,
        'email': email,
        'ownerId': ownerId,
        'businessId': businessId,
        'counterId': counterId,
        'token': token,
      };

  factory AppSession.fromJson(Map<String, dynamic> j) => AppSession(
        role: UserRoleX.fromString(j['role'] as String?),
        id: j['id'] as int,
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        ownerId: j['ownerId'] as int?,
        businessId: j['businessId'] as int?,
        counterId: j['counterId'] as int?,
        token: j['token'] as String?,
      );

  @override
  List<Object?> get props => [role, id, name, email, ownerId, businessId, counterId];
}
