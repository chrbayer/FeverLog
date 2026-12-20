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
      other:
          '$count readings and all medications and episodes will be permanently deleted with it.',
      one: 'One reading and all medications and episodes will be permanently deleted with it.',
      zero: 'Its medications and episodes will be permanently deleted with it.',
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
      'All profiles with their data and all settings will be replaced with the contents of the backup.';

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

  @override
  String get tabLog => 'Log';

  @override
  String get tabAnalysis => 'Analysis';

  @override
  String get tabEpisodes => 'Episodes';

  @override
  String get noEntries => 'No entries yet';

  @override
  String get addMedication => 'Record medication';

  @override
  String get newMedication => 'New medication';

  @override
  String get editMedication => 'Edit medication';

  @override
  String get medication => 'Medication';

  @override
  String get medications => 'Medications';

  @override
  String get medicationDeleted => 'Medication deleted';

  @override
  String get dose => 'Dose';

  @override
  String get doseHint => 'e.g. 250 mg or 5 ml';

  @override
  String get kind => 'Kind';

  @override
  String get kindAntipyretic => 'Fever reducer';

  @override
  String get kindAntibiotic => 'Antibiotic';

  @override
  String get kindCortisone => 'Cortisone';

  @override
  String get kindOther => 'Other';

  @override
  String get paracetamol => 'Paracetamol';

  @override
  String get ibuprofen => 'Ibuprofen';

  @override
  String get newEpisode => 'New episode';

  @override
  String get editEpisode => 'Edit episode';

  @override
  String get addEpisode => 'Episode';

  @override
  String get episodeDeleted => 'Episode deleted, its readings are kept';

  @override
  String get noEpisodes =>
      'An episode groups all readings and medications of one illness, for example “Flu”.';

  @override
  String get episodeNameHint => 'e.g. Flu';

  @override
  String get episodeStart => 'Start';

  @override
  String get episodeEnd => 'End';

  @override
  String get episodeRunning => 'Still ongoing';

  @override
  String get episodeRunningHint => 'New readings are included automatically';

  @override
  String get episodeEndBeforeStart => 'The end is before the start';

  @override
  String since(String date) {
    return 'since $date';
  }

  @override
  String get showAnalysis => 'Show analysis';

  @override
  String episodeOverlaps(String name) {
    return 'Overlaps with “$name”';
  }

  @override
  String measurementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count readings',
      one: 'One reading',
      zero: 'No readings',
    );
    return '$_temp0';
  }

  @override
  String maxValue(String value) {
    return 'max. $value';
  }

  @override
  String get range24h => '24 hours';

  @override
  String get range7d => '7 days';

  @override
  String get range30d => '30 days';

  @override
  String get rangeCustom => 'Dates…';

  @override
  String get noMeasurementsInRange => 'No readings in this period';

  @override
  String get statMax => 'Highest';

  @override
  String get statMin => 'Lowest';

  @override
  String get statAverage => 'Average';

  @override
  String get statCount => 'Readings';

  @override
  String statFeverTime(String value) {
    return 'Time with fever from $value (estimated)';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get correctedNote => 'Corrected by site';

  @override
  String chartLabel(int count, String min, String max) {
    return 'Temperature chart, $count readings, $min to $max';
  }

  @override
  String get dayTimeFilter => 'Time of day…';

  @override
  String dayTimeAround(String time) {
    return 'around $time';
  }

  @override
  String dayTimeTolerance(int minutes) {
    return '± $minutes min';
  }
}
