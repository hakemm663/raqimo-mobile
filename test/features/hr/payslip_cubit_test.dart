import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:raqimo/core/error/failures.dart';
import 'package:raqimo/features/hr/domain/entities/payslip.dart';
import 'package:raqimo/features/hr/domain/repositories/payslip_repository.dart';
import 'package:raqimo/features/hr/domain/usecases/payslip_usecases.dart';
import 'package:raqimo/features/hr/presentation/cubit/payslip_cubit.dart';

// ---------------------------------------------------------------------------
// Hand-made fake repository — uses GET /hr/employees/{id}/payslips
// ---------------------------------------------------------------------------

class _FakePayslipRepo implements PayslipRepository {
  List<Payslip>? listResult;
  Failure? listFailure;

  @override
  Future<Either<Failure, List<Payslip>>> myPayslips(String employeeId) async =>
      listFailure != null ? left(listFailure!) : right(listResult ?? <Payslip>[]);
}

Payslip _ps(String id, {DateTime? paidAt}) => Payslip(
      id: id,
      employeeId: 'emp-1',
      periodMonth: '2026-12',
      gross: 15000,
      deductions: 2000,
      net: 13000,
      createdAt: DateTime(2026, 12, 1),
      paidAt: paidAt,
    );

void main() {
  group('PayslipCubit.load', () {
    test('emits PayslipLoaded on success', () async {
      final _FakePayslipRepo repo = _FakePayslipRepo()
        ..listResult = <Payslip>[_ps('1', paidAt: DateTime(2026, 12, 25)), _ps('2')];
      final PayslipCubit cubit = PayslipCubit(GetMyPayslips(repo));
      await cubit.load('emp-1');
      expect(cubit.state, isA<PayslipLoaded>());
      expect((cubit.state as PayslipLoaded).payslips.length, 2);
      await cubit.close();
    });

    test('emits PayslipEmpty when list is empty', () async {
      final _FakePayslipRepo repo = _FakePayslipRepo()..listResult = <Payslip>[];
      final PayslipCubit cubit = PayslipCubit(GetMyPayslips(repo));
      await cubit.load('emp-1');
      expect(cubit.state, isA<PayslipEmpty>());
      await cubit.close();
    });

    test('emits PayslipFailed on network error', () async {
      final _FakePayslipRepo repo = _FakePayslipRepo()
        ..listFailure = const NetworkFailure();
      final PayslipCubit cubit = PayslipCubit(GetMyPayslips(repo));
      await cubit.load('emp-1');
      expect(cubit.state, isA<PayslipFailed>());
      await cubit.close();
    });

    test('payslip isPaid reflects paidAt presence', () {
      expect(_ps('1', paidAt: DateTime(2026, 12, 25)).isPaid, isTrue);
      expect(_ps('2').isPaid, isFalse);
    });

    test('passes employeeId to repo (GET /hr/employees/{id}/payslips)', () async {
      String? capturedId;
      // ignore: prefer_function_declarations_over_variables
      final _FakePayslipRepo repo = _FakePayslipRepo()
        ..listResult = <Payslip>[];
      // Wrap to capture
      final _CapturingRepo capturing = _CapturingRepo(repo, (id) => capturedId = id);
      final PayslipCubit cubit = PayslipCubit(GetMyPayslips(capturing));
      await cubit.load('emp-42');
      expect(capturedId, equals('emp-42'));
      await cubit.close();
    });
  });
}

class _CapturingRepo implements PayslipRepository {
  _CapturingRepo(this._inner, this._onCall);
  final PayslipRepository _inner;
  final void Function(String) _onCall;
  @override
  Future<Either<Failure, List<Payslip>>> myPayslips(String employeeId) {
    _onCall(employeeId);
    return _inner.myPayslips(employeeId);
  }
}
