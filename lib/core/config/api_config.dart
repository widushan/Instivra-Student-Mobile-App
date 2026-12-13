/// Centralized Instivra REST API v1 endpoints focused on Sanctum Auth & Student Portal
/// matching the live /api-doc specification.
class ApiConfig {
  ApiConfig._();

  /// Defaults to the live Render deployment. Override during local testing with:
  /// flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://instivra.onrender.com/api/v1',
  );

  // Sanctum Authentication endpoints
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String logout = '/auth/logout';
  static const String logoutAll = '/auth/logout-all';
  static const String changePassword = '/auth/password';

  // Student Portal endpoints (scoped strictly to authenticated Student)
  static const String studentDashboard = '/student/dashboard';
  static const String studentClasses = '/student/classes';
  static const String studentPayments = '/student/payments';
  static const String studentProfile = '/student/profile';
}
