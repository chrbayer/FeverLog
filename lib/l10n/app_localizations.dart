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

  /// No description provided for @noMeasurements.
  ///
  /// In de, this message translates to:
  /// **'Noch keine Messungen'**
  String get noMeasurements;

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
  /// **'Lege zuerst ein Profil an, dem die Messungen gehören.'**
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
  /// **'{count, plural, =0{Das Profil enthält keine Messungen.} =1{Eine Messung wird endgültig mitgelöscht.} other{{count} Messungen werden endgültig mitgelöscht.}}'**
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
  /// **'Zeigt neben dem Messwert eine Schätzung der Kerntemperatur. Allgemeingültige Umrechnungen gibt es nicht, die Werte sind nur Anhaltspunkte.'**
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
  /// **'Alle Profile, Messungen und Einstellungen werden durch den Inhalt der Sicherung ersetzt.'**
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
