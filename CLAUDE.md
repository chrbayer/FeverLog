# Projektkonventionen

Zuerst `MEMORY.md` lesen (nur lokal vorhanden) und dort weiterpflegen; Skripte
und Testbilder nach `.agent/`.

Vorbild ist das Projekt `mt` (Mathe-Trainer), auch für das spätere
F-Droid-Setup.

## Messwerte dürfen nicht verloren gehen

Das ist die wichtigste Regel. Auf dem Telefon liegen echte Daten.

- **Jede Tabellenänderung** braucht: `currentSchemaVersion` erhöhen, einen
  Schritt in `onUpgrade`, das neue Schema mit
  `RECORD_SCHEMA=1 flutter test test/data/schema_test.dart` aufzeichnen und
  einen Migrationstest, der von der alten `test/data/schemas/vN.sql` mit Daten
  startet. Vorhandene `vN.sql` werden nie geändert.
- Nie Tabellen verwerfen und neu anlegen, wenn eine Migration scheitert.
- `BackupRepository` mitziehen. Ältere Sicherungen müssen lesbar bleiben,
  fehlende Felder bekommen Vorgabewerte.
- Enum-Namen in `measurement_site.dart` stehen in der Datenbank, nicht
  umbenennen.
- Release nie mit dem Debug-Schlüssel signieren. Entwickelt wird mit
  „FeverLog Dev“ (`.dev`), einer eigenen App neben der echten.
- Die echte App nie deinstallieren und nie `pm clear` darauf ausführen.

## Verschlüsselte Sicherung

Als gesichert (`lastBackupAt`) gilt nur, was gespeichert, zurückgelesen und
gleich ist. Beim Teilen weiß die App nicht, was ankommt: Aus 1.0.2 lag in
Nextcloud eine Datei mit 0 Byte.

`data/backup_crypto.dart`: AES-256-GCM, Schlüssel per Argon2id aus dem
Passwort, Parameter stehen in der Datei. Das Format nie so ändern, dass
Älteres nicht mehr lesbar ist; dafür gibt es `version`.

## Daten

Zeitstempel sind Epoch-Millisekunden, Temperaturen Hundertstel °C. Gespeichert
wird immer der abgelesene Wert; die Korrektur wird nur zur Anzeige berechnet.
Episoden sind Zeiträume: Messungen und Medikamente gehören über ihre Uhrzeit
dazu, nicht über eine Spalte. Episoden eines Profils überschneiden sich nicht.

**Zeitumstellung.** Feste Erinnerungen folgen der Uhr (8 Uhr bleibt 8 Uhr),
„nach n Stunden“ zählt echte Stunden. Das Uhrzeitband nimmt eine Woche lang
auch die alte Uhrzeit (`DayTimeFilter.byOldClock`). Mit Kalendertagen rechnen,
nie mit 24 Stunden. `test/domain/clock_change_test.dart` prüft das nur in
`TZ=Europe/Berlin`, sonst wird es übersprungen.

## Sprache und Schichten

- Oberfläche und Dokumentation deutsch, Code, Kommentare und Commits englisch.
- Texte in `lib/l10n/app_de.arb` (Vorlage) und `app_en.arb`, nie in Widgets.
- `lib/domain/` ohne Flutter-Import und ohne Sätze.
- Material kommt aus `package:material_ui`, nicht aus `flutter/material.dart`.

## Version

`version: X.Y.Z+N` mit N = X*10000 + Y*100 + Z. Jeder weitergegebene Build
bekommt eine höhere Version.

## Vor dem Abschluss

```bash
dart run build_runner build   # nach Änderungen an Tabellen
flutter gen-l10n              # nach Änderungen an Texten
flutter analyze
flutter test
```

## Erinnerungen

- Nur lokale Termine über AlarmManager, kein Push: das bräuchte Internet,
  einen Server und Googles unfreie Bibliothek (nicht F-Droid-tauglich).
