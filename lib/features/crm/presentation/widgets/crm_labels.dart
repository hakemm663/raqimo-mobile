import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/crm.dart';

String stageLabel(AppLocalizations l, DealStage s) => switch (s) {
      DealStage.fresh => l.crmStageNew,
      DealStage.qualified => l.crmStageQualified,
      DealStage.proposal => l.crmStageProposal,
      DealStage.negotiation => l.crmStageNegotiation,
      DealStage.won => l.crmStageWon,
      DealStage.lost => l.crmStageLost,
    };

Color stageColor(DealStage s) => switch (s) {
      DealStage.won => AppColors.positive,
      DealStage.lost => AppColors.warning,
      _ => AppColors.brandBlue,
    };

String kindLabel(AppLocalizations l, ActivityKind k) => switch (k) {
      ActivityKind.call => l.crmKindCall,
      ActivityKind.whatsapp => l.crmKindWhatsapp,
      ActivityKind.meeting => l.crmKindMeeting,
      ActivityKind.email => l.crmKindEmail,
      ActivityKind.note => l.crmKindNote,
      ActivityKind.followUp => l.crmFollowUp,
    };

IconData kindIcon(ActivityKind k) => switch (k) {
      ActivityKind.call => Icons.phone_outlined,
      ActivityKind.whatsapp => Icons.chat_outlined,
      ActivityKind.meeting => Icons.people_outline_rounded,
      ActivityKind.email => Icons.mail_outline_rounded,
      ActivityKind.note => Icons.sticky_note_2_outlined,
      ActivityKind.followUp => Icons.event_repeat_outlined,
    };

String leadStatusLabel(AppLocalizations l, LeadStatus s) => switch (s) {
      LeadStatus.fresh => l.crmLeadStatusNew,
      LeadStatus.contacted => l.crmLeadContacted,
      LeadStatus.qualified => l.crmLeadQualified,
      LeadStatus.unqualified => l.crmLeadUnqualified,
    };

/// What this person is to the business: a lead says how far they are.
String contactStatus(AppLocalizations l, Contact c) => switch (c.lifecycle) {
      Lifecycle.lead => leadStatusLabel(l, c.leadStatus),
      Lifecycle.prospect => l.crmLifeProspect,
      Lifecycle.customer => l.customer,
      Lifecycle.inactive => l.crmLifeInactive,
    };

/// One the app does not know is shown as it was sent.
String sourceLabel(AppLocalizations l, String s) => switch (s) {
      'instagram' => 'Instagram',
      'facebook' => 'Facebook',
      'messenger' => 'Messenger',
      'facebook_ads' => l.crmSrcFacebookAds,
      'instagram_ads' => l.crmSrcInstagramAds,
      'whatsapp' => l.crmKindWhatsapp,
      'tiktok' => l.crmSrcTiktok,
      'website' => l.crmSrcWebsite,
      'referral' => l.crmSrcReferral,
      'walk_in' => l.crmSrcWalkIn,
      'phone' => l.crmSrcPhone,
      'event' => l.crmSrcEvent,
      'other' => l.crmSrcOther,
      _ => s,
    };

/// "Today", "in 3 days", "2 days ago"; a date once it is more than a month off.
String relativeDay(AppLocalizations l, DateTime at) {
  final DateTime now = DateTime.now();
  final int days =
      DateTime.utc(at.year, at.month, at.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
  return switch (days) {
    0 => l.today,
    1 => l.crmTomorrow,
    -1 => l.crmYesterday,
    > 31 || < -31 => formatDate(at),
    > 0 => localDigits(l.crmInDays(days)),
    _ => localDigits(l.crmDaysAgo(-days)),
  };
}
