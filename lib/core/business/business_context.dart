import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

part 'business_context_state.dart';

class BusinessContextCubit extends Cubit<BusinessContextState> {
  BusinessContextCubit() : super(const BusinessContextInitial());

  static const String _base = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:3001/api/v1',
  );

  String? get businessId =>
      state is BusinessContextLoaded ? (state as BusinessContextLoaded).businessId : null;

  Future<void> load() async {
    emit(const BusinessContextLoading());
    try {
      final token =
          Supabase.instance.client.auth.currentSession?.accessToken ?? '';
      final res = await http.get(
        Uri.parse('$_base/businesses'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (res.statusCode != 200) {
        emit(BusinessContextError('Could not load business (${res.statusCode})'));
        return;
      }
      final List<dynamic> list = jsonDecode(res.body) as List<dynamic>;
      if (list.isEmpty) {
        emit(const BusinessContextError('No business found for this account.'));
        return;
      }
      final businesses = list
          .map((e) => BusinessSummary.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(BusinessContextLoaded(
        businessId: businesses.first.id,
        businessName: businesses.first.name,
        allBusinesses: businesses,
      ));
    } catch (e) {
      emit(BusinessContextError(e.toString()));
    }
  }

  void switchTo(BusinessSummary business) {
    if (state is BusinessContextLoaded) {
      emit((state as BusinessContextLoaded)
          .copyWith(businessId: business.id, businessName: business.name));
    }
  }

  void reset() => emit(const BusinessContextInitial());
}
