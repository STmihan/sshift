// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SShift';

  @override
  String appVersion(String app, String version) {
    return '$app $version';
  }

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navReports => 'Reports';

  @override
  String get navShifts => 'Shifts';

  @override
  String get navSettings => 'Settings';

  @override
  String get shift => 'Shift';

  @override
  String get event => 'Event';

  @override
  String get addShift => 'Add Shift';

  @override
  String get newShift => 'New Shift';

  @override
  String get untitled => 'Untitled';

  @override
  String get title => 'Title';

  @override
  String get icon => 'Icon';

  @override
  String get color => 'Color';

  @override
  String get allDay => 'All Day';

  @override
  String get start => 'Start';

  @override
  String get end => 'End';

  @override
  String get nextDay => '(next day)';

  @override
  String get breakLabel => 'Break';

  @override
  String get none => 'None';

  @override
  String get notes => 'Notes';

  @override
  String get notesBold => 'Bold';

  @override
  String get notesItalic => 'Italic';

  @override
  String get notesUnderline => 'Underline';

  @override
  String get notesStrikethrough => 'Strikethrough';

  @override
  String get notesHeading => 'Heading';

  @override
  String get notesSubheading => 'Subheading';

  @override
  String get notesBulletList => 'Bullet list';

  @override
  String get notesNumberedList => 'Numbered list';

  @override
  String get notesChecklist => 'Checklist';

  @override
  String get notesClearFormat => 'Clear formatting';

  @override
  String get notesUndo => 'Undo';

  @override
  String get notesRedo => 'Redo';

  @override
  String get location => 'Location';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get today => 'Today';

  @override
  String get done => 'Done';

  @override
  String doneCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get defaultValues => 'Default values';

  @override
  String get paintHint => 'Pick a shift and tap days';

  @override
  String get pay => 'Pay';

  @override
  String get payNone => 'None';

  @override
  String get payFixed => 'Fixed';

  @override
  String get payHourly => 'Hourly';

  @override
  String get payAmount => 'Amount';

  @override
  String get payRate => 'Rate per hour';

  @override
  String get payFromPrevious => 'From previous';

  @override
  String payPerHour(String amount) {
    return '$amount/h';
  }

  @override
  String get perHourSuffix => '/h';

  @override
  String payHourlyTotal(String hours, String rate, String total) {
    return '$hours × $rate = $total';
  }

  @override
  String get defaultPay => 'Default pay';

  @override
  String minutesShort(int m) {
    return '${m}m';
  }

  @override
  String hoursShort(int h) {
    return '${h}h';
  }

  @override
  String hoursMinutesShort(int h, int m) {
    return '${h}h ${m}m';
  }

  @override
  String hoursValue(String hours) {
    return '$hours h';
  }

  @override
  String get attachments => 'Files';

  @override
  String attachmentsCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get attachPhotoVideo => 'Photo or video';

  @override
  String get attachFile => 'File';

  @override
  String attachmentsLimit(int max) {
    return 'Up to $max files';
  }

  @override
  String get deleteAttachment => 'Delete file?';

  @override
  String get openFileFailed => 'Can\'t open the file';

  @override
  String deleteShiftsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Delete shifts?',
      one: 'Delete shift?',
    );
    return '$_temp0';
  }

  @override
  String deleteShiftsBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'All shifts of this type on this day will be deleted with their notes and files.',
      one: 'Its own title, icon, color, notes and files will be deleted too.',
    );
    return '$_temp0';
  }

  @override
  String get deleteEventTitle => 'Delete event?';

  @override
  String get deleteEntryBody => 'Its notes and files will be deleted too. This can\'t be undone.';

  @override
  String get deleteShiftTypeTitle => 'Delete shift type?';

  @override
  String get deleteShiftTypeBody => 'All shifts of this type will also be removed from the calendar.';

  @override
  String get pickMonth => 'Select month';

  @override
  String monthRange(String from, String to) {
    return '$from - $to';
  }

  @override
  String monthsSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '$count month',
    );
    return '$_temp0';
  }

  @override
  String get reportsTitle => 'Reports';

  @override
  String get earned => 'Earned';

  @override
  String changeVsPrevMonth(int percent) {
    return '$percent% vs last month';
  }

  @override
  String shiftsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shifts',
      one: '$count shift',
    );
    return '$_temp0';
  }

  @override
  String shiftTotals(int count, String duration) {
    return '$count× · $duration';
  }

  @override
  String eventsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count events',
      one: '$count event',
    );
    return '$_temp0';
  }

  @override
  String unpaidCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries without pay',
      one: '$count entry without pay',
    );
    return '$_temp0';
  }

  @override
  String get reportsMultiHint => 'Hold a month to add it to the report';

  @override
  String get byShiftType => 'By shift type';

  @override
  String get events => 'Events';

  @override
  String get lastMonths => 'Last 6 months';

  @override
  String get reportEmpty => 'Nothing earned this month yet';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get firstDayOfWeek => 'First day of week';

  @override
  String get timeFormat => 'Time format';

  @override
  String get timeFormat24 => '24-hour';

  @override
  String get timeFormat12 => '12-hour (AM/PM)';

  @override
  String get currency => 'Currency';

  @override
  String get compactMode => 'Compact mode';

  @override
  String get system => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get logs => 'Logs';

  @override
  String get notifications => 'Reminder notifications';

  @override
  String get notificationsDenied => 'Notifications are turned off for SShift in system settings';

  @override
  String get remindersChannel => 'Reminders';

  @override
  String get reminder => 'Reminder';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get reminderAtStart => 'At start time';

  @override
  String reminderMinutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String reminderHoursBefore(int hours) {
    return '$hours h before';
  }

  @override
  String get reminderDayBefore => '1 day before';

  @override
  String get reminderOnDay => 'On the day';

  @override
  String get reminderAllDayDayBefore => 'The day before';

  @override
  String reminderToday(String span) {
    return 'Today, $span';
  }

  @override
  String reminderTomorrow(String span) {
    return 'Tomorrow, $span';
  }

  @override
  String reminderOnDate(String date, String span) {
    return '$date, $span';
  }

  @override
  String get autoCheckUpdates => 'Check for updates automatically';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get updateChannel => 'Update channel';

  @override
  String get updateChannelStable => 'Stable';

  @override
  String get updateChannelDev => 'Dev';

  @override
  String get newVersionAvailable => 'New version available';

  @override
  String get upToDate => 'You have the latest version';

  @override
  String get updateCheckFailed => 'Couldn\'t check for updates';

  @override
  String get updateCheckRateLimited =>
      'GitHub is temporarily limiting update checks. Try again later or turn off your VPN';

  @override
  String updateCheckRateLimitedUntil(String time) {
    return 'GitHub is temporarily limiting update checks. Try again after $time or turn off your VPN';
  }

  @override
  String updateAvailable(String version) {
    return 'Version $version is available';
  }

  @override
  String get updateInstalledVersion => 'Installed version';

  @override
  String get updateDownloadSize => 'Download size';

  @override
  String get whatsNew => 'What\'s new';

  @override
  String get updateNow => 'Update';

  @override
  String get installUpdate => 'Install';

  @override
  String get updateLater => 'Later';

  @override
  String get downloadingUpdate => 'Downloading…';

  @override
  String downloadProgress(String received, String total, int percent) {
    return '$received of $total · $percent%';
  }

  @override
  String get downloadFailed => 'Couldn\'t download the update';

  @override
  String get installFailed => 'Couldn\'t open the installer';

  @override
  String get retry => 'Retry';

  @override
  String megabytes(String value) {
    return '$value MB';
  }

  @override
  String get openLinkFailed => 'Can\'t open the link';

  @override
  String get dataExport => 'Export data';

  @override
  String get dataImport => 'Import data';

  @override
  String get backupShiftTypes => 'Shift types';

  @override
  String get backupShifts => 'Shifts';

  @override
  String get backupEvents => 'Events';

  @override
  String get backupFiles => 'Files';

  @override
  String backupFilesValue(int count, String size) {
    return '$count · $size';
  }

  @override
  String get backupCreatedAt => 'Created';

  @override
  String get backupIncludeFiles => 'Include files';

  @override
  String get backupExportAction => 'Export';

  @override
  String get backupExportFailed => 'Couldn\'t export data';

  @override
  String get backupImportWarning =>
      'All current shift types, shifts, events and files will be deleted and replaced with the data from the backup.';

  @override
  String get backupImportAction => 'Replace data';

  @override
  String get backupImportDone => 'Data imported';

  @override
  String get backupImportFailed => 'Couldn\'t import data';

  @override
  String get backupUnrecognized => 'This is not an SShift backup file';

  @override
  String get backupNewerVersion => 'The backup was made by a newer version of SShift. Update the app first.';

  @override
  String get backupCorrupted => 'The backup file is damaged';

  @override
  String get backupModeMerge => 'Add';

  @override
  String get backupModeReplace => 'Replace';

  @override
  String get backupMergeHint =>
      'New records from the backup will be added. Records already in the app stay as they are.';

  @override
  String get backupMergeAction => 'Import';

  @override
  String backupMergeDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count records',
      one: 'Added $count record',
      zero: 'Nothing new to add',
    );
    return '$_temp0';
  }

  @override
  String get dataDeleteAll => 'Delete all data';

  @override
  String get dataDeleteAllTitle => 'Delete all data?';

  @override
  String get dataDeleteAllBody =>
      'All shift types, shifts, events and files will be deleted from this device. This can\'t be undone. Settings will stay.';

  @override
  String deleteCountdown(int seconds) {
    return 'Delete ($seconds)';
  }

  @override
  String get dataDeleted => 'All data deleted';

  @override
  String get dataDeleteFailed => 'Couldn\'t delete data';
}
