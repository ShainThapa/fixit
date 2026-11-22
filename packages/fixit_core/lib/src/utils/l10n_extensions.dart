import 'package:flutter/widgets.dart';

import '../../l10n/generated/app_localizations.dart';
import '../models/enums.dart';

extension L10nContext on BuildContext {
  /// Shorthand: `context.l10n.signIn`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

extension DistrictL10n on District {
  String label(AppLocalizations l10n) => switch (this) {
    District.kathmandu => l10n.districtKathmandu,
    District.lalitpur => l10n.districtLalitpur,
    District.bhaktapur => l10n.districtBhaktapur,
  };
}

extension VerificationStatusL10n on VerificationStatus {
  String label(AppLocalizations l10n) => switch (this) {
    VerificationStatus.draft => l10n.verificationDraft,
    VerificationStatus.pending => l10n.verificationPending,
    VerificationStatus.approved => l10n.verificationApproved,
    VerificationStatus.needsInfo => l10n.verificationNeedsInfo,
    VerificationStatus.rejected => l10n.verificationRejected,
  };
}
