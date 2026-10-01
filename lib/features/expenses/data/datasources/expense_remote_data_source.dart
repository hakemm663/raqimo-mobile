import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/api/backend_api_client.dart';
import '../../../../core/api/api_response.dart';
import '../../domain/entities/receipt_draft.dart';
import '../models/expense_model.dart';

abstract interface class ExpenseRemoteDataSource {
  Future<List<ExpenseModel>> getExpenses({String? category, int? limit});
  Future<ExpenseModel> createExpense({
    required String description,
    required double amount,
    String? currency,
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
  Future<ReceiptDraft> scanReceipt(List<int> bytes, String contentType);
  Future<void> attachReceipt(String expenseId, List<int> bytes, String contentType);
  Future<String> receiptUrl(String expenseId);
}

class ExpenseRemoteDataSourceImpl implements ExpenseRemoteDataSource {
  const ExpenseRemoteDataSourceImpl(this._client);
  final BackendApiClient _client;

  static String _fmtDate(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<List<ExpenseModel>> getExpenses({String? category, int? limit}) async {
    final dynamic data = limit != null
        ? await _client.get('/expenses', query: {'category': category, 'limit': '$limit'})
        : await _client.getAll('/expenses', query: {'category': category});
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
    String? currency,
    required DateTime spentAt,
    String? category,
    String? receiptUrl,
  }) async {
    final dynamic data = await _client.post('/expenses', body: {
      'description': description,
      'amount': amount,
      if (currency != null) 'currency': currency,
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

  static const String _bucket = 'expense-receipts';
  static const Map<String, String> _ext = <String, String>{
    'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp', 'image/heic': 'heic', 'application/pdf': 'pdf',
  };

  @override
  Future<ReceiptDraft> scanReceipt(List<int> bytes, String contentType) async {
    final dynamic data = await _client.post('/expenses/receipt/scan', body: {
      'imageBase64': base64Encode(bytes),
      'contentType': contentType,
    });
    final Map<String, dynamic> m = unwrapObject(data);
    final Map<String, dynamic> d = (m['draft'] as Map?)?.cast<String, dynamic>() ?? const <String, dynamic>{};
    return ReceiptDraft(
      amount: (d['amount'] as num?)?.toDouble(),
      spentAt: DateTime.tryParse(d['spentAt'] as String? ?? ''),
      category: d['category'] as String?,
      description: d['description'] as String?,
      isReceipt: m['isReceipt'] as bool? ?? true,
    );
  }

  /// Signed upload straight to the private bucket (minted by the backend
  /// under the user's own JWT), then the backend links it to the expense.
  @override
  Future<void> attachReceipt(String expenseId, List<int> bytes, String contentType) async {
    final dynamic slot = await _client.post('/expenses/$expenseId/receipt/upload-url', body: {
      'fileName': 'receipt.${_ext[contentType] ?? 'jpg'}',
      'contentType': contentType,
      'fileSizeBytes': bytes.length,
    });
    final Map<String, dynamic> m = unwrapObject(slot);
    final String path = m['storagePath'] as String;
    try {
      await Supabase.instance.client.storage.from(_bucket).uploadBinaryToSignedUrl(
            path,
            m['token'] as String,
            Uint8List.fromList(bytes),
            FileOptions(contentType: contentType),
          );
    } on StorageException catch (e) {
      throw BackendApiException(0, e.message, isNetwork: true);
    }
    await _client.post('/expenses/$expenseId/receipt/complete', body: {'storagePath': path});
  }

  @override
  Future<String> receiptUrl(String expenseId) async {
    final dynamic data = await _client.get('/expenses/$expenseId/receipt/url');
    return unwrapObject(data)['signedUrl'] as String;
  }
}
