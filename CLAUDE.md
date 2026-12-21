# Projektkonventionen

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

`data/backup_crypto.dart`: AES-256-GCM, Schlüssel per Argon2id aus dem
Passwort, Parameter stehen in der Datei. Das Format nie so ändern, dass
Älteres nicht mehr lesbar ist; dafür gibt es `version`.

## Daten

Zeitstempel sind Epoch-Millisekunden, Temperaturen Hundertstel °C. Gespeichert
wird immer der abgelesene Wert; die Korrektur wird nur zur Anzeige berechnet.
Episoden sind Zeiträume: Messungen und Medikamente gehören über ihre Uhrzeit
dazu, nicht über eine Spalte. Episoden eines Profils überschneiden sich nicht.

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
- Nach einem erzwungenen Beenden löscht Android alle Termine bis zum nächsten
  Start. Xiaomi tut das schon beim Wegwischen, wenn der Autostart fehlt.
