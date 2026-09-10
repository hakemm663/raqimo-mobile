import '../../../../core/api/backend_api_client.dart';
import '../models/expense_model.dart';

class ExpenseRemoteDataSource {
  const ExpenseRemoteDataSource(this._client);
  final BackendApiClient _client;

  Future<List<ExpenseModel>> getExpenses({String? category}) async {
    final dynamic data = await _client.get(
      '/expenses',
      query: {'category': category},
    );
    final List<dynamic> list =
        data is List ? data : (data['data'] as List<dynamic>? ?? []);
    return list.map((e) => ExpenseModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ExpenseModel> createExpense({
    required String description,
    required double amount,
    required String currencyCode,
    required DateTime date,
    String? category,
    String? notes,
  }) async {
    final dynamic data = await _client.post('/expenses', body: {
      'description': description,
      'amount': amount,
      'currency_code': currencyCode,
      'date': '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
      if (category != null) 'category': category,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    });
    return ExpenseModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteExpense(String id) async {
    await _client.delete('/expenses/$id');
  }
}
