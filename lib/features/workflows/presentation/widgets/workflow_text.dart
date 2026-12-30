import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/ui.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/flow_run.dart';
import '../../domain/entities/workflow.dart';

/// What a workflow does, in one or two sentences. Null for one this version of
/// the app does not know yet.
String? workflowAbout(AppLocalizations l, String key) => switch (key) {
      'sale' => l.flowWhatSale,
      'get' => l.flowWhatGet,
      'cost' => l.flowWhatCost,
      'back' => l.flowWhatBack,
      'brief' => l.flowWhatBrief,
      'ads' => l.flowWhatAds,
      'season' => l.flowWhatSeason,
      'grow' => l.flowWhatGrow,
      'care' => l.flowWhatCare,
      'paid' => l.flowWhatPaid,
      'setup' => l.flowWhatSetup,
      'team' => l.flowWhatTeam,
      'till' => l.flowWhatTill,
      'kitchen' => l.flowWhatKitchen,
      _ => null,
    };

IconData workflowIcon(String key) => switch (key) {
      'sale' => Icons.forum_outlined,
      'get' => Icons.inventory_2_outlined,
      'cost' => Icons.savings_outlined,
      'back' => Icons.favorite_border_rounded,
      'brief' => Icons.wb_sunny_outlined,
      'ads' => Icons.campaign_outlined,
      'season' => Icons.celebration_outlined,
      'grow' => Icons.trending_up_rounded,
      'care' => Icons.support_agent_rounded,
      'paid' => Icons.payments_outlined,
      'setup' => Icons.checklist_rounded,
      'team' => Icons.group_outlined,
      'till' => Icons.point_of_sale_outlined,
      'kitchen' => Icons.soup_kitchen_outlined,
      _ => Icons.bolt_outlined,
    };

/// The page of an automation that is set there and not here.
String? workflowPage(String key) => switch (key) {
      'care' => '/messages',
      'paid' => '/payment-reminders',
      'setup' => '/settings/checklists',
      'team' => '/tasks',
      'till' => '/pos/review',
      _ => null,
    };

/// How far it goes alone, with its limit. Alone without a limit still asks.
(String, RqStatusTone) flowModeText(AppLocalizations l, Workflow w, String currency) => switch (w.mode) {
      FlowMode.off => (l.flowOff, RqStatusTone.neutral),
      FlowMode.auto when w.limited => (w.autoUpTo ?? 0) > 0
          ? (l.flowAutoUpTo(formatMoney(w.autoUpTo!, currencyCode: currency)), RqStatusTone.positive)
          : (l.flowAsks, RqStatusTone.warning),
      FlowMode.auto => (l.flowAuto, RqStatusTone.positive),
      _ => (l.flowAsks, RqStatusTone.warning),
    };

(String, RqStatusTone) runStatusText(AppLocalizations l, RunStatus s) => switch (s) {
      RunStatus.running => (l.flowRunRunning, RqStatusTone.info),
      RunStatus.waiting => (l.flowRunWaiting, RqStatusTone.warning),
      RunStatus.done => (l.flowRunDone, RqStatusTone.positive),
      RunStatus.stopped => (l.flowRunStopped, RqStatusTone.neutral),
      RunStatus.failed => (l.flowRunFailed, RqStatusTone.warning),
    };

String? runOutcomeText(AppLocalizations l, String? outcome) => switch (outcome) {
      'order_created' => l.flowOutOrder,
      'quote_created' => l.flowOutQuote,
      'not_available' => l.flowOutNoStock,
      'sold_out' => l.flowOutSold,
      'rejected' => l.flowOutRefused,
      'expired' || 'no_answer' => l.flowOutNobody,
      'purchase_ready' => l.flowOutPurchase,
      'enough' => l.flowOutEnough,
      'kept' => l.flowOutKept,
      'stopped' => l.flowOutStopped,
      'messaged' => l.flowOutMessaged,
      'follow_up' => l.flowOutFollowUp,
      'draft_ready' => l.flowOutDraft,
      'task_ready' => l.flowOutTask,
      'told' => l.flowOutTold,
      'replaced' => l.flowOutReplaced,
      'error' => l.flowOutError,
      _ => null,
    };

IconData flowStepIcon(FlowStepKind k) => switch (k) {
      FlowStepKind.check => Icons.search_rounded,
      FlowStepKind.ai => Icons.auto_awesome_outlined,
      FlowStepKind.action => Icons.bolt_outlined,
      FlowStepKind.approval => Icons.how_to_reg_outlined,
      FlowStepKind.message => Icons.chat_outlined,
      FlowStepKind.wait => Icons.schedule_rounded,
    };

/// Amber is the person's step, blue is Raqimo's.
Color flowStepColor(FlowStepKind k) => k == FlowStepKind.approval ? AppColors.warning : AppColors.brandBlue;

/// What a run is about, when the app has a page for it.
({String label, String path})? runRecord(AppLocalizations l, FlowRun r) => switch ((r.subjectType, r.subjectId)) {
      ('orders', final String id) => (label: l.flowOpenOrder, path: '/orders/$id'),
      ('proposals', final String id) => (label: l.flowOpenQuote, path: '/proposals/$id'),
      ('products', final String id) => (label: l.flowOpenProduct, path: '/products/$id'),
      ('customers', final String id) => (label: l.flowOpenCustomer, path: '/people/$id'),
      ('social_posts', final String id) => (label: l.flowOpenPost, path: '/posts?post=$id'),
      ('recurring_expenses', _) => (label: l.flowOpenExpenses, path: '/expenses'),
      _ => null,
    };
