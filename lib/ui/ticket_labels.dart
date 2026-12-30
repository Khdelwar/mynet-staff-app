import '../l10n/app_localizations.dart';
import 'common.dart';

String statusLabel(AppLocalizations l, String? status) {
  return switch (status) {
    'open' => l.statusOpen,
    'assigned' => l.statusAssigned,
    'scheduled' => l.statusScheduled,
    'on_the_way' => l.statusOnTheWay,
    'in_progress' => l.statusInProgress,
    'resolved' => l.statusResolved,
    'reopened' => l.statusReopened,
    'closed' => l.statusClosed,
    _ => status ?? '',
  };
}

String priorityLabel(AppLocalizations l, String? priority) {
  return switch (priority) {
    'low' => l.priorityLow,
    'medium' => l.priorityMedium,
    'high' => l.priorityHigh,
    'urgent' => l.priorityUrgent,
    _ => priority ?? '',
  };
}

String outcomeLabel(AppLocalizations l, String outcome) {
  return switch (outcome) {
    'done' => l.outcomeDone,
    'no_issue' => l.outcomeNoIssue,
    'duplicate' => l.outcomeDuplicate,
    'cancelled' => l.outcomeCancelled,
    _ => outcome,
  };
}

String roleLabel(AppLocalizations l, String? role) {
  return switch (role) {
    'main' => l.roleMain,
    'helper' => l.roleHelper,
    _ => '',
  };
}

BadgeTone statusTone(String? status) => switch (status) {
  'resolved' || 'closed' => BadgeTone.success,
  'in_progress' || 'on_the_way' => BadgeTone.info,
  'reopened' => BadgeTone.warning,
  _ => BadgeTone.neutral,
};

BadgeTone priorityTone(String? priority) => switch (priority) {
  'urgent' => BadgeTone.danger,
  'high' => BadgeTone.warning,
  _ => BadgeTone.neutral,
};

/// The ERP's client status in the app's language; unknown ones as sent.
String clientStatusLabel(AppLocalizations l, String? status) =>
    switch (status) {
      'active' => l.clientActive,
      'expired' => l.clientExpired,
      'partial_paid' => l.clientPartialPaid,
      'disabled' => l.clientDisabled,
      'graced' => l.clientGraced,
      'left' || 'permanent_left' => l.clientLeft,
      'pending' => l.clientPending,
      _ => status ?? '',
    };

BadgeTone clientStatusTone(String? status) => switch (status) {
  'active' => BadgeTone.success,
  'expired' || 'disabled' => BadgeTone.danger,
  'partial_paid' || 'graced' || 'pending' => BadgeTone.warning,
  _ => BadgeTone.neutral,
};