- `domain/reminder.dart` plant, `platform/reminder_scheduler.dart` setzt nach
  jeder Datenänderung alles neu. Die Bibliothek ignoriert bei Wiederholungen
  einen späteren Beginn, deshalb gibt es `alarmsFor`.
- Pünktlich nur mit „Wecker und Erinnerungen“ (`SCHEDULE_EXACT_ALARM`), das
  die Nutzerin oder der Nutzer erlauben muss; ohne sie ungefähr. Nicht
  `USE_EXACT_ALARM`, das ist für Wecker-Apps gedacht.
- Jedes Öffnen plant neu und löscht dabei auch fällige, von Android noch
  zurückgehaltene Termine. Deshalb zeigt die App Verpasstes selbst an
  (`ReminderConfig.overdue`): bis gemessen wurde, die nächste feste Uhrzeit
  kommt oder 12 Stunden um sind.
- Nach einem erzwungenen Beenden löscht Android alle Termine bis zum nächsten
  Start. Xiaomi tut das schon beim Wegwischen, wenn der Autostart fehlt.

## Veröffentlichen für F-Droid

Die Schritte stehen in `RELEASE.md`, hier steht, warum sie so sind. Vorbild ist
`mt`; vor Änderungen am Release dort nachsehen, was seither dazukam.

`./build_android.sh --github` baut das APK für alle und drei APKs nach
Prozessorart und legt sie als GitHub-Release `v<Version>` ab. F-Droid baut die
drei nach und übernimmt die Signatur **nur, wenn jedes Byte stimmt**. Deshalb:

* Vor dem ersten Build wird geprüft: Schlüssel gesetzt, Flutter genau aus
  `.flutter-version`, Arbeitsbaum sauber, HEAD genau auf dem gepushten Tag.
* Gebaut wird unter `/home/chrbayer/FeverLog` mit `PUB_CACHE` im Projekt, wie
  in der Recipe. Flutter schreibt den Pfad von
  `.dart_tool/flutter_build/dart_plugin_registrant.dart` in `libapp.so`; aus
  einem anderen Ordner gebaut, unterscheidet sich genau das. Nachgeprüft:
  zweimal frisch im selben Pfad gebaut, sind die APKs gleich.
* Die versionCodes je Prozessorart sind `10 * versionCode + 1/2/3`
  (`build.gradle.kts`), die Änderungshinweise heißen danach.
* Hochgeladen wird ohne `--clobber`.

**Native Bibliotheken ohne Build-ID.** Der NDK linkt mit `--build-id=sha1`,
einem Hash über die ungestrippte Bibliothek samt absoluter Pfade. Für die
CMake-Builds der Plugins (`libdartjni.so`) schaltet `build.gradle.kts` sie
ab, für SQLite `additional_flags` in `pubspec.yaml`.

**Ein NDK für alles.** `ndkVersion` steht fest in `build.gradle.kts`, nicht
`flutter.ndkVersion`. Gradle baut damit die Plugins; Flutters Build-Hooks
(SQLite) nähmen sonst das neueste installierte NDK. So geschah es bei 1.0.0:
`libsqlite3.so` kam aus NDK 30, `libdartjni.so` aus NDK 28, und F-Droids
Server hätte beides mit 28 gebaut. `build_android.sh` setzt deshalb
`ANDROID_NDK_HOME` auf genau diese Version, die Recipe nennt sie als `ndk:`,
und `test/project_config_test.dart` hält die beiden gleich.

**`EnableHcpp` steht fest im Manifest** (`false`, seit 1.0.2, wie in `mt`).
Fehlt der Eintrag, entscheidet Flutter nach seinem Kanal: auf `stable` aus,
ohne erkannten Kanal an, und F-Droid checkt die Version ohne Branch aus. Das
war bei 1.0.1 die einzige Abweichung.

**SQLite aus Quelltext.** `package:sqlite3` lädt sonst eine fertige
Bibliothek von GitHub, und F-Droid nimmt keine vorgebauten Binärdateien.
`hooks: user_defines: sqlite3: source: source` übersetzt stattdessen
`third_party/sqlite/sqlite3.c`, auch für `flutter test`.
