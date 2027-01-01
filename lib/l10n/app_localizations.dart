import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In de, this message translates to:
  /// **'FeverLog'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In de, this message translates to:
  /// **'Speichern'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In de, this message translates to:
  /// **'Abbrechen'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In de, this message translates to:
  /// **'Löschen'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In de, this message translates to:
  /// **'Rückgängig'**
  String get undo;

  /// No description provided for @settings.
  ///
  /// In de, this message translates to:
  /// **'Einstellungen'**
  String get settings;

  /// No description provided for @loadError.
  ///
  /// In de, this message translates to:
  /// **'Die Daten konnten nicht geladen werden.'**
  String get loadError;

  /// No description provided for @addMeasurement.
  ///
  /// In de, this message translates to:
  /// **'Messung'**
  String get addMeasurement;

  /// No description provided for @newMeasurement.
  ///
  /// In de, this message translates to:
  /// **'Neue Messung'**
  String get newMeasurement;

  /// No description provided for @editMeasurement.
  ///
  /// In de, this message translates to:
  /// **'Messung bearbeiten'**
  String get editMeasurement;

  /// No description provided for @lastMeasurement.
  ///
  /// In de, this message translates to:
  /// **'Letzte Messung'**
  String get lastMeasurement;

  /// No description provided for @today.
  ///
  /// In de, this message translates to:
  /// **'Heute'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In de, this message translates to:
  /// **'Gestern'**
  String get yesterday;

  /// Corrected temperature shown next to the measured one
  ///
  /// In de, this message translates to:
  /// **'geschätzt {value}'**
  String estimateValue(String value);

  /// No description provided for @temperature.
  ///
  /// In de, this message translates to:
  /// **'Temperatur'**
  String get temperature;

  /// Error for an implausible temperature
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Wert von {min} bis {max} eingeben'**
  String temperatureInvalid(String min, String max);

  /// No description provided for @site.
  ///
  /// In de, this message translates to:
  /// **'Messort'**
  String get site;

  /// No description provided for @siteRectal.
  ///
  /// In de, this message translates to:
  /// **'Rektal'**
  String get siteRectal;

  /// No description provided for @siteOral.
  ///
  /// In de, this message translates to:
  /// **'Oral'**
  String get siteOral;

  /// No description provided for @siteEar.
  ///
  /// In de, this message translates to:
  /// **'Ohr'**
  String get siteEar;

  /// No description provided for @siteForehead.
  ///
  /// In de, this message translates to:
  /// **'Stirn'**
  String get siteForehead;

  /// No description provided for @siteArmpit.
  ///
  /// In de, this message translates to:
  /// **'Achsel'**
  String get siteArmpit;

  /// No description provided for @method.
  ///
  /// In de, this message translates to:
  /// **'Methode'**
  String get method;

  /// No description provided for @methodContact.
  ///
  /// In de, this message translates to:
  /// **'Kontakt'**
  String get methodContact;

  /// No description provided for @methodInfrared.
  ///
  /// In de, this message translates to:
  /// **'Infrarot'**
  String get methodInfrared;

  /// No description provided for @date.
  ///
  /// In de, this message translates to:
  /// **'Datum'**
  String get date;

  /// No description provided for @time.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit'**
  String get time;

  /// No description provided for @timeInFuture.
  ///
  /// In de, this message translates to:
  /// **'Der Zeitpunkt liegt in der Zukunft'**
  String get timeInFuture;

  /// No description provided for @note.
  ///
  /// In de, this message translates to:
  /// **'Notiz'**
  String get note;

  /// No description provided for @siteSummary.
  ///
  /// In de, this message translates to:
  /// **'Messort: {site}, {method}'**
  String siteSummary(String site, String method);

  /// No description provided for @symptoms.
  ///
  /// In de, this message translates to:
  /// **'Symptome'**
  String get symptoms;

  /// No description provided for @symptomChills.
  ///
  /// In de, this message translates to:
  /// **'Schüttelfrost'**
  String get symptomChills;

  /// No description provided for @symptomSweating.
  ///
  /// In de, this message translates to:
  /// **'Schwitzen'**
  String get symptomSweating;

  /// No description provided for @symptomHeadache.
  ///
  /// In de, this message translates to:
  /// **'Kopfschmerzen'**
  String get symptomHeadache;

  /// No description provided for @symptomBodyAches.
  ///
  /// In de, this message translates to:
  /// **'Gliederschmerzen'**
  String get symptomBodyAches;

  /// No description provided for @symptomSoreThroat.
  ///
  /// In de, this message translates to:
  /// **'Halsschmerzen'**
  String get symptomSoreThroat;

  /// No description provided for @symptomCough.
  ///
  /// In de, this message translates to:
  /// **'Husten'**
  String get symptomCough;

  /// No description provided for @symptomNausea.
  ///
  /// In de, this message translates to:
  /// **'Übelkeit'**
  String get symptomNausea;

  /// No description provided for @symptomFatigue.
  ///
  /// In de, this message translates to:
  /// **'Müdigkeit'**
  String get symptomFatigue;

  /// No description provided for @reportSymptomsNote.
  ///
  /// In de, this message translates to:
  /// **'Symptome, Notiz'**
  String get reportSymptomsNote;

  /// No description provided for @measurementDeleted.
  ///
  /// In de, this message translates to:
  /// **'Messung gelöscht'**
  String get measurementDeleted;

  /// No description provided for @levelNone.
  ///
  /// In de, this message translates to:
  /// **'Kein Fieber'**
  String get levelNone;

  /// No description provided for @levelElevated.
  ///
  /// In de, this message translates to:
  /// **'Erhöht'**
  String get levelElevated;

  /// No description provided for @levelFever.
  ///
  /// In de, this message translates to:
  /// **'Fieber'**
  String get levelFever;

  /// No description provided for @levelHigh.
  ///
  /// In de, this message translates to:
  /// **'Hohes Fieber'**
  String get levelHigh;

  /// No description provided for @profiles.
  ///
  /// In de, this message translates to:
  /// **'Profile'**
  String get profiles;

  /// No description provided for @newProfile.
  ///
  /// In de, this message translates to:
  /// **'Neues Profil'**
  String get newProfile;

  /// No description provided for @editProfile.
  ///
  /// In de, this message translates to:
  /// **'Profil bearbeiten'**
  String get editProfile;

  /// No description provided for @firstProfileHint.
  ///
  /// In de, this message translates to:
  /// **'Lege zuerst ein Profil an, dem die Messungen gehören, oder spiele eine vorhandene Sicherung ein.'**
  String get firstProfileHint;

  /// No description provided for @name.
  ///
  /// In de, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameMissing.
  ///
  /// In de, this message translates to:
  /// **'Bitte einen Namen eingeben'**
  String get nameMissing;

  /// No description provided for @color.
  ///
  /// In de, this message translates to:
  /// **'Farbe'**
  String get color;

  /// Screen reader label of a colour swatch
  ///
  /// In de, this message translates to:
  /// **'Farbe {number}'**
  String colorNumber(int number);

  /// No description provided for @birthDate.
  ///
  /// In de, this message translates to:
  /// **'Geburtsdatum (optional)'**
  String get birthDate;

  /// No description provided for @remove.
  ///
  /// In de, this message translates to:
  /// **'Entfernen'**
  String get remove;

  /// No description provided for @defaultProfile.
  ///
  /// In de, this message translates to:
  /// **'Standardprofil'**
  String get defaultProfile;

  /// No description provided for @defaultProfileHint.
  ///
  /// In de, this message translates to:
  /// **'Beim Start der App ausgewählt'**
  String get defaultProfileHint;

  /// Title of the confirmation dialog
  ///
  /// In de, this message translates to:
  /// **'Profil „{name}“ löschen?'**
  String deleteProfileTitle(String name);

  /// How many measurements go with the profile
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Seine Medikamente und Episoden werden endgültig mitgelöscht.} =1{Eine Messung sowie alle Medikamente und Episoden werden endgültig mitgelöscht.} other{{count} Messungen sowie alle Medikamente und Episoden werden endgültig mitgelöscht.}}'**
  String deleteProfileBody(int count);

  /// No description provided for @unit.
  ///
  /// In de, this message translates to:
  /// **'Einheit'**
  String get unit;

  /// No description provided for @correction.
  ///
  /// In de, this message translates to:
  /// **'Korrektur nach Messort'**
  String get correction;

  /// No description provided for @correctionHint.
  ///
  /// In de, this message translates to:
  /// **'Zeigt neben dem Messwert eine Schätzung der Kerntemperatur, sobald für den Messort ein Wert eingestellt ist. Allgemeingültige Umrechnungen gibt es nicht, die Werte sind nur Anhaltspunkte.'**
  String get correctionHint;

  /// Tooltip, lowers the correction of a site
  ///
  /// In de, this message translates to:
  /// **'{site}: verringern'**
  String decrease(String site);

  /// Tooltip, raises the correction of a site
  ///
  /// In de, this message translates to:
  /// **'{site}: erhöhen'**
  String increase(String site);

  /// No description provided for @backup.
  ///
  /// In de, this message translates to:
  /// **'Sicherung'**
  String get backup;

  /// No description provided for @backupExport.
  ///
  /// In de, this message translates to:
  /// **'Sicherung erstellen'**
  String get backupExport;

  /// No description provided for @fileSave.
  ///
  /// In de, this message translates to:
  /// **'Als Datei speichern'**
  String get fileSave;

  /// No description provided for @fileShare.
  ///
  /// In de, this message translates to:
  /// **'Teilen …'**
  String get fileShare;

  /// No description provided for @fileSaved.
  ///
  /// In de, this message translates to:
  /// **'Datei gespeichert und geprüft'**
  String get fileSaved;

  /// problem is technical
  ///
  /// In de, this message translates to:
  /// **'Die Datei ließ sich nicht prüfen. Bitte sieh nach, ob sie vollständig ist. ({problem})'**
  String fileUnconfirmed(String problem);

  /// No description provided for @fileSaveHint.
  ///
  /// In de, this message translates to:
  /// **'Wird danach geprüft, auch in Cloud-Apps möglich'**
  String get fileSaveHint;

  /// No description provided for @fileShareHint.
  ///
  /// In de, this message translates to:
  /// **'Ob die Datei ankommt, kann FeverLog nicht prüfen. Zählt nicht als Sicherung.'**
  String get fileShareHint;

  /// No description provided for @backupEmpty.
  ///
  /// In de, this message translates to:
  /// **'Die Datei ist leer (0 Byte). Es wurde nichts geändert.'**
  String get backupEmpty;

  /// No description provided for @backupNever.
  ///
  /// In de, this message translates to:
  /// **'Noch nie gesichert'**
  String get backupNever;

  /// When the last backup was made
  ///
  /// In de, this message translates to:
  /// **'Zuletzt: {date}'**
  String backupLast(String date);

  /// No description provided for @backupImport.
  ///
  /// In de, this message translates to:
  /// **'Sicherung einspielen'**
  String get backupImport;

  /// No description provided for @backupPlain.
  ///
  /// In de, this message translates to:
  /// **'Die Datei ist unverschlüsselt'**
  String get backupPlain;

  /// No description provided for @backupImportTitle.
  ///
  /// In de, this message translates to:
  /// **'Alle Daten ersetzen?'**
  String get backupImportTitle;

  /// No description provided for @backupImportBody.
  ///
  /// In de, this message translates to:
  /// **'Alle Profile mit ihren Daten und alle Einstellungen werden durch den Inhalt der Sicherung ersetzt.'**
  String get backupImportBody;

  /// No description provided for @replace.
  ///
  /// In de, this message translates to:
  /// **'Ersetzen'**
  String get replace;

  /// Confirmation after restoring a backup
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =1{Eine Messung eingespielt} other{{count} Messungen eingespielt}}'**
  String backupImported(int count);

  /// No description provided for @backupNotABackup.
  ///
  /// In de, this message translates to:
  /// **'Das ist keine lesbare FeverLog-Sicherung. Es wurde nichts geändert.'**
  String get backupNotABackup;

  /// No description provided for @backupTooNew.
  ///
  /// In de, this message translates to:
  /// **'Die Sicherung stammt aus einer neueren App-Version. Es wurde nichts geändert.'**
  String get backupTooNew;

  /// No description provided for @backupFailed.
  ///
  /// In de, this message translates to:
  /// **'Das hat nicht geklappt. Deine Daten sind unverändert.'**
  String get backupFailed;

  /// App version in the settings
  ///
  /// In de, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @startupErrorTitle.
  ///
  /// In de, this message translates to:
  /// **'Die Datenbank lässt sich nicht öffnen'**
  String get startupErrorTitle;

  /// No description provided for @startupErrorBody.
  ///
  /// In de, this message translates to:
  /// **'Deine Messwerte sind noch auf dem Gerät. Deinstalliere die App nicht und lösche nicht ihre Daten. Du kannst die Datenbankdateien hier vorsorglich herausgeben.'**
  String get startupErrorBody;

  /// No description provided for @startupErrorShare.
  ///
  /// In de, this message translates to:
  /// **'Datenbank teilen'**
  String get startupErrorShare;

  /// No description provided for @tabLog.
  ///
  /// In de, this message translates to:
  /// **'Verlauf'**
  String get tabLog;

  /// No description provided for @tabAnalysis.
  ///
  /// In de, this message translates to:
  /// **'Auswertung'**
  String get tabAnalysis;

  /// No description provided for @tabEpisodes.
  ///
  /// In de, this message translates to:
  /// **'Episoden'**
  String get tabEpisodes;

  /// No description provided for @noEntries.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Einträge'**
  String get noEntries;

  /// No description provided for @addMedication.
  ///
  /// In de, this message translates to:
  /// **'Medikament erfassen'**
  String get addMedication;

  /// No description provided for @newMedication.
  ///
  /// In de, this message translates to:
  /// **'Neues Medikament'**
  String get newMedication;

  /// No description provided for @editMedication.
  ///
  /// In de, this message translates to:
  /// **'Medikament bearbeiten'**
  String get editMedication;

  /// No description provided for @medication.
  ///
  /// In de, this message translates to:
  /// **'Medikament'**
  String get medication;

  /// No description provided for @medications.
  ///
  /// In de, this message translates to:
  /// **'Medikamente'**
  String get medications;

  /// No description provided for @medicationDeleted.
  ///
  /// In de, this message translates to:
  /// **'Medikament gelöscht'**
  String get medicationDeleted;

  /// No description provided for @dose.
  ///
  /// In de, this message translates to:
  /// **'Dosis'**
  String get dose;

  /// No description provided for @doseHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. 250 mg oder 5 ml'**
  String get doseHint;

  /// No description provided for @kind.
  ///
  /// In de, this message translates to:
  /// **'Art'**
  String get kind;

  /// No description provided for @kindAntipyretic.
  ///
  /// In de, this message translates to:
  /// **'Fiebersenker'**
  String get kindAntipyretic;

  /// No description provided for @kindAntibiotic.
  ///
  /// In de, this message translates to:
  /// **'Antibiotikum'**
  String get kindAntibiotic;

  /// No description provided for @kindCortisone.
  ///
  /// In de, this message translates to:
  /// **'Kortison'**
  String get kindCortisone;

  /// No description provided for @kindOther.
  ///
  /// In de, this message translates to:
  /// **'Anderes'**
  String get kindOther;

  /// No description provided for @paracetamol.
  ///
  /// In de, this message translates to:
  /// **'Paracetamol'**
  String get paracetamol;

  /// No description provided for @ibuprofen.
  ///
  /// In de, this message translates to:
  /// **'Ibuprofen'**
  String get ibuprofen;

  /// No description provided for @newEpisode.
  ///
  /// In de, this message translates to:
  /// **'Neue Episode'**
  String get newEpisode;

  /// No description provided for @editEpisode.
  ///
  /// In de, this message translates to:
  /// **'Episode bearbeiten'**
  String get editEpisode;

  /// No description provided for @addEpisode.
  ///
  /// In de, this message translates to:
  /// **'Episode'**
  String get addEpisode;

  /// No description provided for @episodeDeleted.
  ///
  /// In de, this message translates to:
  /// **'Episode gelöscht, Messungen bleiben erhalten'**
  String get episodeDeleted;

  /// No description provided for @noEpisodes.
  ///
  /// In de, this message translates to:
  /// **'Eine Episode fasst alle Messungen und Medikamente einer Krankheit zusammen, zum Beispiel „Grippe“.'**
  String get noEpisodes;

  /// No description provided for @episodeNameHint.
  ///
  /// In de, this message translates to:
  /// **'z. B. Grippe'**
  String get episodeNameHint;

  /// No description provided for @episodeStart.
  ///
  /// In de, this message translates to:
  /// **'Beginn'**
  String get episodeStart;

  /// No description provided for @episodeEnd.
  ///
  /// In de, this message translates to:
  /// **'Ende'**
  String get episodeEnd;

  /// No description provided for @episodeRunning.
  ///
  /// In de, this message translates to:
  /// **'Läuft noch'**
  String get episodeRunning;

  /// No description provided for @episodeRunningHint.
  ///
  /// In de, this message translates to:
  /// **'Neue Messungen gehören automatisch dazu'**
  String get episodeRunningHint;

  /// No description provided for @episodeEndBeforeStart.
  ///
  /// In de, this message translates to:
  /// **'Das Ende liegt vor dem Beginn'**
  String get episodeEndBeforeStart;

  /// Start of a running episode
  ///
  /// In de, this message translates to:
  /// **'seit {date}'**
  String since(String date);

  /// No description provided for @showAnalysis.
  ///
  /// In de, this message translates to:
  /// **'Auswertung anzeigen'**
  String get showAnalysis;

  /// Error, names the other episode
  ///
  /// In de, this message translates to:
  /// **'Überschneidet sich mit „{name}“'**
  String episodeOverlaps(String name);

  /// Number of readings in an episode
  ///
  /// In de, this message translates to:
  /// **'{count, plural, =0{Keine Messungen} =1{Eine Messung} other{{count} Messungen}}'**
  String measurementCount(int count);

  /// Highest temperature of an episode
  ///
  /// In de, this message translates to:
  /// **'max. {value}'**
  String maxValue(String value);

  /// No description provided for @range24h.
  ///
  /// In de, this message translates to:
  /// **'24 Stunden'**
  String get range24h;

  /// No description provided for @range7d.
  ///
  /// In de, this message translates to:
  /// **'7 Tage'**
  String get range7d;

  /// No description provided for @range30d.
  ///
  /// In de, this message translates to:
  /// **'30 Tage'**
  String get range30d;

  /// No description provided for @rangeCustom.
  ///
  /// In de, this message translates to:
  /// **'Zeitraum …'**
  String get rangeCustom;

  /// No description provided for @noMeasurementsInRange.
  ///
  /// In de, this message translates to:
  /// **'Keine Messungen in diesem Zeitraum'**
  String get noMeasurementsInRange;

  /// No description provided for @statMax.
  ///
  /// In de, this message translates to:
  /// **'Höchstwert'**
  String get statMax;

  /// No description provided for @statMin.
  ///
  /// In de, this message translates to:
  /// **'Tiefstwert'**
  String get statMin;

  /// No description provided for @statAverage.
  ///
  /// In de, this message translates to:
  /// **'Durchschnitt'**
  String get statAverage;

  /// No description provided for @statCount.
  ///
  /// In de, this message translates to:
  /// **'Messungen'**
  String get statCount;

  /// Label; value is the threshold
  ///
  /// In de, this message translates to:
  /// **'Fieberdauer ab {value} (geschätzt)'**
  String statFeverTime(String value);

  /// Duration in hours and minutes
  ///
  /// In de, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHm(int hours, int minutes);

  /// No description provided for @medicationLines.
  ///
  /// In de, this message translates to:
  /// **'Medikamente im Diagramm'**
  String get medicationLines;

  /// legend is like: I = Ibuprofen
  ///
  /// In de, this message translates to:
  /// **'Gestrichelte Linien: {legend}'**
  String medicationLegend(String legend);

  /// No description provided for @correctedNote.
  ///
  /// In de, this message translates to:
  /// **'Mit Korrektur nach Messort'**
  String get correctedNote;

  /// Screen reader summary of the chart
  ///
  /// In de, this message translates to:
  /// **'Temperaturverlauf, {count} Messungen, {min} bis {max}'**
  String chartLabel(int count, String min, String max);

  /// No description provided for @dayTimeFilter.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit …'**
  String get dayTimeFilter;

  /// Active filter for readings near a time of day
  ///
  /// In de, this message translates to:
  /// **'gegen {time}'**
  String dayTimeAround(String time);

  /// No description provided for @oldClockNote.
  ///
  /// In de, this message translates to:
  /// **'In der Woche nach der Zeitumstellung zählt auch die alte Uhrzeit.'**
  String get oldClockNote;

  /// How far from that time still counts
  ///
  /// In de, this message translates to:
  /// **'± {minutes} min'**
  String dayTimeTolerance(int minutes);

  /// No description provided for @reminder.
  ///
  /// In de, this message translates to:
  /// **'Erinnerung'**
  String get reminder;

  /// No description provided for @reminderTitle.
  ///
  /// In de, this message translates to:
  /// **'Zeit zum Fiebermessen'**
  String get reminderTitle;

  /// No description provided for @reminderOff.
  ///
  /// In de, this message translates to:
  /// **'Keine Erinnerung'**
  String get reminderOff;

  /// No description provided for @reminderInterval.
  ///
  /// In de, this message translates to:
  /// **'Einige Stunden nach der letzten Messung'**
  String get reminderInterval;

  /// No description provided for @reminderIntervalHint.
  ///
  /// In de, this message translates to:
  /// **'Jede Messung startet die Zeit neu'**
  String get reminderIntervalHint;

  /// No description provided for @reminderFixed.
  ///
  /// In de, this message translates to:
  /// **'Zu festen Uhrzeiten'**
  String get reminderFixed;

  /// No description provided for @reminderFixedHint.
  ///
  /// In de, this message translates to:
  /// **'Jeden Tag zu den gewählten Uhrzeiten'**
  String get reminderFixedHint;

  /// Interval after the last reading
  ///
  /// In de, this message translates to:
  /// **'{hours, plural, =1{Nach 1 Stunde} other{Nach {hours} Stunden}}'**
  String reminderHours(int hours);

  /// No description provided for @reminderShorter.
  ///
  /// In de, this message translates to:
  /// **'Kürzer'**
  String get reminderShorter;

  /// No description provided for @reminderLonger.
  ///
  /// In de, this message translates to:
  /// **'Länger'**
  String get reminderLonger;

  /// No description provided for @reminderQuiet.
  ///
  /// In de, this message translates to:
  /// **'Nachtruhe'**
  String get reminderQuiet;

  /// No description provided for @reminderQuietHint.
  ///
  /// In de, this message translates to:
  /// **'Fällt eine Erinnerung hinein, kommt sie erst am Ende'**
  String get reminderQuietHint;

  /// Start of the quiet hours
  ///
  /// In de, this message translates to:
  /// **'von {time}'**
  String reminderFrom(String time);

  /// End of the quiet hours
  ///
  /// In de, this message translates to:
  /// **'bis {time}'**
  String reminderTo(String time);

  /// No description provided for @reminderAddTime.
  ///
  /// In de, this message translates to:
  /// **'Uhrzeit hinzufügen'**
  String get reminderAddTime;

  /// When the next reminder comes
  ///
  /// In de, this message translates to:
  /// **'Nächste Erinnerung: {date}'**
  String reminderNext(String date);

  /// No description provided for @reminderNextNone.
  ///
  /// In de, this message translates to:
  /// **'Zurzeit ist keine Erinnerung geplant'**
  String get reminderNextNone;

  /// A missed reminder, shown in the app
  ///
  /// In de, this message translates to:
  /// **'Messung fällig seit {when}'**
  String reminderOverdue(String when);

  /// No description provided for @reminderRepeat.
  ///
  /// In de, this message translates to:
  /// **'Wiederholen, bis gemessen ist'**
  String get reminderRepeat;

  /// No description provided for @reminderRepeatHint.
  ///
  /// In de, this message translates to:
  /// **'Höchstens {hours} Stunden lang'**
  String reminderRepeatHint(int hours);

  /// No description provided for @reminderRepeatEvery.
  ///
  /// In de, this message translates to:
  /// **'Alle {minutes} Minuten'**
  String reminderRepeatEvery(int minutes);

  /// No description provided for @reminderRepeated.
  ///
  /// In de, this message translates to:
  /// **'{name}: Messung fällig seit {time}'**
  String reminderRepeated(String name, String time);

  /// No description provided for @reminderDismiss.
  ///
  /// In de, this message translates to:
  /// **'Hinweis ausblenden'**
  String get reminderDismiss;

  /// Below the estimated time with fever
  ///
  /// In de, this message translates to:
  /// **'Lücken von mehr als {hours} Stunden zählen nicht zur Fieberdauer.'**
  String feverTimeGaps(int hours);

  /// No description provided for @reminderInexact.
  ///
  /// In de, this message translates to:
  /// **'Android kann Erinnerungen verzögern, um Akku zu sparen: meist einige Minuten, manchmal eine Stunde oder länger. Pünktlich kommen sie, wenn du FeverLog „Wecker und Erinnerungen“ erlaubst.'**
  String get reminderInexact;

  /// No description provided for @reminderNotAllowed.
  ///
  /// In de, this message translates to:
  /// **'Benachrichtigungen sind für FeverLog nicht erlaubt.'**
  String get reminderNotAllowed;

  /// No description provided for @reminderAllow.
  ///
  /// In de, this message translates to:
  /// **'Erlauben'**
  String get reminderAllow;

  /// No description provided for @xiaomiTitle.
  ///
  /// In de, this message translates to:
  /// **'Wichtig auf Xiaomi-Geräten'**
  String get xiaomiTitle;

  /// No description provided for @xiaomiBody.
  ///
  /// In de, this message translates to:
  /// **'Xiaomi kann Erinnerungen löschen, sobald die App geschlossen wird. Erlaube FeverLog den Autostart und wähle beim Akku „Keine Beschränkungen“.'**
  String get xiaomiBody;

  /// No description provided for @xiaomiAutostart.
  ///
  /// In de, this message translates to:
  /// **'Autostart öffnen'**
  String get xiaomiAutostart;

  /// No description provided for @xiaomiBattery.
  ///
  /// In de, this message translates to:
  /// **'App-Einstellungen (Akku)'**
  String get xiaomiBattery;

  /// No description provided for @correctionNone.
  ///
  /// In de, this message translates to:
  /// **'Keine Schätzung, solange hier 0,0 steht'**
  String get correctionNone;

  /// No description provided for @reportShare.
  ///
  /// In de, this message translates to:
  /// **'Als PDF ausgeben'**
  String get reportShare;

  /// No description provided for @reportTitle.
  ///
  /// In de, this message translates to:
  /// **'Fieberprotokoll'**
  String get reportTitle;

  /// No description provided for @reportFailed.
  ///
  /// In de, this message translates to:
  /// **'Der Report konnte nicht erstellt werden.'**
  String get reportFailed;

  /// Date of birth in the report
  ///
  /// In de, this message translates to:
  /// **'geb. {date}'**
  String reportBorn(String date);

  /// Footer of the report
  ///
  /// In de, this message translates to:
  /// **'Erstellt mit FeverLog am {date}'**
  String reportCreated(String date);

  /// Footer of the report
  ///
  /// In de, this message translates to:
  /// **'Seite {page} von {count}'**
  String reportPage(int page, int count);

  /// No description provided for @reportEstimate.
  ///
  /// In de, this message translates to:
  /// **'Geschätzt'**
  String get reportEstimate;

  /// No description provided for @reportEstimates.
  ///
  /// In de, this message translates to:
  /// **'Diagramm und Kennzahlen verwenden die geschätzten Werte, wo es welche gibt.'**
  String get reportEstimates;

  /// No description provided for @reportDisclaimer.
  ///
  /// In de, this message translates to:
  /// **'Selbst gemessene und eingetragene Werte. Fieberdauer und geschätzte Werte sind Näherungen.'**
  String get reportDisclaimer;

  /// No description provided for @backupEncrypt.
  ///
  /// In de, this message translates to:
  /// **'Mit Passwort verschlüsseln'**
  String get backupEncrypt;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In de, this message translates to:
  /// **'Ohne dieses Passwort lässt sich die Sicherung nie wieder öffnen'**
  String get backupPasswordWarning;

  /// No description provided for @backupCreate.
  ///
  /// In de, this message translates to:
  /// **'Erstellen'**
  String get backupCreate;

  /// No description provided for @backupEncrypted.
  ///
  /// In de, this message translates to:
  /// **'Verschlüsselte Sicherung'**
  String get backupEncrypted;

  /// No description provided for @backupWrongPassword.
  ///
  /// In de, this message translates to:
  /// **'Das Passwort ist falsch oder die Datei beschädigt.'**
  String get backupWrongPassword;

  /// No description provided for @password.
  ///
  /// In de, this message translates to:
  /// **'Passwort'**
  String get password;

  /// No description provided for @passwordRepeat.
  ///
  /// In de, this message translates to:
  /// **'Passwort wiederholen'**
  String get passwordRepeat;

  /// Error for a short password
  ///
  /// In de, this message translates to:
  /// **'Mindestens {count} Zeichen'**
  String passwordTooShort(int count);

  /// No description provided for @passwordMismatch.
  ///
  /// In de, this message translates to:
  /// **'Die Passwörter sind verschieden'**
  String get passwordMismatch;

  /// No description provided for @passwordShow.
  ///
  /// In de, this message translates to:
  /// **'Passwort zeigen'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In de, this message translates to:
  /// **'Passwort verbergen'**
  String get passwordHide;

  /// No description provided for @open.
  ///
  /// In de, this message translates to:
  /// **'Öffnen'**
  String get open;

  /// No description provided for @reminderExact.
  ///
  /// In de, this message translates to:
  /// **'Pünktlich erinnern'**
  String get reminderExact;

  /// Setting for skipping a fixed-time reminder
  ///
  /// In de, this message translates to:
  /// **'{hours, plural, =0{Nie aussetzen} =1{Aussetzen nach Messung in der Stunde davor} other{Aussetzen nach Messung in den {hours} Stunden davor}}'**
  String reminderSkipHours(int hours);

  /// No description provided for @reminderSkipHoursHint.
  ///
  /// In de, this message translates to:
  /// **'Eine Messung kurz vor der Uhrzeit ersetzt die Erinnerung'**
  String get reminderSkipHoursHint;

  /// No description provided for @reminderSkipAsk.
  ///
  /// In de, this message translates to:
  /// **'Nach einer Messung nachfragen'**
  String get reminderSkipAsk;

  /// No description provided for @reminderSkipAskOn.
  ///
  /// In de, this message translates to:
  /// **'Du entscheidest jedes Mal'**
  String get reminderSkipAskOn;

  /// No description provided for @reminderSkipAskOff.
  ///
  /// In de, this message translates to:
  /// **'Die Erinnerung entfällt, ein Hinweis bietet „Trotzdem erinnern“'**
  String get reminderSkipAskOff;

  /// No description provided for @reminderSkipTitle.
  ///
  /// In de, this message translates to:
  /// **'Erinnerung aussetzen?'**
  String get reminderSkipTitle;

  /// Asked after saving a reading
  ///
  /// In de, this message translates to:
  /// **'Nach dieser Messung ist die Erinnerung um {when} nicht mehr nötig.'**
  String reminderSkipBody(String when);

  /// No description provided for @reminderSkipDontAsk.
  ///
  /// In de, this message translates to:
  /// **'Nicht mehr fragen'**
  String get reminderSkipDontAsk;

  /// No description provided for @reminderSkip.
  ///
  /// In de, this message translates to:
  /// **'Aussetzen'**
  String get reminderSkip;

  /// No description provided for @reminderKeep.
  ///
  /// In de, this message translates to:
  /// **'Trotzdem erinnern'**
  String get reminderKeep;

  /// Shown after saving a reading
  ///
  /// In de, this message translates to:
  /// **'Erinnerung um {when} ausgesetzt'**
  String reminderSkipped(String when);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
