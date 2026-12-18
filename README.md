# Search Deutsch

Eine inoffizielle deutsche Fassung des WebKit-Browsers [Search von Office Commun](https://github.com/driceroland/Search). Dieses Repository enthält den macOS-Browser als Quellcode für Apple Silicon. Die Basis ist [Version 1.0.29](https://github.com/driceroland/Search/tree/20f73017c4725b8233db9461af57e953310da991).

## Was ist übersetzt?

Menüs, Einstellungen, Einführung und viele Dialoge sind auf Deutsch. Die Texte stehen direkt in den Swift-Dateien. Einzelne Meldungen können noch Englisch sein. Websites und Erweiterungen bestimmen ihre Sprache selbst.

## Lokal bauen

Du brauchst einen Mac mit Apple Silicon, macOS ab 14 und eine aktuelle Xcode-Installation unter `/Applications/Xcode.app`. Öffne Xcode vor dem ersten Build einmal, damit die benötigten Komponenten installiert sind.

```sh
git clone https://github.com/ruhrgut8en/Search-Deutsch.git
cd Search-Deutsch
bash Bauen.sh
open "$HOME/Library/Developer/Search-Deutsch/Builds"
```

Öffne im Finder den zuletzt erstellten Build-Ordner und starte **Search Deutsch.app**. Das Skript erstellt für jeden Build einen eigenen Ordner unter `~/Library/Developer/Search-Deutsch/Builds` außerhalb von iCloud Drive und prüft die lokale Ad-hoc-Signatur. Es verwendet zwei Compiler-Threads und verzichtet auf Swift-Optimierungen, um den Speicherbedarf beim Bauen zu begrenzen. Der erste Build kann mehrere Minuten dauern.

## Unterschiede zum Original

- Die App verwendet die eigene Kennung `de.local.searchbrowser` und das Profil `~/Library/Application Support/Search Deutsch`. Beide Browser können parallel installiert bleiben.
- Die App hat keine Notarisierung des Herstellers. Für WebAuthn mit USB-Sicherheitsschlüsseln, Passkeys und iCloud empfiehlt sich das signierte [Original](https://github.com/driceroland/Search/releases). Der lokale Build hat die dafür vorgesehenen Apple-Berechtigungen nicht.
- Automatische Herstellerupdates sind deaktiviert. Sicherheitskorrekturen müssen manuell aus dem Original übernommen werden. Prüfe vor dem Alltagseinsatz den aktuellen Stand des Originals.
- Die optionale Agentenfreigabe wird lokal über den macOS-Schlüsselbund an den Build gebunden. Nach einem Neubau kann eine erneute Freigabe erforderlich sein.
- Dieses Repository enthält keine Browserprofile, eingerichteten Erweiterungen oder privaten Modelldienste.

## Mithelfen

Für Übersetzungskorrekturen bitte den Menüpfad, den aktuellen Text und einen Vorschlag angeben. Persönliche Daten aus Bildschirmfotos entfernen.

## Lizenz

[MIT](LICENSE) · Copyright © 2026 Office Commun. Hinweise zu enthaltenen Komponenten stehen in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).
