import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../invoices/domain/entities/invoice_quota.dart';
import '../../../invoices/domain/usecases/invoice_actions.dart';
import '../../../workspace/domain/entities/workspace_entities.dart';
import '../../../workspace/domain/usecases/workspace_usecases.dart';
import '../entities/plan.dart';
import '../entities/subscription.dart';
import '../repositories/billing_repository.dart';

class GetPlans {
  const GetPlans(this._repo);
  final BillingRepository _repo;
  Future<Either<Failure, List<Plan>>> call() => _repo.getPlans();
}

class GetSubscription {
  const GetSubscription(this._repo);
  final BillingRepository _repo;
  Future<Either<Failure, Subscription>> call() => _repo.getSubscription();
}

/// Puts together what each part counts for itself. One that fails is left out.
class GetPlanUsage {
  const GetPlanUsage(this._repo, this._quota, this._team);
  final BillingRepository _repo;
  final GetInvoiceQuota _quota;
  final GetTeam _team;

  Future<PlanUsage> call(Subscription sub) async {
    final (
      Either<Failure, InvoiceQuota> quota,
      Either<Failure, List<TeamMember>> team,
      Either<Failure, PlanUse> ai,
      Either<Failure, int> messages,
    ) = await (_quota(const NoParams()), _team(const NoParams()), _repo.getAiUse(), _repo.getWhatsAppMessages()).wait;
    final InvoiceQuota? q = quota.toNullable();
    return PlanUsage(
      invoices: q == null ? null : (used: q.used, limit: q.limit),
      invoicesReset: q?.limit == null ? null : DateTime.tryParse(q?.resetsAt ?? ''),
      // The owner does not take a place.
      team: team
          .map((List<TeamMember> all) =>
              (used: all.where((TeamMember m) => m.role != WorkRole.owner).length, limit: sub.teamLimit))
          .toNullable(),
      aiToday: ai.toNullable(),
      messages: messages.toNullable(),
    );
  }
}

class StartCheckout {
  const StartCheckout(this._repo);
  final BillingRepository _repo;
  Future<Either<Failure, Checkout>> call(String planId) => _repo.checkout(planId);
}

class GetCheckoutStatus {
  const GetCheckoutStatus(this._repo);
  final BillingRepository _repo;
  Future<Either<Failure, CheckoutStatus>> call(String orderId) => _repo.checkoutStatus(orderId);
}

class CancelSubscription {
  const CancelSubscription(this._repo);
  final BillingRepository _repo;
  Future<Either<Failure, Unit>> call() => _repo.cancel();
}
