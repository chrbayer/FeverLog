// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FeverLog';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get settings => 'Settings';

  @override
  String get loadError => 'The data could not be loaded.';

  @override
  String get addMeasurement => 'Reading';

  @override
  String get newMeasurement => 'New reading';

  @override
  String get editMeasurement => 'Edit reading';

  @override
  String get noMeasurements => 'No readings yet';

  @override
  String get lastMeasurement => 'Latest reading';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String estimateValue(String value) {
    return 'estimated $value';
  }

  @override
  String get temperature => 'Temperature';

  @override
  String temperatureInvalid(String min, String max) {
    return 'Enter a value from $min to $max';
  }

  @override
  String get site => 'Site';

  @override
  String get siteRectal => 'Rectal';

  @override
  String get siteOral => 'Oral';

  @override
  String get siteEar => 'Ear';

  @override
  String get siteForehead => 'Forehead';

  @override
  String get siteArmpit => 'Armpit';

  @override
  String get method => 'Method';

  @override
  String get methodContact => 'Contact';

  @override
  String get methodInfrared => 'Infrared';

  @override
  String get date => 'Date';

  @override
  String get time => 'Time';

  @override
  String get timeInFuture => 'This time is in the future';

  @override
  String get note => 'Note';

  @override
  String get measurementDeleted => 'Reading deleted';

  @override
  String get levelNone => 'No fever';

  @override
  String get levelElevated => 'Elevated';

  @override
  String get levelFever => 'Fever';

  @override
  String get levelHigh => 'High fever';

  @override
  String get profiles => 'Profiles';

  @override
  String get newProfile => 'New profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get firstProfileHint =>
      'First create a profile for the readings to belong to.';

  @override
  String get name => 'Name';

  @override
  String get nameMissing => 'Enter a name';

  @override
  String get color => 'Color';

  @override
  String colorNumber(int number) {
    return 'Color $number';
  }

  @override
  String get birthDate => 'Date of birth (optional)';

  @override
  String get remove => 'Remove';

  @override
  String get defaultProfile => 'Default profile';

  @override
  String get defaultProfileHint => 'Selected when the app starts';

  @override
  String deleteProfileTitle(String name) {
    return 'Delete profile “$name”?';
  }

  @override
  String deleteProfileBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count readings will be permanently deleted with it.',
      one: 'One reading will be permanently deleted with it.',
      zero: 'The profile has no readings.',
    );
    return '$_temp0';
  }

  @override
  String get unit => 'Unit';

  @override
  String get correction => 'Correct by site';

  @override
  String get correctionHint =>
      'Shows an estimated core temperature next to the reading. There is no generally valid conversion; the values are only a rough guide.';

  @override
  String decrease(String site) {
    return '$site: decrease';
  }

  @override
  String increase(String site) {
    return '$site: increase';
  }

  @override
  String get backup => 'Backup';

  @override
  String get backupExport => 'Create backup';

  @override
  String get backupNever => 'Never backed up';

  @override
  String backupLast(String date) {
    return 'Last: $date';
  }

  @override
  String get backupImport => 'Restore backup';

  @override
  String get backupPlain => 'The file is not encrypted';

  @override
  String get backupImportTitle => 'Replace all data?';

  @override
  String get backupImportBody =>
      'All profiles, readings and settings will be replaced with the contents of the backup.';

  @override
  String get replace => 'Replace';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count readings restored',
      one: 'One reading restored',
    );
    return '$_temp0';
  }

  @override
  String get backupNotABackup =>
      'This is not a readable FeverLog backup. Nothing was changed.';

  @override
  String get backupTooNew =>
      'This backup comes from a newer version of the app. Nothing was changed.';

  @override
  String get backupFailed => 'That did not work. Your data is unchanged.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get startupErrorTitle => 'The database cannot be opened';

  @override
  String get startupErrorBody =>
      'Your readings are still on the device. Do not uninstall the app or clear its data. As a precaution, you can export the database files here.';

  @override
  String get startupErrorShare => 'Share database';
}
