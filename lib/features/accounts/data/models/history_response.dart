import '../../../transactions/data/models/responses/transaction_base_response.dart';

class Pagination {
  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  Pagination({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory Pagination.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid pagination data');
    }
    return Pagination(
      currentPage: json['current_page'] != null ? (json['current_page'] is int ? json['current_page'] : int.parse(json['current_page'].toString())) : 1,
      perPage: json['per_page'] != null ? (json['per_page'] is int ? json['per_page'] : int.parse(json['per_page'].toString())) : 20,
      total: json['total'] != null ? (json['total'] is int ? json['total'] : int.parse(json['total'].toString())) : 0,
      lastPage: json['last_page'] != null ? (json['last_page'] is int ? json['last_page'] : int.parse(json['last_page'].toString())) : 1,
    );
  }
}

class HistoryResponse {
  final List<TransactionList> transactions;
  final Pagination pagination;

  HistoryResponse({
    required this.transactions,
    required this.pagination,
  });

  factory HistoryResponse.fromJson(dynamic json) {
    if (json == null || json is! Map<String, dynamic>) {
      throw Exception('Invalid history data');
    }
    return HistoryResponse(
      transactions: json['data'] is List<dynamic>
          ? (json['data'] as List<dynamic>).map((e) => TransactionList.fromJson(e)).toList()
          : [],
      pagination: Pagination.fromJson(json),
    );
  }
}