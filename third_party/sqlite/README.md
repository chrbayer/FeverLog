# SQLite 3.55.0

Unverändert aus `sqlite-amalgamation-3550000.zip` von
<https://www.sqlite.org/download.html>, SHA3-256 des Archivs
`d1ae05ff834bde94ce8d795034d3727ea12fae09711b96703539ba580b824214`.
SQLite ist gemeinfrei (<https://www.sqlite.org/copyright.html>).

`package:sqlite3` würde sonst beim Bauen eine fertige Bibliothek von GitHub
laden. F-Droid baut nur aus Quelltext, deshalb übersetzt der Build-Hook diese
Datei (`hooks: user_defines: sqlite3` in `pubspec.yaml`). Beim Aktualisieren
die Version nehmen, die `package:sqlite3` in seinem CHANGELOG nennt.
