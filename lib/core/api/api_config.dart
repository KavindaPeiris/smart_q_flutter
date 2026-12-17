/// Smart Q API — your ngrok URL is set below.
class ApiConfig {
  static const String baseUrl = 'https://agonize-reapply-tableful.ngrok-free.dev';

  /// Network fail → still open OTP screen (use OTP 123456)
  static const bool demoMode = true;

  static const Duration connectTimeout = Duration(seconds: 6);
  static const Duration receiveTimeout = Duration(seconds: 10);

  static const loginOtp = '/api/auth/login-otp';
  static const forgot = '/api/auth/forgot';
  static const reset = '/api/auth/reset';
  static const changePassword = '/api/auth/change-password';
  static const me = '/api/me';
  static const businessQueue = '/api/business_queue';
  static const doctorQueue = '/api/doctor_queue';
  static const doctorArrival = '/api/doctor_arrival';
  static const doctorFreeSlots = '/api/doctor_free_slots';
  static const doctorSearch = '/api/doctor_search';
  static const assignEntry = '/api/assign_entry';
  static const manageEntry = '/api/manage_entry';
  static const findEntry = '/api/find_entry';
  static const homeLiveBoard = '/api/home_live_board';
  static const homeStats = '/api/home_stats';
  static const deskChats = '/api/desk_chats';
  static const doctorChats = '/api/doctor_chats';
  static const feedback = '/api/feedback';
  static const agent = '/api/agent';
  static const businessPresence = '/api/business_presence';
}
