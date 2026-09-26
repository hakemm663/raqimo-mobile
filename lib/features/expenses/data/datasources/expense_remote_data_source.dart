import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../models/expense_model.dart';

abstract interface class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses({String? category, int? limit});
  Future<ExpenseModel> createExpense({
    required String description,
    required double amount,
    required String currency,
    required DateTime spentAt,
    String? category,
    String? receiptUrl,
  });
  Future<ExpenseModel> updateExpense({
    required String id,
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    String? receiptUrl,
  });
  Future<void> deleteExpense(String id);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  const ExpenseRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<ExpenseModel>> getExpenses({String? category, int? limit}) async {
    final dynamic data = await _client.get(
      '/expenses',
      query: {'category': category, if (limit != null) 'limit': '$limit'},
    );
    final List<dynamic> list =
        data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list
        .map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ExpenseModel> createExpense({
    required String description,
    required double amount,
    required String currency,
    required DateTime spentAt,
    String? category,
    String? receiptUrl,
  }) async {
    final dynamic data = await _client.post('/expenses', body: {
      'description': description,
      'amount': amount,
      'currency': currency,
      'spentAt': _fmtDate(spentAt),
      if (category != null) 'category': category,
      if (receiptUrl != null && receiptUrl.isNotEmpty) 'receiptUrl': receiptUrl,
    });
    return ExpenseModel.fromJson(unwrapObject(data));
  }

  @override
  Future<ExpenseModel> updateExpense({
    required String id,
    String? description,
    double? amount,
    DateTime? spentAt,
    String? category,
    String? receiptUrl,
  }) async {
    final dynamic data = await _client.patch('/expenses/$id', body: {
      if (description != null) 'description': description,
      if (amount != null) 'amount': amount,
      if (spentAt != null) 'spentAt': _fmtDate(spentAt),
      if (category != null) 'category': category,
      if (receiptUrl != null) 'receiptUrl': receiptUrl,
    });
    return ExpenseModel.fromJson(unwrapObject(data));
  }

  @override
  Future<void> deleteExpense(String id) async {
    await _client.delete('/expenses/$id');
  }
}
