import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:raqimo/features/approvals/presentation/cubit/waiting_cubit.dart';

/// A page of Home or Work with [count] things waiting; the default is none.
class FakeWaiting extends Cubit<WaitingState> with Fake implements WaitingCubit {
  FakeWaiting([this.count = 0]) : super(const WaitingLoading());
  @override
  final int count;
}
