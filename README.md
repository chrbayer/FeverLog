# FeverLog

<img src="tool/icon.svg" width="96" alt="">

Android-App zum Aufzeichnen und Verwalten von Fiebermessungen. Alle Daten
bleiben auf dem Gerät, ohne Konto und ohne Cloud.

## Stand

Fertig:

- mehrere Profile, eines davon als Standard
- Messungen mit Temperatur, Zeitpunkt, Messort, Methode, Symptomen und Notiz
- Medikamente, die das Fieber beeinflussen oder den Verlauf erklären
- Episoden, die Messungen und Medikamente einer Krankheit zusammenfassen
- Diagramm und Kennzahlen für 24 Stunden, 7 oder 30 Tage, einen freien
  Zeitraum oder eine Episode, auf Wunsch nur Werte um eine bestimmte Uhrzeit
- Erinnerung je Profil, einige Stunden nach der letzten Messung oder zu festen
  Uhrzeiten
- einstellbare Korrektur je Messort, als Schätzung neben dem Messwert
- °C und °F, Deutsch und Englisch, helles und dunkles Design
- PDF-Report für die Arztpraxis, genau für die gewählte Auswertung
- Sicherung als Datei, auf Wunsch mit Passwort verschlüsselt, und
  Wiederherstellung

Die Fieberstufen und Korrekturwerte sind Anhaltspunkte und ersetzen keine
ärztliche Beurteilung.

## Bauen

Die benötigte Flutter-Version steht in `.flutter-version`.

```bash
flutter pub get
flutter test
./build_android.sh --debug   # „FeverLog Dev“, eigene App mit eigenen Daten
./build_android.sh           # signiertes Release
```

### Release-Schlüssel

Android aktualisiert eine App nur, wenn sie mit demselben Schlüssel signiert
ist. Geht er verloren, bleibt nur Deinstallieren, und dabei gehen die
Messwerte verloren. Schlüssel und Passwort deshalb außerhalb des Repositorys
aufbewahren und sichern. Einmalig anlegen:

```bash
keytool -genkeypair -v -keystore ~/keys/feverlog.jks -alias feverlog \
  -keyalg RSA -keysize 4096 -validity 10000
```

Zum Bauen `FEVERLOG_KEYSTORE_PATH` und `FEVERLOG_KEYSTORE_PASS` setzen.

### Veröffentlichen

Jede Version erscheint als GitHub-Release und bei F-Droid, das die App selbst
baut und mit dem Release vergleicht. Die Schritte stehen in
[RELEASE.md](RELEASE.md).

### Store-Texte und Screenshots

Unter `fastlane/metadata/android/` liegen Titel, Beschreibungen,
Änderungshinweise und Bilder so, wie F-Droid sie aus dem Repository liest. Die
Screenshots kommen aus der App selbst:

```bash
flutter test tool/screenshots_test.dart --update-goldens
```

### SQLite

`third_party/sqlite/` enthält den SQLite-Quelltext, den der Build übersetzt,
statt eine fertige Bibliothek herunterzuladen. Details dort im README.

## Lizenz

GPL-3.0-or-later, siehe [LICENSE](LICENSE). SQLite in `third_party/sqlite/`
ist gemeinfrei. Die Schrift Roboto in
`assets/fonts/` steht unter der
[Apache-Lizenz 2.0](assets/fonts/Roboto_LICENSE.txt).
