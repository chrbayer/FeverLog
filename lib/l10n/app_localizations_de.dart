// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'FeverLog';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get undo => 'Rückgängig';

  @override
  String get settings => 'Einstellungen';

  @override
  String get loadError => 'Die Daten konnten nicht geladen werden.';

  @override
  String get addMeasurement => 'Messung';

  @override
  String get newMeasurement => 'Neue Messung';

  @override
  String get editMeasurement => 'Messung bearbeiten';

  @override
  String get noMeasurements => 'Noch keine Messungen';

  @override
  String get lastMeasurement => 'Letzte Messung';

  @override
  String get today => 'Heute';

  @override
  String get yesterday => 'Gestern';

  @override
  String estimateValue(String value) {
    return 'geschätzt $value';
  }

  @override
  String get temperature => 'Temperatur';

  @override
  String temperatureInvalid(String min, String max) {
    return 'Bitte einen Wert von $min bis $max eingeben';
  }

  @override
  String get site => 'Messort';

  @override
  String get siteRectal => 'Rektal';

  @override
  String get siteOral => 'Oral';

  @override
  String get siteEar => 'Ohr';

  @override
  String get siteForehead => 'Stirn';

  @override
  String get siteArmpit => 'Achsel';

  @override
  String get method => 'Methode';

  @override
  String get methodContact => 'Kontakt';

  @override
  String get methodInfrared => 'Infrarot';

  @override
  String get date => 'Datum';

  @override
  String get time => 'Uhrzeit';

  @override
  String get timeInFuture => 'Der Zeitpunkt liegt in der Zukunft';

  @override
  String get note => 'Notiz';

  @override
  String get measurementDeleted => 'Messung gelöscht';

  @override
  String get levelNone => 'Kein Fieber';

  @override
  String get levelElevated => 'Erhöht';

  @override
  String get levelFever => 'Fieber';

  @override
  String get levelHigh => 'Hohes Fieber';

  @override
  String get profiles => 'Profile';

  @override
  String get newProfile => 'Neues Profil';

  @override
  String get editProfile => 'Profil bearbeiten';

  @override
  String get firstProfileHint =>
      'Lege zuerst ein Profil an, dem die Messungen gehören.';

  @override
  String get name => 'Name';

  @override
  String get nameMissing => 'Bitte einen Namen eingeben';

  @override
  String get color => 'Farbe';

  @override
  String colorNumber(int number) {
    return 'Farbe $number';
  }

  @override
  String get birthDate => 'Geburtsdatum (optional)';

  @override
  String get remove => 'Entfernen';

  @override
  String get defaultProfile => 'Standardprofil';

  @override
  String get defaultProfileHint => 'Beim Start der App ausgewählt';

  @override
  String deleteProfileTitle(String name) {
    return 'Profil „$name“ löschen?';
  }

  @override
  String deleteProfileBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Messungen werden endgültig mitgelöscht.',
      one: 'Eine Messung wird endgültig mitgelöscht.',
      zero: 'Das Profil enthält keine Messungen.',
    );
    return '$_temp0';
  }

  @override
  String get unit => 'Einheit';

  @override
  String get correction => 'Korrektur nach Messort';

  @override
  String get correctionHint =>
      'Zeigt neben dem Messwert eine Schätzung der Kerntemperatur. Allgemeingültige Umrechnungen gibt es nicht, die Werte sind nur Anhaltspunkte.';

  @override
  String decrease(String site) {
    return '$site: verringern';
  }

  @override
  String increase(String site) {
    return '$site: erhöhen';
  }

  @override
  String get backup => 'Sicherung';

  @override
  String get backupExport => 'Sicherung erstellen';

  @override
  String get backupNever => 'Noch nie gesichert';

  @override
  String backupLast(String date) {
    return 'Zuletzt: $date';
  }

  @override
  String get backupImport => 'Sicherung einspielen';

  @override
  String get backupPlain => 'Die Datei ist unverschlüsselt';

  @override
  String get backupImportTitle => 'Alle Daten ersetzen?';

  @override
  String get backupImportBody =>
      'Alle Profile, Messungen und Einstellungen werden durch den Inhalt der Sicherung ersetzt.';

  @override
  String get replace => 'Ersetzen';

  @override
  String backupImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Messungen eingespielt',
      one: 'Eine Messung eingespielt',
    );
    return '$_temp0';
  }

  @override
  String get backupNotABackup =>
      'Das ist keine lesbare FeverLog-Sicherung. Es wurde nichts geändert.';

  @override
  String get backupTooNew =>
      'Die Sicherung stammt aus einer neueren App-Version. Es wurde nichts geändert.';

  @override
  String get backupFailed =>
      'Das hat nicht geklappt. Deine Daten sind unverändert.';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get startupErrorTitle => 'Die Datenbank lässt sich nicht öffnen';

  @override
  String get startupErrorBody =>
      'Deine Messwerte sind noch auf dem Gerät. Deinstalliere die App nicht und lösche nicht ihre Daten. Du kannst die Datenbankdateien hier vorsorglich herausgeben.';

  @override
  String get startupErrorShare => 'Datenbank teilen';
}
