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
  String siteSummary(String site, String method) {
    return 'Messort: $site, $method';
  }

  @override
  String get symptoms => 'Symptome';

  @override
  String get symptomChills => 'Schüttelfrost';

  @override
  String get symptomSweating => 'Schwitzen';

  @override
  String get symptomHeadache => 'Kopfschmerzen';

  @override
  String get symptomBodyAches => 'Gliederschmerzen';

  @override
  String get symptomSoreThroat => 'Halsschmerzen';

  @override
  String get symptomCough => 'Husten';

  @override
  String get symptomNausea => 'Übelkeit';

  @override
  String get symptomFatigue => 'Müdigkeit';

  @override
  String get reportSymptomsNote => 'Symptome, Notiz';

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
      'Lege zuerst ein Profil an, dem die Messungen gehören, oder spiele eine vorhandene Sicherung ein.';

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
      other:
          '$count Messungen sowie alle Medikamente und Episoden werden endgültig mitgelöscht.',
      one: 'Eine Messung sowie alle Medikamente und Episoden werden endgültig mitgelöscht.',
      zero: 'Seine Medikamente und Episoden werden endgültig mitgelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get unit => 'Einheit';

  @override
  String get correction => 'Korrektur nach Messort';

  @override
  String get correctionHint =>
      'Zeigt neben dem Messwert eine Schätzung der Kerntemperatur, sobald für den Messort ein Wert eingestellt ist. Allgemeingültige Umrechnungen gibt es nicht, die Werte sind nur Anhaltspunkte.';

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
  String get fileSave => 'Als Datei speichern';

  @override
  String get fileShare => 'Teilen …';

  @override
  String get fileSaved => 'Datei gespeichert und geprüft';

  @override
  String fileUnconfirmed(String problem) {
    return 'Die Datei ließ sich nicht prüfen. Bitte sieh nach, ob sie vollständig ist. ($problem)';
  }

  @override
  String get fileSaveHint => 'Wird danach geprüft, auch in Cloud-Apps möglich';

  @override
  String get fileShareHint =>
      'Ob die Datei ankommt, kann FeverLog nicht prüfen. Zählt nicht als Sicherung.';

  @override
  String get backupEmpty =>
      'Die Datei ist leer (0 Byte). Es wurde nichts geändert.';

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
      'Alle Profile mit ihren Daten und alle Einstellungen werden durch den Inhalt der Sicherung ersetzt.';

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

  @override
  String get tabLog => 'Verlauf';

  @override
  String get tabAnalysis => 'Auswertung';

  @override
  String get tabEpisodes => 'Episoden';

  @override
  String get noEntries => 'Noch keine Einträge';

  @override
  String get addMedication => 'Medikament erfassen';

  @override
  String get newMedication => 'Neues Medikament';

  @override
  String get editMedication => 'Medikament bearbeiten';

  @override
  String get medication => 'Medikament';

  @override
  String get medications => 'Medikamente';

  @override
  String get medicationDeleted => 'Medikament gelöscht';

  @override
  String get dose => 'Dosis';

  @override
  String get doseHint => 'z. B. 250 mg oder 5 ml';

  @override
  String get kind => 'Art';

  @override
  String get kindAntipyretic => 'Fiebersenker';

  @override
  String get kindAntibiotic => 'Antibiotikum';

  @override
  String get kindCortisone => 'Kortison';

  @override
  String get kindOther => 'Anderes';

  @override
  String get paracetamol => 'Paracetamol';

  @override
  String get ibuprofen => 'Ibuprofen';

  @override
  String get newEpisode => 'Neue Episode';

  @override
  String get editEpisode => 'Episode bearbeiten';

  @override
  String get addEpisode => 'Episode';

  @override
  String get episodeDeleted => 'Episode gelöscht, Messungen bleiben erhalten';

  @override
  String get noEpisodes =>
      'Eine Episode fasst alle Messungen und Medikamente einer Krankheit zusammen, zum Beispiel „Grippe“.';

  @override
  String get episodeNameHint => 'z. B. Grippe';

  @override
  String get episodeStart => 'Beginn';

  @override
  String get episodeEnd => 'Ende';

  @override
  String get episodeRunning => 'Läuft noch';

  @override
  String get episodeRunningHint => 'Neue Messungen gehören automatisch dazu';

  @override
  String get episodeEndBeforeStart => 'Das Ende liegt vor dem Beginn';

  @override
  String since(String date) {
    return 'seit $date';
  }

  @override
  String get showAnalysis => 'Auswertung anzeigen';

  @override
  String episodeOverlaps(String name) {
    return 'Überschneidet sich mit „$name“';
  }

  @override
  String measurementCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Messungen',
      one: 'Eine Messung',
      zero: 'Keine Messungen',
    );
    return '$_temp0';
  }

  @override
  String maxValue(String value) {
    return 'max. $value';
  }

  @override
  String get range24h => '24 Stunden';

  @override
  String get range7d => '7 Tage';

  @override
  String get range30d => '30 Tage';

  @override
  String get rangeCustom => 'Zeitraum …';

  @override
  String get noMeasurementsInRange => 'Keine Messungen in diesem Zeitraum';

  @override
  String get statMax => 'Höchstwert';

  @override
  String get statMin => 'Tiefstwert';

  @override
  String get statAverage => 'Durchschnitt';

  @override
  String get statCount => 'Messungen';

  @override
  String statFeverTime(String value) {
    return 'Fieberdauer ab $value (geschätzt)';
  }

  @override
  String durationHm(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get medicationLines => 'Medikamente im Diagramm';

  @override
  String medicationLegend(String legend) {
    return 'Gestrichelte Linien: $legend';
  }

  @override
  String get correctedNote => 'Mit Korrektur nach Messort';

  @override
  String chartLabel(int count, String min, String max) {
    return 'Temperaturverlauf, $count Messungen, $min bis $max';
  }

  @override
  String get dayTimeFilter => 'Uhrzeit …';

  @override
  String dayTimeAround(String time) {
    return 'gegen $time';
  }

  @override
  String get oldClockNote =>
      'In der Woche nach der Zeitumstellung zählt auch die alte Uhrzeit.';

  @override
  String dayTimeTolerance(int minutes) {
    return '± $minutes min';
  }

  @override
  String get reminder => 'Erinnerung';

  @override
  String get reminderTitle => 'Zeit zum Fiebermessen';

  @override
  String get reminderOff => 'Keine Erinnerung';

  @override
  String get reminderInterval => 'Einige Stunden nach der letzten Messung';

  @override
  String get reminderIntervalHint => 'Jede Messung startet die Zeit neu';

  @override
  String get reminderFixed => 'Zu festen Uhrzeiten';

  @override
  String get reminderFixedHint => 'Jeden Tag zu den gewählten Uhrzeiten';

  @override
  String reminderHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Nach $hours Stunden',
      one: 'Nach 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get reminderShorter => 'Kürzer';

  @override
  String get reminderLonger => 'Länger';

  @override
  String get reminderQuiet => 'Nachtruhe';

  @override
  String get reminderQuietHint =>
      'Fällt eine Erinnerung hinein, kommt sie erst am Ende';

  @override
  String reminderFrom(String time) {
    return 'von $time';
  }

  @override
  String reminderTo(String time) {
    return 'bis $time';
  }

  @override
  String get reminderAddTime => 'Uhrzeit hinzufügen';

  @override
  String reminderNext(String date) {
    return 'Nächste Erinnerung: $date';
  }

  @override
  String get reminderNextNone => 'Zurzeit ist keine Erinnerung geplant';

  @override
  String reminderOverdue(String when) {
    return 'Messung fällig seit $when';
  }

  @override
  String get reminderRepeat => 'Wiederholen, bis gemessen ist';

  @override
  String reminderRepeatHint(int hours) {
    return 'Höchstens $hours Stunden lang';
  }

  @override
  String reminderRepeatEvery(int minutes) {
    return 'Alle $minutes Minuten';
  }

  @override
  String reminderRepeated(String name, String time) {
    return '$name: Messung fällig seit $time';
  }

  @override
  String get reminderDismiss => 'Hinweis ausblenden';

  @override
  String feverTimeGaps(int hours) {
    return 'Lücken von mehr als $hours Stunden zählen nicht zur Fieberdauer.';
  }

  @override
  String get reminderInexact =>
      'Android kann Erinnerungen verzögern, um Akku zu sparen: meist einige Minuten, manchmal eine Stunde oder länger. Pünktlich kommen sie, wenn du FeverLog „Wecker und Erinnerungen“ erlaubst.';

  @override
  String get reminderNotAllowed =>
      'Benachrichtigungen sind für FeverLog nicht erlaubt.';

  @override
  String get reminderAllow => 'Erlauben';

  @override
  String get xiaomiTitle => 'Wichtig auf Xiaomi-Geräten';

  @override
  String get xiaomiBody =>
      'Xiaomi kann Erinnerungen löschen, sobald die App geschlossen wird. Erlaube FeverLog den Autostart und wähle beim Akku „Keine Beschränkungen“.';

  @override
  String get xiaomiAutostart => 'Autostart öffnen';

  @override
  String get xiaomiBattery => 'App-Einstellungen (Akku)';

  @override
  String get correctionNone => 'Keine Schätzung, solange hier 0,0 steht';

  @override
  String get reportShare => 'Als PDF ausgeben';

  @override
  String get reportTitle => 'Fieberprotokoll';

  @override
  String get reportFailed => 'Der Report konnte nicht erstellt werden.';

  @override
  String reportBorn(String date) {
    return 'geb. $date';
  }

  @override
  String reportCreated(String date) {
    return 'Erstellt mit FeverLog am $date';
  }

  @override
  String reportPage(int page, int count) {
    return 'Seite $page von $count';
  }

  @override
  String get reportEstimate => 'Geschätzt';

  @override
  String get reportEstimates =>
      'Diagramm und Kennzahlen verwenden die geschätzten Werte, wo es welche gibt.';

  @override
  String get reportDisclaimer =>
      'Selbst gemessene und eingetragene Werte. Fieberdauer und geschätzte Werte sind Näherungen.';

  @override
  String get backupEncrypt => 'Mit Passwort verschlüsseln';

  @override
  String get backupPasswordWarning =>
      'Ohne dieses Passwort lässt sich die Sicherung nie wieder öffnen';

  @override
  String get backupCreate => 'Erstellen';

  @override
  String get backupEncrypted => 'Verschlüsselte Sicherung';

  @override
  String get backupWrongPassword =>
      'Das Passwort ist falsch oder die Datei beschädigt.';

  @override
  String get password => 'Passwort';

  @override
  String get passwordRepeat => 'Passwort wiederholen';

  @override
  String passwordTooShort(int count) {
    return 'Mindestens $count Zeichen';
  }

  @override
  String get passwordMismatch => 'Die Passwörter sind verschieden';

  @override
  String get passwordShow => 'Passwort zeigen';

  @override
  String get passwordHide => 'Passwort verbergen';

  @override
  String get open => 'Öffnen';

  @override
  String get reminderExact => 'Pünktlich erinnern';

  @override
  String reminderSkipHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Aussetzen nach Messung in den $hours Stunden davor',
      one: 'Aussetzen nach Messung in der Stunde davor',
      zero: 'Nie aussetzen',
    );
    return '$_temp0';
  }

  @override
  String get reminderSkipHoursHint =>
      'Eine Messung kurz vor der Uhrzeit ersetzt die Erinnerung';

  @override
  String get reminderSkipAsk => 'Nach einer Messung nachfragen';

  @override
  String get reminderSkipAskOn => 'Du entscheidest jedes Mal';

  @override
  String get reminderSkipAskOff =>
      'Die Erinnerung entfällt, ein Hinweis bietet „Trotzdem erinnern“';

  @override
  String get reminderSkipTitle => 'Erinnerung aussetzen?';

  @override
  String reminderSkipBody(String when) {
    return 'Nach dieser Messung ist die Erinnerung um $when nicht mehr nötig.';
  }

  @override
  String get reminderSkipDontAsk => 'Nicht mehr fragen';

  @override
  String get reminderSkip => 'Aussetzen';

  @override
  String get reminderKeep => 'Trotzdem erinnern';

  @override
  String reminderSkipped(String when) {
    return 'Erinnerung um $when ausgesetzt';
  }
}
