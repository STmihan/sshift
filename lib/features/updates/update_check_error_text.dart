import 'package:flutter/widgets.dart';

import '../../core/utils/formatters.dart';
import '../../domain/models/updates_rate_limited_exception.dart';
import '../../l10n/app_localizations.dart';

String updateCheckErrorText(BuildContext context, Exception error) {
  final l = AppLocalizations.of(context);

  if (error is! UpdatesRateLimitedException) {
    return l.updateCheckFailed;
  }

  final retryAt = error.retryAt;

  if (retryAt == null) {
    return l.updateCheckRateLimited;
  }

  return l.updateCheckRateLimitedUntil(formatTime(context, retryAt.hour * 60 + retryAt.minute));
}
