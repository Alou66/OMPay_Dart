import '../../../auth/data/models/responses/auth_response.dart';
import '../../../transactions/data/models/responses/transaction_base_response.dart';

class DashboardResponse {
  final User user;
  final Compte? compte;
  final List<Transaction> transactions;

  DashboardResponse({
    required this.user,
    this.compte,
    required this.transactions,
  });

  factory DashboardResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid dashboard data');
    }
    return DashboardResponse(
      user: User.fromJson(json['user']),
      compte: json['compte'] != null ? Compte.fromJson(json['compte']) : null,
      transactions: json['transactions'] is List<dynamic>
          ? (json['transactions'] as List<dynamic>).map((e) => Transaction.fromJson(e)).toList()
          : [],
    );
  }
}