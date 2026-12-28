# Eine neue Version veröffentlichen

Die Schritte in der Reihenfolge, in der sie passieren müssen. Das Warum steht
in CLAUDE.md, „Veröffentlichen für F-Droid".

Eine Version landet an zwei Stellen: als GitHub-Release mit vier APKs und,
ohne weiteres Zutun, bei F-Droid. F-Droid baut die App selbst aus dem
Quelltext, vergleicht sie Byte für Byte mit dem GitHub-Release und übernimmt
dessen Signatur nur, wenn beides übereinstimmt. Fast jede Regel unten dient
diesem Vergleich.

## Einmalig vorhanden

* **Der Release-Schlüssel** unter `~/keys/feverlog.jks`, Alias `feverlog`,
  samt Kennwort **an zwei getrennten Orten gesichert**. Ohne ihn gibt es kein
  Update mehr, das sich über die installierte App legt, und Deinstallieren
  löscht die Messwerte.
* **`gh`** ist bei GitHub angemeldet (`gh auth status`).
* **Das installierte Flutter** ist genau die Fassung aus `.flutter-version`.
* **Das NDK aus `android/app/build.gradle.kts`** (`ndkVersion`) ist
  installiert; das Skript nennt sonst den `sdkmanager`-Befehl.
* **Das Projekt liegt unter `/home/chrbayer/FeverLog`.** Flutter schreibt den
  Projektpfad in die App, und die F-Droid-Recipe baut unter genau diesem Pfad.

## 1. Version anheben

In `pubspec.yaml` Version **und** versionCode, beide zusammen:

```yaml
version: 1.1.0+10100
```

Der Code ist `Major * 10000 + Minor * 100 + Patch`. `flutter test` schlägt
fehl, wenn die beiden nicht zusammenpassen.

## 2. Änderungshinweis schreiben

Je Sprache **drei** Dateien mit demselben Text, benannt nach den versionCodes
der drei APKs, versionCode mal zehn plus 1, 2 und 3:

```
fastlane/metadata/android/de-DE/changelogs/101001.txt   (und …2, …3)
fastlane/metadata/android/en-US/changelogs/101001.txt   (und …2, …3)
```

Unter `10100.txt` findet F-Droid ihn nicht. `flutter test` prüft die drei
Dateien, `build_android.sh --github` noch einmal. Den Text für das
GitHub-Release nimmt das Skript aus der deutschen `…1.txt`.

Kurz halten, höchstens 500 Zeichen, geschrieben für Nutzerinnen und Nutzer,
nicht für Entwickler. F-Droid zeigt ihn als „Was ist neu". Die alten Dateien
bleiben liegen.

Hat sich an der Oberfläche etwas sichtbar geändert, auch die Screenshots
erneuern (README.md, „Store-Texte und Screenshots").

## 3. Prüfen

```bash
flutter analyze
flutter test
```

Beides muss ohne Befund durchlaufen.

## 4. Committen, taggen, pushen

```bash
git add -A
git commit -m "…  (1.1.0)"
git tag -a v1.1.0 -m "…  (1.1.0)"
git push origin master
git push origin v1.1.0
```

`git add -A`, nicht `git commit -a`: die neuen Änderungshinweise sind neue
Dateien. Der Tag heißt immer `v` plus Version, daran erkennt F-Droid die neue
Version.

**Ab jetzt bis nach Schritt 5 nichts mehr committen.** Das Release muss genau
aus dem getaggten Commit entstehen.

## 5. Bauen und veröffentlichen

Im **eigenen Terminal**, nicht über ein Werkzeug, das die Eingaben mitliest:

```bash
cd ~/FeverLog
export FEVERLOG_KEYSTORE_PASS="$(systemd-ask-password 'Kennwort:')"
export FEVERLOG_KEYSTORE_PATH=~/keys/feverlog.jks
./build_android.sh --github
```

Das Skript prüft vor dem ersten Build Schlüssel, Flutter-Version, Pfad,
sauberen Arbeitsbaum und dass HEAD genau auf dem gepushten Tag steht, und
bricht sonst mit einer Meldung ab. Dann baut es das APK für alle und drei APKs
nach Prozessorart, genau so, wie F-Droid sie baut, prüft, dass alle mit dem
Release-Schlüssel signiert sind, und legt alle vier als GitHub-Release ab.

Das APK für alle, `feverlog-1.1.0.apk`, ist auch das für das eigene Telefon.

## 6. Abwarten

Bei F-Droid ist **nichts von Hand** zu tun. Der Update-Check findet den neuen
Tag, liest Version und Code aus `pubspec.yaml`, legt die drei Build-Einträge
an, baut, vergleicht und veröffentlicht. Das kann einige Tage dauern.

`fdroid/com.chrbayer.feverlog.yml` ist die Fassung für den Merge Request. Nach
der Aufnahme pflegt F-Droid die Recipe selbst.

## Wenn etwas schiefgeht

* **Das Skript bricht vor dem Build ab.** Die Meldung sagt, welche Bedingung
  fehlt.
* **Ein Upload ist schiefgegangen.** Das Skript überschreibt nie. Solange
  F-Droid die Version noch nicht gebaut hat, die Datei von Hand löschen
  (`gh release delete-asset v1.1.0 <Datei>`) und das Skript erneut laufen
  lassen. Hat F-Droid sie schon veröffentlicht, **nichts ersetzen**, sondern
  eine neue Version machen.
* **F-Droids Vergleich schlägt fehl.** Im Build-Log steht, welche Datei
  abweicht. Ist es eine native Bibliothek, siehe CLAUDE.md.

## Sonderfälle

* **Flutter aktualisieren:** `.flutter-version` anpassen, prüfen und einmal
  `./build_android.sh` laufen lassen, dann erst veröffentlichen.
* **NDK wechseln:** `ndkVersion` in `android/app/build.gradle.kts` und `ndk:`
  in allen drei Blöcken der Recipe zusammen ändern; nach der Aufnahme die
  Recipe bei F-Droid per Merge Request. Sonst nie, auch nicht, wenn Flutter
  ein neueres vorschlägt.
* **SQLite aktualisieren:** siehe `third_party/sqlite/README.md`.
* **Ein Plugin mit nativem Code kommt dazu:** Beim ersten Release danach auf
  F-Droids Vergleich achten.
