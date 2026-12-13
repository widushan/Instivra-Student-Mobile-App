import '../core/config/api_config.dart';
import 'api_client.dart';

/// Service wrapper for all Student Portal API endpoints documented in `/api-doc`.
class StudentApiService {
  final ApiClient api;

  const StudentApiService(this.api);

  /// GET /api/v1/student/dashboard?billing_month=YYYY-MM
  Future<Map<String, dynamic>> getDashboard({String? billingMonth}) async {
    final res = await api.get(
      ApiConfig.studentDashboard,
      query: {
        'billing_month': ?billingMonth,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  /// GET /api/v1/student/classes?billing_month=YYYY-MM
  Future<Map<String, dynamic>> getClasses({String? billingMonth}) async {
    final res = await api.get(
      ApiConfig.studentClasses,
      query: {
        'billing_month': ?billingMonth,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  /// GET /api/v1/student/payments?year=YYYY
  Future<Map<String, dynamic>> getPayments({int? year}) async {
    final res = await api.get(
      ApiConfig.studentPayments,
      query: {
        'year': ?year,
      },
    );
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }

  /// GET /api/v1/student/profile
  Future<Map<String, dynamic>> getProfile() async {
    final res = await api.get(ApiConfig.studentProfile);
    return (res['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};
  }
}
