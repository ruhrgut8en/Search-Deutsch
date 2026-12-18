import SwiftUI

// Every line of Settings, written down once.
//
// Settings › each section draws its groups from this list, and the ⌘F
// "Find a setting" field filters the same list, so a setting can't be on a
// page and missing from the search, or the other way round. Each line says
// which keys it reads and writes (the bench's `settings` verb answers with
// them, see Tests/settings_layout.py). The controls themselves are drawn in
// Settings.swift; what a merged control does to the old keys is here, on
// Preferences, so the switch and the bench write the same thing.

/// A titled group inside a section: a small heading with its icon, then
/// its rows in one card.
struct SettingsGroup: Identifiable {
    let id: String
    let page: SettingsPanel.Page
    let title: String
    let icon: String
}

/// One row of Settings.
struct SettingsItem: Identifiable {
    enum Kind {
        /// A control on the right of the row.
        case control
        /// A control wide enough to go under the words (pictures, long
        /// segmented choices).
        case wide
        /// No control: a feature that is always there, said so plainly.
        /// Only shown by the find field.
        case note
    }

    let id: String
    let group: String
    let icon: String
    let title: String
    /// One short line, under ~90 characters.
    let detail: String
    /// The rest of the story, behind the (i).
    var more: String? = nil
    /// The defaults keys the row reads and writes.
    var keys: [String] = []
    /// Other words someone might type for it.
    var words: [String] = []
    var kind: Kind = .control
    /// The row that makes this one count. It stands at the same level as
    /// every other row, and is only there while that one makes it count
    /// (see SettingsIndex.applies).
    var parent: String? = nil
    /// Only the find field shows it (moved to a menu, or always on).
    var findOnly = false
    /// Under its page's Advanced, folded away until opened (idea 1259):
    /// a rare power-user switch, kept but out of the way.
    var advanced = false
    /// One of the lines of a row that holds several (Settings draws it
    /// there, with its own control, not as a row of its own). The find
    /// field still shows it alone.
    var within: String? = nil

    var page: SettingsPanel.Page { SettingsIndex.group(group)?.page ?? .general }
}

enum SettingsIndex {
    // MARK: - groups

    static let groups: [SettingsGroup] = [
        .init(id: "browser", page: .general, title: "Dein Browser", icon: "globe.desk"),
        .init(id: "devices", page: .general, title: "Synchronisierung und Geräte", icon: "icloud"),
        .init(id: "downloads", page: .general, title: "Downloads", icon: "arrow.down.circle"),

        .init(id: "theme", page: .appearance, title: "Hell und dunkel", icon: "circle.lefthalf.filled"),
        .init(id: "window", page: .appearance, title: "Fenster", icon: "macwindow"),
        .init(id: "tablook", page: .appearance, title: "Tabs", icon: "textformat.size"),
        .init(id: "motion", page: .appearance, title: "Bewegung", icon: "wind"),

        .init(id: "themes", page: .themes, title: "Hintergrund der Startseite", icon: "photo.artframe"),

        .init(id: "newtabs", page: .tabs, title: "Neue Tabs", icon: "plus.square"),
        .init(id: "closing", page: .tabs, title: "Schließen und Wechseln", icon: "xmark.square"),
        .init(id: "memory", page: .tabs, title: "Arbeitsspeicher", icon: "moon.zzz"),
        .init(id: "tabbar", page: .tabs, title: "In der Tableiste", icon: "number"),
        .init(id: "tabwindows", page: .tabs, title: "Fenster", icon: "macwindow.on.rectangle"),

        .init(id: "search", page: .browsing, title: "Suche", icon: "magnifyingglass"),
        .init(id: "links", page: .browsing, title: "Links", icon: "link"),
        .init(id: "reading", page: .browsing, title: "Lesemodus", icon: "doc.plaintext"),
        .init(id: "video", page: .browsing, title: "Video", icon: "play.rectangle"),
        .init(id: "pages", page: .browsing, title: "Seiten", icon: "doc.richtext"),

        .init(id: "arc", page: .spaces, title: "Umstieg von Arc", icon: "arrow.down.forward.square"),
        .init(id: "spaces", page: .spaces, title: "Bereiche und Profile", icon: "rectangle.3.group"),
        .init(id: "pins", page: .spaces, title: "Angeheftete Tabs", icon: "pin"),
        .init(id: "opening", page: .spaces, title: "Öffnen und Starten", icon: "command"),

        .init(id: "passwords", page: .passwords, title: "Deine Passwörter", icon: "key"),
        .init(id: "apple", page: .passwords, title: "Apple-Passwörter", icon: "lock.rectangle.stack"),
        .init(id: "forms", page: .passwords, title: "Formulare ausfüllen", icon: "character.cursor.ibeam"),

        .init(id: "blocking", page: .privacy, title: "Schutz vor Tracking", icon: "shield"),
        .init(id: "permissions", page: .privacy, title: "Website-Berechtigungen", icon: "checkmark.shield"),
        .init(id: "clear", page: .privacy, title: "Löschen", icon: "trash"),

        .init(id: "shortcuts", page: .keyboard, title: "Tastaturkurzbefehle", icon: "command"),
        .init(id: "mouse", page: .keyboard, title: "Maus und Trackpad", icon: "computermouse"),
        .init(id: "anywhere", page: .keyboard, title: "Aus anderen Apps", icon: "macwindow.on.rectangle"),

        .init(id: "updates", page: .about, title: "Updates", icon: "arrow.triangle.2.circlepath"),
        .init(id: "news", page: .about, title: "Neuigkeiten per E-Mail", icon: "envelope.open"),
        .init(id: "developer", page: .about, title: "Entwicklung", icon: "hammer"),

        // Drawn by ExtensionsPage itself; here so the find field reaches it.
        .init(id: "extensions", page: .extensions, title: "Installiert", icon: "puzzlepiece.extension"),
    ]

    static func group(_ id: String) -> SettingsGroup? { groups.first { $0.id == id } }
    static func groups(of page: SettingsPanel.Page) -> [SettingsGroup] { groups.filter { $0.page == page } }
    static func items(in group: String) -> [SettingsItem] {
        items.filter { $0.group == group && !$0.findOnly && !$0.advanced && $0.within == nil }
    }
    /// The rows under a page's Advanced, in the order of its groups.
    static func advanced(of page: SettingsPanel.Page) -> [SettingsItem] {
        groups(of: page).flatMap { group in
            items.filter { $0.group == group.id && $0.advanced && !$0.findOnly && $0.within == nil }
        }
    }
    /// The lines of a row that holds several.
    static func lines(of row: String) -> [SettingsItem] { items.filter { $0.within == row } }
    /// The find field's results with no line drawn twice. A line whose row
    /// was found too is left out, since the row shows it underneath. The
    /// exception is a line that doesn't apply right now: its row hides it,
    /// so it stays in the results on its own, dimmed.
    @MainActor static func drawnOnce(_ found: [SettingsItem], _ prefs: Preferences) -> [SettingsItem] {
        let ids = Set(found.map(\.id))
        return found.filter { line in
            guard let row = line.within, ids.contains(row) else { return true }
            return !applies(line, prefs)
        }
    }
    /// Every row a page draws, Advanced included: what the cut in half
    /// of 27 Nov 2026 counted.
    static var drawn: [SettingsItem] { items.filter { !$0.findOnly && $0.within == nil } }

    // MARK: - rows

    static let items: [SettingsItem] = ([
        // General
        .init(id: "general.default", group: "browser", icon: "link.badge.plus",
              title: "Links aus anderen Apps öffnen", detail: "Links aus Mail, Slack und anderen Apps in Search öffnen",
              words: ["default browser"]),
        .init(id: "mail.webmail", group: "browser", icon: "envelope",
              title: "E-Mail-Links öffnen in", detail: "E-Mails in einem Tab mit Gmail oder einem anderen Webmail-Dienst schreiben",
              more: "E-Mail-Links (mailto:) öffnen neben der Seite eine neue Nachricht im Webmail-Dienst. Adresse, Betreff und Text sind bereits eingetragen. Auch aus privaten Tabs öffnet sich dafür ein normaler Tab, in dem du angemeldet bist. Sobald Search E-Mail-Links öffnet, gilt das auch für Links aus anderen Apps und „Feedback senden“.",
              keys: ["mail.webmail"], words: ["email", "mailto", "gmail", "mail", "outlook", "fastmail", "proton", "webmail", "compose"]),
        .init(id: "mail.default", group: "browser", icon: "envelope.badge",
              title: "E-Mail-Links mit Search öffnen", detail: "Auch Links aus anderen Apps öffnen deinen Webmail-Dienst",
              more: "macOS bittet um Bestätigung. Zum Rückgängigmachen wählst du in „Mail › Einstellungen › Allgemein › Standardprogramm für E-Mails“ eine andere App.",
              words: ["email", "mailto", "gmail", "mail", "default email", "handler"], parent: "mail.webmail"),
        .init(id: "general.import", group: "browser", icon: "square.and.arrow.down.on.square",
              title: "Daten importieren", detail: "Lesezeichen, Verlauf, Passwörter und Erweiterungen aus einem anderen Browser",
              more: "Importiere Daten aus einem anderen Browser auf diesem Mac oder aus dessen Exportdatei. Alles bleibt auf deinem Mac.",
              words: ["import", "chrome", "safari", "arc", "migrate"]),
        .init(id: "general.exportSpaces", group: "browser", icon: "square.and.arrow.up.on.square",
              title: "Bereiche exportieren", detail: "Alle Bereiche mit angehefteten Tabs, Ordnern und offenen Tabs in einer Datei",
              more: "Wähle eine Lesezeichendatei für alle Browser mit einem Ordner je Bereich, angehefteten Tabs, Ordnern und einem Unterordner für offene Tabs. Das eigene Bereichsformat von Search erhält auch Farben und Symbole. Es lässt sich über „Daten importieren › Datei …“ wieder einlesen. Den Export findest du auch unter „Ablage › Bereiche exportieren …“.",
              words: ["export", "backup", "spaces", "pins", "bookmarks", "html", "save", "leave", "moving"], findOnly: true),
        .init(id: "general.exportBookmarks", group: "browser", icon: "square.and.arrow.up",
              title: "Lesezeichen exportieren", detail: "Lesezeichen eines Profils in einer Datei für den Import in andere Browser",
              more: "Speichert die Lesezeichen des aktuellen Fensterprofils als HTML-Datei für alle Browser. Jedes Profil erhält eine eigene Datei. Nach einer externen Bearbeitung kannst du sie über „Daten importieren › Datei …“ einlesen und mit „Lesezeichen ersetzen …“ die bisherigen ersetzen. Der Export ist auch unter „Ablage › Lesezeichen exportieren …“ verfügbar.",
              words: ["export", "backup", "bookmarks", "html", "netscape", "save", "leave", "moving"], findOnly: true),
        .init(id: "icloud", group: "devices", icon: "icloud",
              title: "Mit iCloud synchronisieren", detail: "Gleicht Tabs, angeheftete Tabs, Bereiche und Lesezeichen mit deinem iPhone und anderen Macs ab",
              more: "Über deine eigene iCloud synchronisiert Search Ende-zu-Ende-verschlüsselt angeheftete Tabs, Bereiche, Lesezeichen, Suchmaschine und Darstellung. Dein iPhone und andere Macs zeigen offene Tabs im Verlauf und im Adressfeld unter „Tabs auf anderen Geräten“. Private Tabs, Verlauf, Passwörter, Cookies und Anmeldungen bleiben lokal. Bei einer Neuinstallation beginnt die Synchronisierung nach dem Willkommensdialog. Du kannst sie dort vorher ausschalten. Bei bestehenden Installationen ist sie zunächst aus. Solange sie aus ist, überträgt Search darüber keine Daten. Für das iPhone brauchst du diese Option. Ist zusätzlich der Ordnerabgleich aktiv, vermittelt dieser Mac angeheftete Tabs, Bereiche, Lesezeichen und Einstellungen auch zwischen dem iPhone und Macs mit einem anderen iCloud-Account.",
              keys: ["icloud.sync"], words: ["sync", "icloud", "iphone", "ios", "cloudkit", "other devices", "devices", "icloud tabs", "tabs on other devices", "handoff", "cloudkit sync", "iphone sync"]),
        .init(id: "icloud.erase", group: "devices", icon: "trash",
              title: "Search-Daten aus iCloud löschen", detail: "Die Daten bleiben auf allen Geräten erhalten. Die Synchronisierung endet auf diesem Mac",
              words: ["icloud", "delete", "erase", "remove", "sync"], parent: "icloud"),
        .init(id: "handoff", group: "devices", icon: "iphone.and.arrow.forward",
              title: "Handoff für iPhone und iPad", detail: "Die aktuelle Seite erscheint wie bei Safari im App-Umschalter",
              more: "Auf anderen Macs erscheint die Seite auch am Ende des Docks. macOS übergibt die Adresse an Geräte mit deinem Apple Account und aktivem Handoff. Am Mac findest du die Option unter „Systemeinstellungen › Allgemein › AirDrop & Handoff“. Private Tabs und Bereiche mit getrennten Anmeldungen sind ausgeschlossen. Ist Search dein Standardbrowser, öffnen sich hier auch vom iPhone übergebene Seiten.",
              keys: ["handoff"], words: ["handoff", "continuity", "iphone", "ipad", "devices", "app switcher", "multitasking"]),
        .init(id: "sync", group: "devices", icon: "folder.badge.gearshape",
              title: "Macs über einen Ordner synchronisieren", detail: "Gleicht deine Macs über einen Ordner deiner Wahl ab. Nur für Macs",
              more: "Der ältere Ordnerabgleich funktioniert für alle Profile auch ohne iCloud. Er unterstützt weder das iPhone noch offene Tabs. Wähle auf allen Macs in Search denselben gemeinsamen Ordner, etwa in Dropbox oder iCloud Drive. Search legt dort nur kleine Dateien ab und braucht keinen eigenen Account oder Server. Verlauf, Passwörter, Cookies und Anmeldungen bleiben lokal. Mit zusätzlichem iCloud-Abgleich vermittelt dieser Mac angeheftete Tabs, Bereiche, Lesezeichen und Einstellungen auch zwischen deinem iPhone und Macs mit einem anderen iCloud-Account. Offene Tabs laufen nur über iCloud.",
              keys: ["sync.folder"], words: ["sync", "folder", "dropbox", "icloud drive", "other mac", "devices", "mac", "profiles", "legacy", "older"], advanced: true),
        .init(id: "quit.confirm", group: "browser", icon: "power",
              title: "Vor dem Beenden nachfragen", detail: "Vor dem Beenden mit ⌘Q oder „Search beenden“ nachfragen",
              keys: ["quit.confirm"], words: ["quit", "cmd q"], advanced: true),
        .init(id: "downloads.folder", group: "downloads", icon: "folder",
              title: "Speicherort", detail: "", keys: ["downloads"], words: ["download folder", "profile"]),
        .init(id: "downloads.ask", group: "downloads", icon: "questionmark.folder",
              title: "Vor jedem Download nach dem Speicherort fragen", detail: "Für jeden Download öffnet sich ein Speicherdialog",
              keys: ["downloads.ask"]),
        .init(id: "downloads.extras", group: "downloads", icon: "arrow.down.to.line",
              title: "Downloads und lokale Dateien", detail: "Downloadtaste, Bildschirmfotos und Markdown-Vorschau",
              kind: .wide, advanced: true),
        .init(id: "markdown.local", group: "downloads", icon: "doc.plaintext",
              title: "Markdown-Dateien ansehen und bearbeiten", detail: "Lokale .md- und .markdown-Dateien in einem Dokumenttab öffnen",
              more: "Änderungen bleiben bis zum Speichern im Tab. Wenn du die Option ausschaltest, gilt das ab dem nächsten Öffnen oder Neuladen einer Datei.",
              keys: ["markdown.local"], words: ["markdown", "editor", "local files", "preview"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.button", group: "downloads", icon: "arrow.down.to.line",
              title: "Downloadtaste immer anzeigen", detail: "Sonst erscheint die Taste nur während eines Downloads",
              keys: ["downloads.button"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.screenshots", group: "downloads", icon: "camera.viewfinder",
              title: "Bildschirmfotos in Downloads anzeigen", detail: "Bildschirmfotos mit ⇧⌘3, ⇧⌘4 oder ⇧⌘5 kannst du aus der Liste auf eine Seite ziehen",
              more: "Search beobachtet den Ordner für Bildschirmfotos und zeigt nur neue Aufnahmen an. Standardmäßig ist das der Schreibtisch. Den Ort änderst du unter „⇧⌘5 › Optionen“. Die Dateien bleiben im Ordner und auf deinem Mac. macOS fragt eventuell einmal nach Zugriff.",
              keys: [Screenshots.key],
              words: ["screenshot", "screen shot", "capture", "library", "arc", "desktop", "drag", "upload", "image"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.icons", group: "downloads", icon: "folder",
              title: "Symbole für Downloadaktionen", detail: "Ordner, ▶ und rotes ✕ für „Im Finder zeigen“, „Fortsetzen“ und „Entfernen“",
              keys: ["downloads.icons"], words: ["show in finder", "resume", "play", "remove", "icon", "icons", "x", "cross", "delete", "buttons", "symbols"], advanced: true, within: "downloads.extras"),
        .init(id: "downloads.open", group: "downloads", icon: "tray.and.arrow.down",
              title: "Downloads öffnen", detail: "Über die Downloadtaste, ⇧⌘J oder „Verlauf › Downloads“",
              more: "Öffne die Downloads als Tab, als schwebende Karte neben der Downloadtaste oder in der Seitenleiste neben der Webseite.",
              keys: ["downloads.open"], words: ["downloads window", "popover", "side panel"], advanced: true),

        // Themes
        .init(id: "home.theme", group: "themes", icon: "photo.artframe",
              title: "Hintergrund der Startseite", detail: "Leere Tabs mit einer Farbe, einem Farbverlauf oder einem eigenen Bild gestalten",
              more: "Standardmäßig aus. Search erstellt den Hintergrund einmal und zeigt ihn nur in leeren Tabs. Ein eigenes Bild wird in Search kopiert und bleibt auf deinem Mac.",
              keys: ["home.theme", "home.theme.image", "home.tuning", "home.theme.behindSidebar"],
              words: ["themes", "wallpaper", "background", "gradient", "colour", "color", "solid", "new tab", "image", "picture", "photo", "sidebar", "behind", "tab bar", "translucent"],
              kind: .wide),

        // Appearance
        .init(id: "look", group: "theme", icon: "circle.lefthalf.filled",
              title: "Erscheinungsbild", detail: "Hell, dunkel oder wie auf deinem Mac. Webseiten passen sich ebenfalls an",
              keys: ["look"], words: ["dark mode", "light mode", "theme", "system"], kind: .wide),
        .init(id: "pages.dusk", group: "theme", icon: "moon",
              title: "Helle Seiten abdunkeln", detail: "Auch Seiten ohne eigenen Dunkelmodus abdunkeln",
              more: "Websites mit eigenem Dunkelmodus passen sich bereits an. Mit ⇧⌘D wechselst du für die aktuelle Website, mit ⌥⇧⌘D pausierst du überall.",
              keys: ["pages.dusk"], words: ["dark", "dusk", "night"], parent: "look"),
        .init(id: "inspector.colors", group: "theme", icon: "hammer",
              title: "Web-Inspektor", detail: "Farben wie in Chrome und ein dunkler Inspektor auch im hellen Modus",
              kind: .wide, advanced: true),
        .init(id: "inspector.chrome", group: "theme", icon: "paintpalette",
              title: "Chrome-Farben im Web-Inspektor",
              detail: "Flache Tableiste und DevTools-Farben für Leiste und Code",
              more: "Ausgeschaltet bleibt die Originaldarstellung des Web-Inspektors erhalten. Seine Bereiche und Werkzeuge ändern sich nicht.",
              keys: ["inspector.chrome"], words: ["devtools", "inspect", "console", "chrome"], advanced: true, within: "inspector.colors"),
        .init(id: "inspector.dark", group: "theme", icon: "moon.stars",
              title: "Web-Inspektor immer dunkel anzeigen", detail: "Die Werkzeuge bleiben im hellen Modus von Search dunkel",
              more: "Ausgeschaltet folgt der Inspektor dem Erscheinungsbild von Search. Das gilt auch für aktivierte Chrome-Farben.",
              keys: ["inspector.dark"], words: ["devtools", "inspect", "console", "dark"], advanced: true, within: "inspector.colors"),
        .init(id: "tabs.layout", group: "window", icon: "sidebar.left",
              title: "Tabs", detail: "Oben im Fenster, seitlich als Spalte oder nur als Symbole",
              more: "Die schmale Leiste zeigt nur Tabsymbole. Beim Zeigen erscheint der Titel als Hinweis, die Symbole bleiben gleich groß.",
              keys: ["sidebar", "sidebar.position", "sidebar.icons"],
              words: ["sidebar", "vertical tabs", "column", "left", "right", "top", "tab bar", "position",
                      "icons only", "compact", "collapsed", "narrow", "favicons"], kind: .wide),
        .init(id: "sidebar.icons.crossMiddle", group: "window", icon: "xmark.circle",
              title: "Schließtaste in der Symbolmitte", detail: "Bei reiner Symbolansicht erscheint ein großes ×, sobald du auf den aktiven Tab zeigst",
              more: "Ein Klick auf das große × schließt den Tab. Es ist leichter zu treffen als das kleine × in der Ecke. Ist die Option aus, erscheint das × kurz verzögert in der Kachelecke. Ein Klick in die Mitte öffnet die Adresse.",
              keys: ["sidebar.icons.crossMiddle"], words: ["close button", "close tab", "x", "cross", "centre", "center", "middle", "icons only", "accessibility", "bigger", "hover"], within: "tabs.layout"),
        .init(id: "sidebar.hides", group: "window", icon: "sidebar.squares.left",
              title: "Seitenleiste erst am Bildschirmrand einblenden", detail: "Die Seite füllt das Fenster. Mit ⌘S bleiben die Tabs eingeblendet",
              keys: ["sidebar.hides"], words: ["auto hide", "sidebar"], parent: "tabs.layout"),
        .init(id: "window.column", group: "window", icon: "sidebar.left",
              title: "Seitenleiste", detail: "Ein- und Ausklappen, Tasten und Kartenansicht im Vollbild",
              kind: .wide, advanced: true),
        .init(id: "sidebar.slides", group: "window", icon: "rectangle.lefthalf.inset.filled.arrow.left",
              title: "Seitenleiste gleitend einblenden", detail: "Die Seitenleiste gleitet bei ⌘S oder am Fensterrand sanft ein und aus",
              more: "Bei „Systemeinstellungen › Bedienungshilfen › Anzeige › Bewegung reduzieren“ blendet sich die Leiste sanft ein und aus. Mit „Animationen reduzieren“ erscheint und verschwindet sie sofort.",
              keys: [Motion.slidesKey], words: ["animation", "animate", "smooth", "slide", "sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldIcons", group: "window", icon: "arrow.down.right.and.arrow.up.left",
              title: "Mit ⌘S nur Symbole anzeigen", detail: "Die Tabs bleiben als schmale Symbolleiste sichtbar. Drücke erneut ⌘S, um die Titel zu sehen",
              more: "Ausgeschaltet verbirgt ⌘S die Leiste ganz. Die Seite füllt das Fenster. Eingeschaltet zeigt der Zeiger am Fensterrand die Symbole mit Titeln über der Seite, sofern „Seitenleiste nur mit ⌘S einblenden“ aus ist.",
              keys: ["sidebar.foldIcons"], words: ["collapse", "collapsed", "compact", "narrow", "hide sidebar", "icons only", "favicons"], advanced: true, within: "window.column"),
        .init(id: "sidebar.foldStays", group: "window", icon: "hand.raised",
              title: "Seitenleiste nur mit ⌘S einblenden", detail: "Eine mit ⌘S eingeklappte Leiste bleibt auch am Fensterrand zu",
              more: "Ausgeschaltet genügt es wie in Arc, den Zeiger an den Fensterrand oder schnell darüber hinaus zu bewegen. Die eingeklappte Leiste erscheint über der Seite. Automatisch ausgeblendete Leisten erreichst du weiterhin am Rand.",
              keys: ["sidebar.foldStays"], words: ["hover", "edge", "peek", "hide sidebar", "auto show", "sidebar", "arc", "shortcut"], advanced: true, within: "window.column"),
        .init(id: "fold.saysOpenedBehind", group: "window", icon: "text.bubble",
              title: "Auf neue Links im Hintergrund hinweisen", detail: "Unten im Fenster erscheint ein Hinweis. Per Klick wechselst du zum neuen Tab.",
              keys: ["fold.saysOpenedBehind"], words: ["opened in a new tab", "notice", "toast", "background tab", "cmd click", "folded", "hidden sidebar", "arc"], advanced: true, within: "window.column"),
        .init(id: "fold.loadingLine", group: "window", icon: "slider.horizontal.below.rectangle",
              title: "Ladefortschritt am oberen Seitenrand", detail: "Eine dünne Linie zeigt den Ladefortschritt der Seite",
              more: "Eine Linie am oberen Seitenrand zeigt den Ladefortschritt und verschwindet danach. Das gilt für seitliche, obere und ausgeblendete Tabs. Ohne diese Option zeigt nur der Ring am Tab den Ladevorgang an.",
              keys: ["fold.loadingLine"], words: ["loading", "progress", "line", "bar", "spinner", "indicator", "load", "hidden sidebar", "folded", "arc"]),
        .init(id: "layout.cards", group: "window", icon: "rectangle.inset.filled",
              title: "Seite als Karte anzeigen", detail: "Etwas Abstand um die Seite und abgerundete Ecken",
              more: "Ausgeschaltet reicht die Seite bis zum Fensterrand. Die Seitenleiste ist weiß mit einer feinen Trennlinie.",
              keys: ["layout.cards"], words: ["edge to edge", "rounded", "margin"], kind: .wide, parent: "tabs.layout"),
        .init(id: "layout.cardsFullScreen", group: "window", icon: "arrow.up.left.and.arrow.down.right",
              title: "Kartenansicht im Vollbild beibehalten", detail: "Sonst reicht die Seite im Vollbild bis zum Rand",
              keys: ["layout.cardsFullScreen"], words: ["full screen", "fullscreen", "card", "margin", "rounded", "zen", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.floating", group: "window", icon: "sidebar.left",
              title: "Ausgeblendete Seitenleiste als Karte einblenden", detail: "Im randlosen Modus erscheint die eingeklappte oder ausgeblendete Leiste als abgerundete Karte",
              keys: ["sidebar.floating"], words: ["floating", "island", "card", "edge to edge", "rounded", "sidebar", "folded", "hidden"], advanced: true, within: "window.column"),
        .init(id: "window.squareFolded", group: "window", icon: "square",
              title: "Eckige Fenster bei ausgeblendeter Seitenleiste", detail: "Mit ⌘S verschwinden die runden Fensterecken zusammen mit der Leiste und kehren mit ihr zurück",
              keys: ["window.squareFolded"], words: ["corners", "corner radius", "rounded", "square", "edge to edge", "edgeless", "hide sidebar", "fold"], advanced: true, within: "window.column"),
        .init(id: "window.lightsFullScreen", group: "window", icon: "circle.grid.3x3.circle",
              title: "Fenstertasten neben den Tabs im Vollbild", detail: "Fenster schließen und Vollbild beenden, ohne den Zeiger nach oben zu bewegen",
              more: "Die drei Fenstertasten bleiben auch im Vollbild an ihrem Platz in der Ecke der Seitenleiste oder vor den oberen Tabs. Die Menüleiste erscheint weiterhin am oberen Bildschirmrand.",
              keys: ["window.lightsFullScreen"], words: ["traffic lights", "window buttons", "close", "full screen", "fullscreen", "exit full screen", "red yellow green"], advanced: true, within: "window.column"),
        .init(id: "window.menuBarOver", group: "window", icon: "menubar.rectangle",
              title: "Menüleiste im Vollbild über der Seite", detail: "Die Seite bleibt an ihrem Platz, wenn die Menüleiste erscheint",
              more: "Ausgeschaltet schiebt die Menüleiste Tabs, Leisten und Seite nach unten wie in Safari und Chrome. Eingeschaltet liegt sie wie vor Version 1.0.17 darüber.",
              keys: ["window.menuBarOver"], words: ["menu bar", "full screen", "fullscreen", "overlay", "over", "shift", "move", "push", "jump", "top bar", "hover", "reveal"], advanced: true, within: "window.column"),
        .init(id: "window.top", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "Tabs oben anzeigen", detail: "Zurück, Vorwärts und Neu laden links sowie eine flachere Tableiste",
              kind: .wide, advanced: true),
        .init(id: "toolbar.left", group: "window", icon: "arrow.left.arrow.right",
              title: "Zurück, Vorwärts und Neu laden links", detail: "Neben den Fenstertasten vor den Tabs",
              keys: ["toolbar.left"], words: ["toolbar", "buttons", "navigation"], advanced: true, within: "window.top"),
        .init(id: "tabs.compact", group: "window", icon: "rectangle.compress.vertical",
              title: "Kompakte Tableiste", detail: "Weniger Abstand über und unter den Tabs schafft mehr Platz für die Seite",
              keys: ["tabs.compact"], words: ["compact", "slim", "thin", "height", "padding", "tab bar", "toolbar"], advanced: true, within: "window.top"),
        .init(id: "address.shown", group: "window", icon: "link",
              title: "Adressleiste immer anzeigen", detail: "Die vollständige Adresse bleibt sichtbar und lässt sich direkt bearbeiten",
              keys: ["address.shown"], words: ["address bar", "url", "location", "url bar", "omnibox", "full address", "full url", "https", "protocol", "url field", "address field", "sidebar"]),
        .init(id: "address.floatingOnCommand", group: "window", icon: "macwindow",
              title: "Mit ⌘L das schwebende Adressfeld öffnen", detail: "Zum Eingeben in die Adressleiste klicken",
              keys: ["address.floatingOnCommand"], words: ["command l", "address bar", "floating address", "center", "centre", "address field"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.floatingOnClick", group: "window", icon: "macwindow",
              title: "Schwebendes Feld beim Klick auf die Adresse öffnen", detail: "Die vollständige Adresse wie in Arc über der Seite bearbeiten",
              keys: ["address.floatingOnClick"], words: ["click", "address bar", "floating address", "center", "centre", "address field", "arc", "command bar"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.siteOnly", group: "window", icon: "link",
              title: "Nur den Websitenamen anzeigen", detail: "Zum Beispiel searchbrowser.app mit einer Taste davor, die die ganze Adresse kopiert",
              more: "Wie in Arc bei ausgeblendeten vollständigen Adressen. Ein Klick in die Adressleiste zeigt die ganze Adresse zum Bearbeiten.",
              keys: ["address.siteOnly"], words: ["address bar", "url", "domain", "host", "site", "full url", "short", "minimal", "copy link", "arc"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.paneToolbars", group: "window", icon: "rectangle.split.2x1",
              title: "Eigene Symbolleiste je Seite in geteilter Ansicht", detail: "Bei oberer Adressleiste hat jede Seite eigene Tasten für Zurück, Vorwärts und Neu laden sowie ein Adressfeld",
              more: "Wie in Arc erhält jede geteilte Seite eine eigene Leiste mit Adresse und Schließtaste. So kannst du alle Seiten direkt bedienen.",
              keys: ["address.paneToolbars"], words: ["split", "split view", "toolbar", "address bar", "pane", "arc", "each page"],
              parent: "address.shown", within: "address.shown"),
        .init(id: "address.width", group: "window", icon: "arrow.left.and.right",
              title: "Breite des Adressfelds", detail: "Vor den Tabs am oberen Fensterrand",
              keys: ["address.width"], words: ["address bar", "url", "width", "wide"], parent: "address.shown", advanced: true),
        .init(id: "address.place", group: "window", icon: "rectangle.topthird.inset.filled",
              title: "Position der Adressleiste", detail: "Wenn die Tabs seitlich angeordnet sind",
              more: "Wie in Chrome steht die Adresse in einer eigenen Leiste über der Seite. Links stehen Zurück, Vorwärts und Neu laden, rechts die Erweiterungen. Diese Tasten entfallen dann in der Seitenleiste.",
              keys: ["address.place"],
              words: ["address bar", "url", "toolbar", "top", "above", "chrome", "position", "extensions", "back", "reload"],
              parent: "address.shown", advanced: true),
        .init(id: "scrollbars.fade", group: "window", icon: "scroll",
              title: "Rollbalken nach dem Scrollen ausblenden", detail: "Schmale Balken erscheinen nur beim Scrollen über der Seite, auch mit der Maus",
              more: "Zeigt die Rollbalken wie bei einem Trackpad an. Ausgeschaltet gilt „Systemeinstellungen › Erscheinungsbild › Rollbalken einblenden“.",
              keys: ["scrollbars.fade"], words: ["scroll bar", "scrollbar", "scrollbars", "overlay", "fade", "hide", "auto hide", "when scrolling"], advanced: true),
        .init(id: "window.glass", group: "window", icon: "square.on.square.intersection.dashed",
              title: "Glaseffekt", detail: "Durch Tabs und Rahmen siehst du den Hintergrund des Fensters unscharf",
              more: "Wie in Arc und Zen übernimmt das Glas die Bereichsfarbe. Transparenz und Körnung stellst du im Bereichsmenü unter „Farbe …“ ein. Im Vollbild entfällt der Effekt.",
              keys: ["window.glass"], words: ["glass", "translucent", "transparent", "blur", "frosted", "vibrancy", "see through", "arc", "zen"]),
        .init(id: "window.glass.style", group: "window", icon: "drop",
              title: "Glasstil", detail: "Milchglas oder Liquid Glass von macOS",
              keys: ["window.glass.style"], words: ["liquid glass", "liquid", "frosted", "glass", "tahoe"], parent: "window.glass"),
        .init(id: "window.glass.clear", group: "window", icon: "circle.lefthalf.filled",
              title: "Transparenz", detail: "Von der Farbe des Bereichs bis zu klarem Glas",
              keys: ["window.glass.clear"], words: ["transparency", "tint", "opacity", "glass"], parent: "window.glass"),
        .init(id: "window.glass.grain", group: "window", icon: "circle.dotted",
              title: "Körnung", detail: "Feine Körnung auf dem Glas",
              keys: ["window.glass.grain"], words: ["grain", "noise", "texture", "glass"], parent: "window.glass", advanced: true),
        .init(id: "tabs.liquid", group: "tablook", icon: "drop.halffull",
              title: "Tab mit Liquid Glass", detail: "Eine Glasfläche gleitet beim Wechsel zum aktiven Tab",
              more: "Beim Gleiten verzerrt das Glas die darunterliegenden Tabs. Geteilte Seiten bleiben grau, farbige angeheftete Kacheln behalten ihren Stil. Für Kacheln gilt „Glaseffekt für angeheftete Kacheln“. Bei reduzierter Bewegung springt das Glas direkt zum gewählten Tab.",
              keys: ["tabs.liquid"], words: ["liquid glass", "liquid", "glass", "active tab", "selected tab", "animation", "wobble"], advanced: true),
        .init(id: "tabs.liquid.pins", group: "tablook", icon: "pin",
              title: "Glaseffekt für angeheftete Kacheln", detail: "Auch die aktive angeheftete Kachel liegt unter Glas",
              keys: ["tabs.liquid.pins"], words: ["liquid glass", "glass", "pinned", "pin", "square"], advanced: true, within: "tabs.liquid"),
        .init(id: "sidebar.roomy", group: "tablook", icon: "textformat.size.larger",
              title: "Mehr Platz für Tabs", detail: "Höhere Zeilen, größere Titel und größere angeheftete Kacheln in der Seitenleiste",
              keys: ["sidebar.roomy"], words: ["bigger", "larger", "text size", "accessibility"], parent: "tabs.layout"),
        .init(id: "sidebar.roomy.squares", group: "tablook", icon: "square.grid.2x2",
              title: "Größere angeheftete Kacheln", detail: "Die angehefteten Kacheln wachsen mit den Zeilen. Sonst bleibt ihre Größe gleich",
              keys: ["sidebar.roomy.squares"], words: ["pins", "pinned", "squares", "small", "smaller", "favorites", "arc", "laptop"],
              within: "sidebar.roomy"),
        .init(id: "sidebar.doorsUp", group: "tablook", icon: "rectangle.topthird.inset.filled",
              title: "Tasten oben", detail: "Bei genügend Platz erscheinen Lesezeichen, Erweiterungen und Downloads neben den Navigationstasten",
              keys: ["sidebar.doorsUp"], words: ["minimal", "toolbar", "footer", "bottom", "icons", "clean"], advanced: true, within: "window.column"),
        .init(id: "extensions.atAddress", group: "tablook", icon: "puzzlepiece.extension",
              title: "Erweiterungen neben der Adresse", detail: "Angeheftete Erweiterungen stehen neben der Adresse oder bei Platzmangel in Zeilen darunter",
              keys: ["extensions.atAddress"], words: ["extensions", "pinned", "arc", "address", "grid", "rows", "toolbar"], advanced: true, within: "window.column"),
        .init(id: "buttons.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "Tasten", detail: "Blende Tasten aus, die du per Kurzbefehl erreichst. So bleibt mehr Platz für Tabs",
              kind: .wide, advanced: true),
        .init(id: "helm.shown", group: "tablook", icon: "arrow.left.arrow.right",
              title: "Zurück, Vorwärts und Neu laden", detail: "Blende Tasten aus, die du per Kurzbefehl erreichst. So bleibt mehr Platz für Tabs",
              more: "⌘[, ⌘] und ⌘R funktionieren immer. In der Seitenleiste stehen die Tasten neben den Fenstertasten, bei oberen Tabs am Ende der Leiste.",
              keys: ["helm.back.hidden", "helm.forward.hidden", "helm.reload.hidden"],
              words: ["toolbar", "buttons", "navigation", "hide", "back", "forward", "reload", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "foot.shown", group: "tablook", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "Tasten unter der Seitenleiste", detail: "Blende einzelne Tasten für neue Tabs, Erweiterungen, Lesezeichen oder dein Profil aus",
              more: "„Neuer Tab“ ist die Zeile unter den Tabs. ⌘T, ein Doppelklick darunter und das Menü der Leiste öffnen weiterhin neue Tabs. Bei oberen Tabs stehen die anderen Tasten am Leistenende. Angeheftete Erweiterungen behalten ihre Taste. Lesezeichen und „Einstellungen › Erweiterungen“ bleiben im Menü erreichbar.",
              keys: ["column.newTab.hidden", "foot.extensions.hidden", "foot.bookmarks.hidden", "foot.profile.hidden"],
              words: ["toolbar", "buttons", "footer", "bottom", "hide", "new tab", "plus", "extensions", "puzzle", "bookmarks", "profile", "customise", "customize", "minimal", "clean"], kind: .wide, advanced: true, within: "buttons.shown"),
        .init(id: "sidebar.foldButton", group: "tablook", icon: "sidebar.left",
              title: "Taste für Seitenleiste", detail: "Neben den Fenstertasten. Blendet die Seitenleiste wie ⌘S aus",
              more: "⌘S oder der Zeiger am Fensterrand holt die Seitenleiste zurück. Mit der Taste hältst du sie offen. Liegt die Adressleiste über der Seite, bleibt die Taste wie in Arc links sichtbar und öffnet die Seitenleiste wieder.",
              keys: ["sidebar.foldButton"], words: ["hide sidebar", "collapse", "toggle", "fold", "traffic lights", "safari", "arc"], advanced: true, within: "window.column"),
        .init(id: "sidebar.narrowIcons", group: "tablook", icon: "rectangle.leftthird.inset.filled",
              title: "Auf Symbole reduzieren", detail: "Ziehe die Seitenleiste schmaler als die Mindestbreite, um nur Websitesymbole zu sehen",
              more: "Die Leiste behält die Bereichsfarbe und zeigt Buchstaben oder Symbole wie die Tabs. Zurück, Vorwärts und Neu laden bleiben per Tastatur erreichbar. Ziehe die Leiste breiter oder drücke ⌘S, um die Titel wieder einzublenden.",
              keys: ["sidebar.narrowIcons"], words: ["collapse", "collapsed", "compact", "narrow", "thin", "strip", "icons only", "auto"], advanced: true, within: "window.column"),
        .init(id: "sidebar.player", group: "tablook", icon: "play.circle",
              title: "Wiedergabe in anderen Tabs", detail: "Unten in der Seitenleiste kannst du pausieren, fortsetzen oder zum Tab wechseln",
              more: "Ein Tab, der im Hintergrund Ton abspielt, erscheint unten in der Seitenleiste.",
              keys: ["sidebar.player"], words: ["media", "music", "now playing", "pause", "player", "sound", "audio"], kind: .note, findOnly: true),
        .init(id: "glyph", group: "tablook", icon: "app",
              title: "Tabdarstellung", detail: "Ein Buchstabe oder das Symbol der Website",
              more: "Neben dem Titel und auf der angehefteten Kachel.",
              keys: ["glyph"], words: ["favicon", "icons", "letters"], advanced: true),
        .init(id: "tabs.highContrast", group: "tablook", icon: "bold",
              title: "Kontrastreicher Text", detail: "Tabtitel in Schwarz oder Weiß statt in hellem Grau",
              keys: ["tabs.highContrast"], words: ["contrast", "accessibility", "bold", "readable", "black", "white"]),
        .init(id: "tabs.pinCounts", group: "tablook", icon: "app.badge",
              title: "Zähler auf angehefteten Tabs", detail: "Die Zahl ungelesener Einträge erscheint auf dem Symbol des angehefteten Tabs",
              keys: ["tabs.pinCounts"], words: ["badge", "unread", "count", "messages", "notifications", "pinned", "whatsapp"], kind: .note, findOnly: true),
        .init(id: "bookmarks.bar", group: "tablook", icon: "bookmark",
              title: "Lesezeichenleiste anzeigen", detail: "Deine Lesezeichen in einer Zeile über der Seite",
              keys: ["bookmarks.bar"], words: ["favorites bar"]),
        .init(id: "bookmarks.side", group: "tablook", icon: "list.bullet.rectangle",
              title: "Lesezeichenleiste in der Seitenleiste anzeigen", detail: "In jedem Bereich oben in der Seitenleiste. Ordner klappen dort direkt auf",
              more: "Jedes Lesezeichen und jeder Ordner der Leiste erhält eine Zeile vor den angehefteten Tabs. Ein Klick klappt einen Ordner auf oder zu. Seine Einträge erscheinen eingerückt. Search merkt sich offene Ordner. In der reinen Symbolansicht öffnen sich Ordner als Menü.",
              keys: ["bookmarks.side"], words: ["favorites bar", "bookmarks toolbar", "sidebar", "column", "folders",
                                                 "inline", "tree", "expand", "nested", "fold", "outline"],
              parent: "bookmarks.bar"),
        .init(id: "bookmarks.extras", group: "tablook", icon: "bookmark",
              title: "Lesezeichenleiste", detail: "Nur Symbole oder nur in neuen Tabs anzeigen",
              kind: .wide, advanced: true),
        .init(id: "bookmarks.iconsOnly", group: "tablook", icon: "square.grid.2x2",
              title: "Nur Symbole in der Lesezeichenleiste anzeigen", detail: "Jedes Lesezeichen zeigt das Websitesymbol. Beim Zeigen erscheint der Name",
              more: "Ordner behalten ihren Namen. In der Seitenleiste stehen die Lesezeichen als Kacheln nebeneinander. Lesezeichen ohne Namen zeigen bereits nur ihr Symbol.",
              keys: ["bookmarks.iconsOnly"], words: ["favorites bar", "bookmarks toolbar", "favicons", "compact", "icon only", "names", "titles"], advanced: true, within: "bookmarks.extras"),
        .init(id: "bookmarks.newTabOnly", group: "tablook", icon: "plus.square",
              title: "Lesezeichenleiste nur auf neuen Tabs anzeigen", detail: "Wie in Chrome und Edge lässt sich die Leiste auf geöffneten Seiten ausblenden",
              more: "Sobald du einen neuen Tab ansiehst, erscheint die Leiste wieder, auch bei eingeklappter Seitenleiste.",
              keys: ["bookmarks.newTabOnly"], words: ["favorites bar", "bookmarks toolbar", "new tab", "only", "hide", "chrome", "edge"], advanced: true, within: "bookmarks.extras"),
        .init(id: "motion.light", group: "motion", icon: "leaf",
              title: "Im Stromsparmodus Energie sparen", detail: "Bei Stromsparmodus oder Hitze weniger Animationen und früherer Ruhezustand für ungenutzte Tabs",
              more: "Gilt im Stromsparmodus oder wenn der Mac heiß wird. Die Webseiten selbst bleiben unverändert.",
              keys: [Motion.lightKey], words: ["battery", "animations", "motion"], kind: .note, findOnly: true),
        .init(id: "motion.extras", group: "motion", icon: "wind",
              title: "Bewegung", detail: "Weniger Animationen, animierte Downloads oder schnellerer Bereichswechsel",
              kind: .wide, advanced: true),
        .init(id: "motion.downloads", group: "motion", icon: "arrow.down.circle",
              title: "Downloads animieren", detail: "Neue Downloads fliegen zur Downloadtaste. Ein Häkchen zeigt den Abschluss",
              more: "Die Animation beginnt an der Klickposition. Bei reduzierter Bewegung entfällt sie. „Gespeichert“ zeigt weiterhin an, wann der Download fertig ist.",
              keys: ["motion.downloads"], words: ["downloads", "animation", "arc", "fly", "checkmark", "motion"], advanced: true, within: "motion.extras"),
        .init(id: "motion.snappySpaces", group: "motion", icon: "hare",
              title: "Bereiche schneller wechseln", detail: "Schnellerer Wechsel per Klick oder Taste. Wischgesten bleiben unverändert",
              more: "Bei Klick oder Kurzbefehl wechselt der Bereich schneller und die Taste federt kurz ein wie in Arc. Trackpad-Gesten bleiben gleich. „Animationen reduzieren“ deaktiviert die Gleitbewegung weiterhin.",
              keys: [SwipeGlide.snappyKey], words: ["spaces", "spring", "snappy", "faster", "animation", "motion", "arc", "switch", "click", "shortcut"], advanced: true, within: "motion.extras"),
        .init(id: "motion.instant", group: "motion", icon: "bolt",
              title: "Animationen reduzieren", detail: "Tabs, Bereiche und Seitenleisten wechseln sofort ohne Übergang",
              more: "Gilt nur für Search, unabhängig von „Bewegung reduzieren“ in macOS. ⌘1–⌘9 markiert den gewählten Tab und zeigt sofort seine Seite.",
              keys: [Motion.instantKey], words: ["animations", "motion", "instant", "faster", "reduce motion", "transitions"], advanced: true, within: "motion.extras"),

        // Tabs
        .init(id: "tabs.newPlace", group: "newtabs", icon: "arrow.right.to.line",
              title: "Position neuer Tabs", detail: "Wo ein per Link oder ⌘T geöffneter Tab in der Leiste erscheint",
              more: "„Nach aktuellem Tab“ öffnet Links per ⌘-Klick direkt hinter der Ausgangsseite. ⌘T öffnet am Ende, sofern du diese Position nicht auch für ⌘T aktivierst. Angeheftete Tabs stehen zuerst. Links aus Gruppen bleiben in der Gruppe. Bei seitlichen Tabs setzt „Oben“ auch „Neuer Tab“ über die Tabs und unter die Gruppen.",
              keys: ["tabs.newPlace"], words: ["new tab", "order"]),
        .init(id: "tabs.privateWindow", group: "newtabs", icon: "macwindow",
              title: "Private Tabs in separatem Fenster öffnen", detail: "⇧⌘N und „In privatem Tab öffnen“ nutzen ein privates Fenster pro Profil",
              keys: ["tabs.privateWindow"], words: ["private browsing", "incognito"], within: "tabs.newPlace"),
        .init(id: "tabs.newPrivate", group: "newtabs", icon: "eye.slash.circle",
              title: "Neue Tabs sind privat", detail: "⌘T, die Plustaste und ⌘N öffnen einen privaten Tab",
              more: "Bei getrenntem Privatfenster öffnen sich neue private Tabs dort. Angeheftete und beim Start wiederhergestellte Tabs, Links aus normalen Tabs und „Neuer Tab in Gruppe“ bleiben unverändert.",
              keys: ["tabs.newPrivate"], words: ["private browsing", "incognito", "always private", "private mode"], within: "tabs.newPlace"),
        .init(id: "tabs.newEveryTime", group: "newtabs", icon: "plus.square.on.square",
              title: "Mit ⌘T immer einen weiteren Tab öffnen", detail: "Wie in Safari auch dann, wenn bereits ein leerer Tab geöffnet ist",
              more: "Ausgeschaltet nutzt ⌘T einen vorhandenen leeren Tab, damit sich keine leeren Tabs ansammeln. Sobald du dort etwas eingibst, bleibt die Eingabe in beiden Fällen erhalten und ⌘T öffnet einen weiteren Tab.",
              keys: ["tabs.newEveryTime"], words: ["cmd t", "new tab", "empty tab", "blank tab", "another tab", "safari", "reuse"], within: "tabs.newPlace"),
        .init(id: "tabs.newAfterCurrent", group: "newtabs", icon: "arrow.right.to.line.compact",
              title: "Auch mit ⌘T nach dem aktuellen Tab öffnen", detail: "Wie beim ⌘-Klick auf einen Link erscheint der neue Tab direkt nach dem aktiven Tab",
              more: "Von einem angehefteten Tab aus erscheint der neue Tab direkt hinter den angehefteten Tabs, bei geteilter Ansicht dahinter. Aus einer Gruppe heraus erscheint er am Ende, da ⌘T einen Tab ohne Gruppenzugehörigkeit öffnet.",
              keys: ["tabs.newAfterCurrent"], words: ["cmd t", "new tab", "next to", "beside", "after current", "position", "order"], within: "tabs.newPlace"),
        .init(id: "tabs.frontBeside", group: "newtabs", icon: "arrow.turn.down.right",
              title: "Neue Links neben dem aktuellen Tab öffnen", detail: "Der neue Tab erscheint direkt nach dem Tab mit dem Link",
              more: "Wie beim ⌘-Klick gilt die Klickreihenfolge, solange du zwischen der Ausgangsseite und ihren neuen Tabs wechselst. Nach einem Wechsel zu einem anderen Tab beginnt die Reihenfolge direkt hinter der Seite neu.",
              keys: ["tabs.frontBeside"], words: ["target blank", "new tab", "order", "next to", "opener", "link"], kind: .note, findOnly: true),
        .init(id: "tabs.newAfterLast", group: "closing", icon: "plus.rectangle.on.rectangle",
              title: "Beim Schließen des letzten Tabs neuen Tab öffnen", detail: "Sonst wechselst du zu einem angehefteten Tab",
              keys: ["tabs.newAfterLast"], words: ["last tab"], kind: .note, findOnly: true),
        .init(id: "tabs.closeShortcut", group: "closing", icon: "xmark.rectangle",
              title: "Funktion von ⌘W", detail: "Standardmäßig werden Seiten in Tabgruppen entladen. Ihre Einträge bleiben erhalten",
              kind: .wide, advanced: true),
        .init(id: "tabs.closeGroupedTabs", group: "closing", icon: "xmark.rectangle",
              title: "Tabgruppen mit einmal ⌘W schließen", detail: "Sonst entlädt ⌘W die Seite und behält den Tab in der Gruppe",
              more: "Wähle per Rechtsklick auf einen gruppierten Tab „Ablegen“, um seine Zeile zu behalten. ⇧⌘T öffnet einen geschlossenen Tab erneut.",
              keys: ["tabs.closeGroupedTabs"], words: ["cmd w", "tab groups", "close tab", "put away", "gray", "grey"],
              advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.keepWindow", group: "closing", icon: "macwindow",
              title: "Fenster nach dem letzten Tab offen lassen", detail: "⌘W lässt den letzten leeren Tab offen. ⇧⌘W schließt das Fenster",
              more: "Wie in Arc bleibt nach der letzten Seite ein leerer Tab zurück. Ein weiteres ⌘W hat keine Wirkung. So schließt du das Fenster nicht versehentlich.",
              keys: ["tabs.keepWindow"], words: ["last tab", "close window", "keep window", "cmd w"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeWindowWithPage", group: "closing", icon: "xmark.rectangle",
              title: "Fenster mit der letzten Seite schließen", detail: "Bei nur einer Seite schließt ⌘W das Fenster, ohne einen leeren Tab zu hinterlassen",
              more: "Wie in Safari und Chrome gilt das nur für den einzigen Tab im Fenster. Bei weiteren angehefteten Tabs oder Gruppen ändert sich nichts. ⇧⌘T öffnet Fenster und Seite erneut. Diese Option und „Fenster nach dem letzten Tab offen lassen“ schließen sich gegenseitig aus.",
              keys: ["tabs.closeWindowWithPage"], words: ["last tab", "close window", "cmd w", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeUnderField", group: "closing", icon: "xmark.square",
              title: "Mit ⌘W den Tab unter dem Adressfeld schließen", detail: "Sonst schließt sich zuerst das Adressfeld",
              more: "Gilt wie in Safari und Chrome für das mit ⌘L oder ⌘K über der Seite geöffnete Feld. Das schwebende Feld von ⌘T wird weiterhin nur ausgeblendet. Esc schließt immer zuerst das Feld.",
              keys: ["tabs.closeUnderField"], words: ["cmd w", "cmd l", "address field", "close tab", "safari", "chrome"], advanced: true, within: "tabs.closeShortcut"),
        .init(id: "tabs.closeGoesBack", group: "closing", icon: "arrow.uturn.backward",
              title: "Nach dem Schließen zum vorherigen Tab wechseln", detail: "Sonst wechselst du zum benachbarten Tab",
              more: "Wie ⌃Tab führt dich das zum zuletzt besuchten Tab dieses Bereichs. In geteilter Ansicht hat die andere Hälfte Vorrang.",
              keys: ["tabs.closeGoesBack"], words: ["close", "previous tab", "recent"]),
        .init(id: "tabs.swipeBackCloses", group: "closing", icon: "xmark.circle",
              title: "Mit Zurück-Geste per Link geöffnete Tabs schließen", detail: "Wie in Safari und Arc zurück zum zuvor aktiven Tab",
              more: "Öffnet ein Link einen neuen Tab ohne vorherige Seite, zeigt das Zurückwischen ein Kreuz, schließt den Tab und wechselt zum vorherigen Tab. Im Tab weiter besuchte Seiten durchläufst du zunächst normal rückwärts. Die Zurücktaste der Maus schließt den Tab nicht.",
              keys: ["tabs.swipeBackCloses"], words: ["swipe", "back", "close", "target blank", "new tab", "opener", "gesture", "link"], kind: .note, findOnly: true),
        .init(id: "home.grid", group: "newtabs", icon: "square.grid.4x3.fill",
              title: "Startseiten-Lesezeichen in neuen Tabs anzeigen", detail: "Websites aus deinem Lesezeichenordner „Home“ unter dem Adressfeld",
              more: "Lege unter „Lesezeichen“ einen Ordner namens „Home“ an und füge Websites hinzu. Ein leerer Tab zeigt bis zu 16 davon als beschriftete Kacheln in deiner Reihenfolge.",
              keys: ["home.grid"], words: ["home", "home page", "start page", "new tab", "speed dial", "favorites"], kind: .note, findOnly: true),
        .init(id: "home.tiles", group: "newtabs", icon: "square.grid.3x2",
              title: "Deine Websites in neuen Tabs", detail: "Unter dem Adressfeld kannst du Website-Kürzel hinzufügen, bearbeiten und verschieben",
              more: "Über + oder das Kontextmenü eines Tabs kannst du bis zu zwölf Websites hinzufügen. Verschiebe sie durch Ziehen oder mit ⌘ und den Pfeiltasten. Die Einträge liegen im Lesezeichenordner „Startseite“ des Profils. Private Tabs zeigen die Liste nur an.",
              keys: ["home.tiles"], words: ["shortcuts", "tiles", "speed dial", "top sites", "most visited", "favorites", "new tab", "start page", "home"]),
        .init(id: "tabs.undoReopens", group: "closing", icon: "arrow.uturn.backward.circle",
              title: "Mit ⌘Z geschlossenen Tab wieder öffnen", detail: "Direkt nach dem Schließen wie mit ⇧⌘T. Auch gerade verschobene Tabs kehren aus Ordnern oder Gruppen zurück",
              more: "Das geht nur direkt nach dem Schließen oder Verschieben. Nach einer Eingabe oder einem anderen Klick funktioniert ⌘Z wieder wie gewohnt. Dokumente und Zeichenflächen behalten ihr eigenes ⌘Z. Gemeinsam verschobene Tabs kehren zusammen zurück.",
              keys: ["tabs.undoReopens"], words: ["undo", "reopen", "closed tab", "cmd z", "restore", "move", "folder", "group"], kind: .note, findOnly: true),
        .init(id: "tabs.switcher", group: "closing", icon: "arrow.left.arrow.right.square",
              title: "Tabwechsel mit ⌃Tab", detail: "Ziel bei kurzem ⌃Tab und Einbeziehung angehefteter Tabs",
              kind: .wide, advanced: true),
        .init(id: "tabs.switcherBehindFirst", group: "closing", icon: "rectangle.stack",
              title: "Mit ⌃Tab zum im Hintergrund geöffneten Link", detail: "Sonst kehrst du mit kurzem ⌃Tab zum vorherigen Tab zurück",
              more: "Links per ⌘-Klick, mittlerer Maustaste oder „Link in neuem Tab öffnen“ erscheinen im ⌃Tab-Wechsler gleich hinter der Ausgangsseite, der neueste zuerst. Sonst stehen sie hinter dem zuvor aktiven Tab.",
              keys: ["tabs.switcherBehindFirst"], words: ["ctrl tab", "switcher", "background", "recent", "new tab"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.switcherLeavesOutPins", group: "closing", icon: "pin.slash",
              title: "Angeheftete Tabs bei ⌃Tab überspringen", detail: "Sonst erscheinen angeheftete Tabs neben den übrigen Tabs",
              more: "Angeheftete Tabs behalten ihren Platz und fehlen in der Übersicht von ⌃Tab. Ausgeschaltet zeigt der Tabwechsler auch aktive und nicht ruhende angeheftete Tabs.",
              keys: ["tabs.switcherLeavesOutPins"], words: ["ctrl tab", "switcher", "pins", "pinned", "exclude"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.keysLeaveOutPins", group: "closing", icon: "pin.slash",
              title: "Angeheftete Tabs bei Tabwechsel und ⌘1–9 mitzählen", detail: "Alle angehefteten Tabs, nur angeheftete Kacheln oder keine mitzählen",
              more: "Normale Tabs zählen immer mit. „Nur angeheftete Kacheln“ zählt zuerst die Kacheln und überspringt angeheftete Zeilen innerhalb und außerhalb von Ordnern.",
              keys: [TabKeyPins.key, TabKeyPins.legacyKey], words: ["next tab", "previous tab", "cmd 1", "numbers", "pins", "pinned", "rows", "squares", "exclude", "skip"], advanced: true, within: "tabs.switcher"),
        .init(id: "tabs.lazy", group: "newtabs", icon: "hourglass",
              title: "Hintergrundtabs erst beim Wechsel laden", detail: "Ein im Hintergrund geöffneter Link lädt erst, wenn du zum Tab wechselst",
              more: "Gilt für ⌘-Klick, die mittlere Maustaste und mehrere Links aus einer anderen App. ⇧⌘-Klick öffnet den Link weiterhin sofort im Vordergrund.",
              keys: ["tabs.lazy"], words: ["lazy", "background"], advanced: true),
        .init(id: "tabs.popupWindows", group: "newtabs", icon: "macwindow.on.rectangle",
              title: "Pop-ups mit fester Größe in kleinen Fenstern öffnen", detail: "Websites können ein kleines Fenster anstelle eines Tabs öffnen",
              more: "Wie in Safari erhalten Anrufe, Anmeldungen und Chats auf Wunsch ein Fenster in der angeforderten Größe. Der Pop-up-Blocker bleibt aktiv.",
              keys: ["tabs.popupWindows"], words: ["popup", "pop-up", "window"], kind: .note, findOnly: true),
        .init(id: "tabs.sleep", group: "memory", icon: "moon.zzz",
              title: "Ungenutzte Tabs in den Ruhezustand versetzen", detail: "Ein ruhender Tab gibt Speicher frei und öffnet die Seite wieder an derselben Stelle",
              more: "Angeheftete Tabs des aktuellen Bereichs sowie Tabs mit Ton, Anrufen oder Eingaben bleiben aktiv. Über die Website-Karte kannst du eine Website dauerhaft aktiv halten.",
              keys: ["tabs.sleep", SleepPace.key], words: ["memory", "discard", "suspend", "ram"], kind: .wide),
        .init(id: "tabs.sleep.selfSaving", group: "memory", icon: "doc.text",
              title: "Seiten mit automatischem Speichern ebenfalls pausieren",
              detail: "Docs, Sheets und Slides dürfen auch nach Eingaben ruhen",
              more: "Sonst halten Eingaben den Tab aktiv. Bei „Tab in den Ruhezustand versetzen“ fragt Search in beiden Fällen vorher nach.",
              keys: ["tabs.sleep.selfSaving"], words: ["google docs", "sheets", "slides", "autosave", "typed", "sleep", "awake"],
              within: "tabs.sleep"),
        .init(id: "tabs.marks", group: "tabbar", icon: "number",
              title: "Tabtitel und Anzeigen", detail: "Ruhende Tabs, Tastenkürzel, Speicherbedarf, kurze Titel und GitHub-Pull-Requests",
              kind: .wide, advanced: true),
        .init(id: "tabs.sleep.dim", group: "memory", icon: "moon",
              title: "Ruhende Tabs abdunkeln", detail: "Titel und Symbol ruhender Tabs sind bis zum nächsten Aufruf abgedunkelt",
              keys: ["tabs.sleep.dim"], words: ["sleep", "dim", "fade", "inactive", "suspend"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.sleep.dimWaitingPins", group: "memory", icon: "pin.slash",
              title: "Seit dem Start ungeöffnete Pins abdunkeln", detail: "Angeheftete Tabs ohne geladene Seite bleiben bis zum Öffnen abgedunkelt",
              more: "Angeheftete Kacheln werden automatisch abgedunkelt, angeheftete Zeilen nur mit „Ruhende Tabs abdunkeln“. Nach dem Öffnen bleiben angeheftete Tabs aktiv. Ausgeschaltet sehen seit dem Start ungeöffnete Tabs aus wie die übrigen.",
              keys: ["tabs.sleep.dimWaitingPins"], words: ["pins", "pinned", "dim", "fade", "launch", "loaded", "unloaded", "sleep"],
              advanced: true, within: "tabs.marks"),
        .init(id: "pins.colours", group: "memory", icon: "paintpalette",
              title: "Angeheftete Kacheln farbig anzeigen", detail: "Ruhende Kacheln bleiben hell. Die aktive Kachel erhält einen Rahmen in ihren Symbolfarben",
              more: "Wie in Arc ist die aktive Kachel im hellen Fenster weiß, im dunklen dunkelgrau. Der Rahmen übernimmt die Farben des Symbols an ihrer jeweiligen Position. Ein schwarzes Logo ergibt Schwarz, ein Logo auf weißem Grund Hellgrau. Buchstaben und interne Seiten erhalten Grau. Gilt nur für die Kacheln oben in der Seitenleiste.",
              keys: ["pins.colours"],
              words: ["arc", "pins", "pinned", "squares", "favorites", "favourites", "ring", "border", "outline", "colour", "color", "dim", "fade", "faded", "grey", "gray", "sleeping", "favicon"],
              advanced: true, within: "tabs.marks"),
        .init(id: "tabs.memory", group: "memory", icon: "memorychip",
              title: "Speicherbedarf beim Zeigen auf Tabs anzeigen", detail: "Zeigt den Speicherbedarf des WebKit-Prozesses der Seite anstelle des Tabtitels",
              more: "Zeige eine Sekunde auf einen Tab in der Seitenleiste, der oberen Leiste oder der geteilten Ansicht. Teilen sich Seiten einen Prozess, können mehrere Tabs denselben Wert anzeigen. Ruhende und leere Tabs behalten ihren Titel.",
              keys: ["tabs.memory"], words: ["ram", "process", "memory usage", "hover"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.close.after", group: "memory", icon: "timer",
              title: "Länger ungenutzte Tabs schließen", detail: "Angeheftete, benannte und gruppierte Tabs bleiben offen. ⇧⌘T öffnet einen geschlossenen Tab erneut",
              more: "Die Zeit zählt ab dem letzten Verlassen des Tabs, auch wenn Search beendet ist. Private Tabs sowie Tabs mit Ton, Anrufen oder Eingaben bleiben erhalten.",
              keys: ["tabs.close.after"], words: ["auto close", "archive", "clean up"]),
        .init(id: "tabs.shortcuts", group: "tabbar", icon: "command",
              title: "Bei gedrückter ⌘-Taste Tabnummern zeigen", detail: "Zeigt die Zuordnung für ⌘1–9. Bei einzelnen Bereichstasten nummeriert ⌃ die Bereiche",
              keys: ["tabs.shortcuts"], words: ["numbers", "shortcut", "space numbers", "control"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.pullRequestStatus", group: "tabbar", icon: "arrow.triangle.branch",
              title: "GitHub-Pull-Request-Status auf Tabs anzeigen", detail: "Ein Symbol am Titel kennzeichnet offene, als Entwurf markierte, zusammengeführte oder geschlossene Pull-Requests",
              more: "Search liest den Status aus der Kopfzeile des Pull Requests auf github.com. Sind Pull Request oder Status nicht erkennbar, erscheint kein Symbol.",
              keys: ["tabs.pullRequestStatus"], words: ["github", "PR", "merged", "draft", "closed"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.address", group: "tabbar", icon: "lock",
              title: "Adresse im aktuellen Tab anzeigen", detail: "Beim Zeigen auf den Tab erscheint der Titel wieder anstelle der Website",
              more: "Verwechslungsfähige Namen aus anderen Schriftsystemen erscheinen in ihrer tatsächlichen Schreibweise. HTTP wird als „Nicht sicher“ gekennzeichnet. Beides bleibt im aktiven Tab auch bei ausgeschalteter Option sichtbar.",
              keys: ["tabs.address"], words: ["url", "domain", "security", "address bar"]),
        .init(id: "tabs.click", group: "tabbar", icon: "cursorarrow.click",
              title: "Klicks auf und neben Tabs", detail: "Tabtitel behalten, per Doppelklick ändern oder neben den Tabs zoomen",
              kind: .wide, advanced: true),
        .init(id: "tabs.clickKeepsName", group: "tabbar", icon: "character.textbox",
              title: "Beim Klick auf den aktuellen Tab Titel beibehalten", detail: "Die Adresse bearbeitest du oben in der Adressleiste oder mit ⌘L",
              more: "Bei „Einstellungen › Erscheinungsbild › Fenster › Adressleiste immer anzeigen“ bleibt der Titel beim Klick auf den aktiven Tab erhalten. So bleiben die Tabnamen sichtbar. Per Rechtsklick kannst du den Tab umbenennen oder über „Website-Informationen …“ die Website-Karte öffnen.",
              keys: ["tabs.clickKeepsName"],
              words: ["click", "tab name", "title", "keep name", "address bar", "edit address", "url", "sidebar", "rename", "arc"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.clickRenames", group: "tabbar", icon: "pencil",
              title: "Mit Doppelklick umbenennen", detail: "Ein Klick auf den aktiven Tab ermöglicht das Umbenennen",
              more: "Ein Klick auf den aktiven Tab öffnet den Namen zum Bearbeiten wie „Umbenennen“ im Kontextmenü. Die Adresse änderst du mit ⌘L.",
              keys: ["tabs.clickRenames"],
              words: ["rename", "name", "title", "double click", "click", "tab name"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.doubleClickTitleBar", group: "tabbar", icon: "macwindow",
              title: "Doppelklick neben Tabs wie in der Titelleiste", detail: "Je nach macOS-Einstellung zoomen, minimieren oder nichts tun",
              more: "Ein Doppelklick neben den Tabs oder unten in der Seitenleiste folgt der Titelleisteneinstellung unter „Systemeinstellungen › Schreibtisch & Dock“. Je nach Wahl zoomt oder minimiert das Fenster oder bleibt unverändert. Sonst öffnet sich wie in Safari ein neuer Tab. Direkt ober- und unterhalb der Tableiste gilt immer die Titelleistenfunktion.",
              keys: ["tabs.doubleClickTitleBar"],
              words: ["double click", "double-click", "title bar", "titlebar", "zoom", "maximise", "maximize", "minimise", "minimize", "empty space", "new tab", "tab bar"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.clearKeepsFront", group: "tabbar", icon: "trash.slash",
              title: "Beim Aufräumen aktuellen Tab behalten", detail: "Beim ersten Klick bleiben der aktive Tab und deine Auswahl erhalten",
              more: "„Aufräumen“ über den Tabs behält den aktuellen Tab, beide Hälften einer geteilten Ansicht und per ⌘- oder ⇧-Klick ausgewählte Tabs. Ein zweiter Klick schließt die übrigen nicht angehefteten Tabs. ⇧⌘T stellt die zuletzt zusammen geschlossenen Tabs wieder her.",
              keys: ["tabs.clearKeepsFront"], words: ["clear", "close tabs", "keep active tab", "arc", "zen", "loose tabs"], advanced: true, within: "tabs.click"),
        .init(id: "tabs.tidy", group: "tabbar", icon: "sparkles",
              title: "Tabtitel kürzen", detail: "Apple Intelligence kürzt lange Seitentitel auf das Wesentliche",
              more: "Das integrierte macOS-Modell arbeitet auf diesem Mac. Keine Seitendaten verlassen ihn dafür. Selbst vergebene Namen bleiben erhalten. Ändert sich der Seitentitel, erscheint er wieder, bis auch der neue Titel gekürzt ist.",
              keys: ["tabs.tidy"], words: ["apple intelligence", "ai", "title", "short", "clean", "tidy", "arc"], advanced: true, within: "tabs.marks"),
        .init(id: "tabs.mirror", group: "tabwindows", icon: "rectangle.on.rectangle",
              title: "Gleiche Tabs in allen Fenstern", detail: "Jedes Fenster zeigt dieselben offenen Tabs eines Bereichs",
              more: "Öffnen, Schließen, Verschieben, Gruppieren und Umbenennen gelten in allen Fenstern. Jedes Fenster lädt seine eigene Ansicht. So kann derselbe Tab in zwei Fenstern offen sein. Private Tabs bleiben in ihrem Fenster. Schließt du ein Fenster, bleiben seine Tabs in den anderen erhalten.",
              keys: ["tabs.mirror"], words: ["mirror", "arc", "sync tabs", "shared tabs", "every window", "all windows", "same tabs", "windows"], advanced: true),
        .init(id: "tabs.livePages", group: "tabwindows", icon: "macwindow.and.cursorarrow",
              title: "Seite ins aktive Fenster verschieben", detail: "Wie in Arc gibt es pro Tab nur eine aktive Seite für alle Fenster",
              more: "Wählst du den Tab in einem anderen Fenster, wandert seine Seite ohne Neuladen dorthin. Eingaben, Scrollposition, Video, Anruf und Vorschau bleiben erhalten. Das vorige Fenster zeigt „In anderem Fenster geöffnet“ und „Hierher holen“. Beim Schließen wandert die Seite in ein anderes Fenster desselben Bereichs. Das gilt auch für angeheftete Tabs. Private angeheftete Tabs bleiben in ihrem Fenster.",
              keys: ["tabs.livePages"], words: ["arc", "live", "move page", "reload", "load again", "same page", "one page", "every window", "windows", "bring here", "call", "pin", "pinned"],
              parent: "tabs.mirror", advanced: true, within: "tabs.mirror"),

        // Browsing
        .init(id: "search.engine", group: "search", icon: "magnifyingglass",
              title: "Suchmaschine", detail: "Hier sucht Search nach Eingaben, die keine Adresse sind",
              keys: ["search.engine", "search.custom", "search.customSuggest"],
              words: ["google", "duckduckgo", "engine", "kagi", "bing", "suggestions"]),
        .init(id: "search.shift", group: "search", icon: "shift",
              title: "Mit ⇧↩ suchen über", detail: "Ohne Auswahl hat ⇧↩ dieselbe Funktion wie die Eingabetaste",
              more: "Die Eingabetaste nutzt die Standardsuchmaschine. Mit ⇧↩ übergibst du deine Eingabe unverändert an diese zweite Suchmaschine.",
              keys: ["search.shift", "search.shiftCustom"], words: ["shift enter", "second engine", "alternate", "google", "perplexity"], advanced: true),
        .init(id: "search.suggest", group: "search", icon: "text.magnifyingglass",
              title: "Suchvorschläge der Suchmaschine", detail: "Deine Suchmaschine erhält deine Eingaben und schlägt Suchbegriffe vor",
              more: "Vorschläge erscheinen unter dem Adressfeld. Für eine eigene Suchmaschine kannst du unter „Suchmaschine“ eine Vorschlagsadresse eintragen. Private Tabs und eingegebene Adressen sind ausgenommen.",
              keys: ["search.suggest"], words: ["autocomplete", "suggest"]),
        .init(id: "field.top", group: "search", icon: "return",
              title: "Mit Eingabetaste ersten Vorschlag übernehmen", detail: "Die Eingabetaste öffnet direkt den ersten Treffer",
              more: "Wie in Arc ist beim Tippen der erste Vorschlag bereits ausgewählt. Mit ↑ hebst du die Auswahl auf und suchst per Eingabetaste nach deinem Text. Eine vollständig eingegebene Adresse öffnet weiterhin direkt die Seite.",
              keys: ["field.top"], words: ["arc", "enter", "return", "first suggestion", "top hit", "autocomplete", "arrow keys", "command bar"], advanced: true),
        .init(id: "search.keywords", group: "search", icon: "character.cursor.ibeam",
              title: "Website-Kürzel", detail: "Ein Kürzel vor dem Suchbegriff durchsucht die zugehörige Website, etwa „yt Katzen“",
              keys: ["search.keywords"], words: ["keyword", "bang"]),
        .init(id: "links.little", group: "links", icon: "rectangle.on.rectangle",
              title: "Links aus anderen Apps öffnen in", detail: "In einer Vorschau oder in einem Tab in Search",
              more: "Esc schließt das kleine Fenster. „In Search öffnen“ (⌘O) übernimmt die Seite als Tab im aktuellen Bereich. Bereichsregeln, Bereichsauswahl und die Wiederverwendung offener Tabs gelten weiterhin.",
              keys: [Preferences.littleKey], words: ["little arc", "mini window", "external links", "browser tab", "last-used space"]),
        .init(id: "links.little.tabs", group: "links", icon: "arrow.right.square",
              title: "Zum bereits geöffneten Tab wechseln", detail: "Ein Link aus einer anderen App wechselt zum bereits geöffneten Tab",
              keys: ["links.little.tabs"], words: ["switch to tab", "already open", "duplicate", "existing tab"], within: "links.little"),
        .init(id: "reader.follows", group: "reading", icon: "circle.righthalf.filled",
              title: "Lesemodus an Erscheinungsbild anpassen", detail: "Im dunklen Fenster erscheint der Artikel mit heller Schrift auf dunklem Hintergrund",
              more: "Mit dem kleinen Schalter in der Ecke wählst du Hell, Dunkel oder die Fensterdarstellung. Deine Wahl gilt auch für den nächsten Artikel.",
              keys: ["reader.follows"], words: ["reader", "dark"], kind: .note, findOnly: true),
        .init(id: "float.style", group: "video", icon: "pip",
              title: "Schwebendes Video", detail: "Eigenes Fenster von Search oder Bild-in-Bild von macOS",
              more: "Das schwebende Fenster von Search übernimmt das Video automatisch und hält seine Seite aktiv. Bild-in-Bild verwendet wie Safari die Bedienelemente von macOS.",
              keys: ["float.style"], words: ["pip", "picture in picture", "mini player"]),
        .init(id: "float.own", group: "video", icon: "pip.exit",
              title: "Video automatisch ausblenden und separat zeigen", detail: "Ein laufendes Video erscheint separat, sobald du den Tab oder Search verlässt",
              more: "Bei deiner Rückkehr erscheint das Video wieder im Tab. Bleibt sein Fenster auf einem anderen Bildschirm sichtbar, bleibt es dort. ⇧⌘P öffnet das schwebende Video auch manuell. Für Google Meet gibt es den eigenen Schalter „Eigenes Minifenster von Google Meet“.",
              keys: ["float.leave", "float.away"], words: ["pip", "picture in picture", "switch apps"], kind: .wide),
        .init(id: "float.minimize", group: "video", icon: "minus.circle",
              title: "Schwebendes Video minimieren", detail: "Mit derselben Taste verkleinerst du das Video und stellst es wieder her",
              keys: ["float.minimize"], words: ["minimize", "pip", "collapse", "small"], kind: .note, findOnly: true),
        .init(id: "meet.pip", group: "video", icon: "person.2.crop.square.stack",
              title: "Eigenes Minifenster von Google Meet", detail: "Beim Verlassen des Tabs folgt dir der Meet-Anruf samt Bedienelementen in einem kleinen Fenster",
              more: "Wie in Chrome erscheinen die Teilnehmenden und die Meet-Tasten für Mikrofon, Kamera und Verlassen in einer Ecke über allen Apps. Bei der Rückkehr zum Anruf oder über die Zurück-Taste von Meet schließt sich das Fenster. Für diese Funktion gibt sich Search gegenüber Meet als Chrome aus.",
              keys: ["meet.pip"], words: ["google meet", "meet", "picture in picture", "pip", "mini window", "call", "video call", "document picture-in-picture"], kind: .note, findOnly: true),
        .init(id: "media.click", group: "video", icon: "play.slash",
              title: "Automatische Wiedergabe", detail: "Ob Videos automatisch und mit Ton starten",
              more: "Wie in Safari starten bei „Medien mit Ton stoppen“ stummgeschaltete Videos sofort. Ton erfordert einen Klick oder eine Freigabe auf der Website-Karte. „Alle erlauben“ erlaubt überall den Start mit Ton. „Nie“ verlangt immer einen Klick.",
              keys: [Preferences.waitsKey, Preferences.soundKey],
              words: ["autoplay", "auto-play", "videos wait for a click", "sound", "allow all", "never auto-play", "stop media with sound"]),
        .init(id: "video.keys", group: "video", icon: "space",
              title: "Videos mit Leertaste und Pfeiltasten steuern", detail: "Nach einem Klick auf das Video steuerst du die Wiedergabe mit der Leertaste. ← und → springen fünf Sekunden",
              more: "Gilt für Videos mit den Bedienelementen des Browsers. Eigene Videoplayer wie der von YouTube behalten ihre Tastenkürzel.",
              keys: ["video.keys"], words: ["space bar", "spacebar", "arrow keys", "seek", "pause", "play", "keyboard", "video"], kind: .note, findOnly: true),
        .init(id: "fullscreen.extras", group: "video", icon: "arrow.up.left.and.arrow.down.right",
              title: "Vollbild", detail: "Mit zweimal Esc beenden und das Fenster auf einem eigenen Schreibtisch weiterverwenden",
              kind: .wide, advanced: true),
        .init(id: "fullscreen.escapeTwice", group: "video", icon: "escape",
              title: "Vollbild mit zweimal Esc beenden", detail: "Beim ersten Drücken erscheint wie in Arc ein Hinweis",
              keys: ["fullscreen.escapeTwice"], words: ["escape", "full screen"], advanced: true, within: "fullscreen.extras"),
        .init(id: "fullscreen.keepsWindow", group: "video", icon: "macwindow",
              title: "Fenster im Vollbild weiterverwenden", detail: "Die Tabs bleiben auf ihrem Schreibtisch erreichbar, während das Video auf einem anderen läuft",
              keys: ["fullscreen.keepsWindow"], words: ["full screen", "desktop", "space", "video"], advanced: true, within: "fullscreen.extras"),
        .init(id: "translate.target", group: "pages", icon: "translate",
              title: "Zielsprache für Übersetzungen", detail: "Die Seiten werden auf diesem Mac übersetzt",
              keys: ["translate.target"], words: ["translate", "language"]),
        .init(id: "pageZoom", group: "pages", icon: "plus.magnifyingglass",
              title: "Seitenzoom", detail: "Startwert für alle Websites. Search merkt sich ⌘+ und ⌘− für jede Website einzeln",
              keys: ["pageZoom"], words: ["zoom", "size", "scale"]),
        .init(id: "pages.capture", group: "pages", icon: "camera.viewfinder",
              title: "Seiten aufnehmen", detail: "„Aufnehmen …“ im Menü „Darstellung“ kopiert einen Ausschnitt, ein Element oder die ganze Seite",
              more: "Ziehe einen Bereich auf, klicke auf ein Element oder wähle „Ganze Seite“. Esc bricht ab. Die Aufnahme landet in der Zwischenablage und als PNG im Downloadordner. Bei „Aufnahmen nur in die Zwischenablage kopieren“ entfällt die Datei. Die Aufnahme bleibt lokal.",
              keys: ["pages.capture"], words: ["screenshot", "capture", "snapshot", "picture", "png", "arc"], kind: .note, findOnly: true),
        .init(id: "pages.extras", group: "pages", icon: "camera.viewfinder",
              title: "Aufnahmen, Elemente ausblenden und Seitenskripte", detail: "Aufnahmen nur kopieren, ausgeblendete Elemente verschieben oder skalieren und eigene Skripte ausführen",
              kind: .wide, advanced: true),
        .init(id: "pages.capture.copyOnly", group: "pages", icon: "doc.on.clipboard",
              title: "Aufnahmen nur in die Zwischenablage kopieren", detail: "Die Aufnahme landet nur in der Zwischenablage. In „Downloads“ wird keine Datei gespeichert",
              keys: ["pages.capture.copyOnly"], words: ["screenshot", "capture", "clipboard", "copy", "png", "downloads", "save"], advanced: true, within: "pages.extras"),
        .init(id: "hiding.shapes", group: "pages", icon: "arrow.up.and.down.and.arrow.left.and.right",
              title: "Elemente verschieben und skalieren", detail: "Ziehe das umrandete Element zum Verschieben oder den rechten bzw. unteren Rand zum Skalieren",
              more: "Änderungen werden für die Website gespeichert. Unter „Ausgeblendete Elemente“ kannst du sie wie ausgeblendete Elemente zurücksetzen. ⌘Z nimmt die letzte Änderung zurück. Ein einfacher Klick blendet weiterhin aus.",
              keys: ["hiding.shapes"], words: ["hide elements", "move", "resize", "drag", "size", "position", "zap", "arc", "boost"], advanced: true, within: "pages.extras"),
        .init(id: "sites.scripts", group: "pages", icon: "chevron.left.forwardslash.chevron.right",
              title: "Eigene Seitenskripte ausführen", detail: "JavaScript-Dateien in deinem Ordner „Scripts“ legen selbst fest, auf welchen Seiten sie laufen",
              more: "Standardmäßig aus. Lege .js-Dateien mit einer @match-Kopfzeile unter Application Support/Search Deutsch/Scripts ab. In privaten Tabs und auf internen Seiten von Search laufen diese Skripte nie.",
              keys: ["sites.scripts"], words: ["userscript", "user script", "user scripts", "greasemonkey", "tampermonkey", "violentmonkey", "javascript", "js", "script", "scripts", "match", "inject", "custom script"], kind: .wide, advanced: true, within: "pages.extras"),
        .init(id: "sites.styles", group: "pages", icon: "paintbrush",
              title: "Eigenes Design für eine Website", detail: "Eigene Gestaltungsregeln unter „Darstellung › Websitestil bearbeiten …“",
              more: "Wie bei Arc Boosts gelten Änderungen beim Tippen sofort für alle Seiten der Website. Nur CSS ist möglich. Der Stileditor führt keinen Skriptcode aus. Ausgeschaltet bleiben die Stile gespeichert, wirken aber nicht.",
              keys: ["sites.styles"], words: ["boost", "boosts", "css", "style", "stylesheet", "customize", "custom css", "arc", "theme"], findOnly: true),
        .init(id: "pages.120", group: "pages", icon: "speedometer",
              title: "Seiten mit 120 Hz", detail: "Flüssigeres Scrollen auf geeigneten Displays. Die Beschränkung auf Netzbetrieb schont den Akku",
              more: "Animationen und Scrollen auf Webseiten mit bis zu 120 Bildern pro Sekunde. Safari verwendet hier 60.",
              keys: ["pages.120.mode", "pages.120"], words: ["promotion", "frame rate", "fps", "smooth", "120"], advanced: true),

        // Spaces & Pins
        .init(id: "arc.setup", group: "arc", icon: "wand.and.stars",
              title: "Wie Arc einrichten", detail: "Tabs links, Bereiche, angeheftete Zeilen und Arc-Funktionen wie das Schließen von Tabs nach 12 Stunden",
              more: "Aktiviert außerdem neue Tabs im schwebenden Feld, automatisch schwebende Videos, Schließen per Zurückwischen bei per Link geöffneten Tabs und Linkvorschau per ⇧-Klick. Bereits aktive Optionen bleiben unverändert. „Widerrufen“ stellt deine vorherige Auswahl wieder her.",
              words: ["arc", "the browser company", "auto archive", "archive", "peek", "picture in picture", "swipe back"]),
        .init(id: "arc.import", group: "arc", icon: "square.and.arrow.down",
              title: "Bereiche und angeheftete Tabs aus Arc übernehmen", detail: "Bereiche, angeheftete Tabs und Ordner aus Arc auf diesem Mac",
              words: ["arc", "import"]),
        .init(id: "spaces", group: "spaces", icon: "square.stack.3d.up",
              title: "Bereiche", detail: "Getrennte Sammlungen von Tabs, zwischen denen du mit ⌃1–⌃9 oder einer Wischgeste wechselst",
              more: "Jeder Bereich kann Anmeldungen mit anderen teilen oder unabhängig beginnen. Das lässt sich später im Bereichsmenü ändern. Aktivierte Kurzbefehle von Mission Control für ⌃1 bis ⌃9 haben Vorrang.",
              keys: ["spaces"], words: ["workspaces", "profiles", "reorder", "order", "arrange"]),
        .init(id: "spaces.extras", group: "spaces", icon: "rectangle.3.group",
              title: "Weitere Bereichsoptionen", detail: "⌘1–⌘9, eine Taste pro Bereich, Rückfrage bei Links und derselbe Tab in mehreren Bereichen",
              kind: .wide, advanced: true),
        .init(id: "spaces.commandNumbers", group: "spaces", icon: "command",
              title: "Mit ⌘1 bis ⌘9 den Bereich wechseln", detail: "Zum Wechseln der Tabs verwendest du dann wie in Arc ⌃1–⌃9",
              more: "Die beiden Tastengruppen tauschen ihre Funktion. Eigene Bereichskürzel unter „Tastatur und Maus › Kurzbefehle“ bleiben erhalten. Aktivierte Kurzbefehle von Mission Control für ⌃1 bis ⌃9 haben Vorrang.",
              keys: [Preferences.spacesOnCommandKey],
              words: ["arc", "cmd", "command", "control", "ctrl", "spaces", "numbers", "digits", "shortcut", "keys", "⌘1", "⌃1", "switch spaces", "swap"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.buttons", group: "spaces", icon: "square.grid.3x1.below.line.grid.1x2",
              title: "Eine Taste pro Bereich", detail: "Jeder Bereich ist neben den Lesezeichen mit einem Klick erreichbar",
              more: "Die Tasten ersetzen das einzelne Bereichssymbol mit Menü. Ein Klick auf den aktuellen Bereich öffnet dessen Menü. Das Plus am Ende erstellt einen neuen Bereich und lässt sich unten abschalten. Am Fuß der Seitenleiste sind die Tasten zentriert.",
              keys: [Preferences.spaceButtonsKey],
              words: ["arc", "spaces", "buttons", "icons", "switcher", "dot", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.dots", group: "spaces", icon: "circle.grid.2x1",
              title: "Andere Bereiche als Punkte anzeigen", detail: "Der aktuelle Bereich behält sein Symbol",
              more: "Die anderen Bereiche erscheinen in derselben Reihenfolge als kleine Punkte in ihrer Farbe, ohne eigene Farbe in Grau. Beim Zeigen erscheint der Name. Ein Klick öffnet den Bereich.",
              keys: [Preferences.spaceDotsKey],
              words: ["zen", "dots", "spaces", "buttons", "small", "compact", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.plus", group: "spaces", icon: "plus",
              title: "Pluszeichen hinter dem letzten Bereich", detail: "Erstellt einen Bereich wie „Neuer Bereich …“ im Bereichsmenü",
              more: "Ausgeschaltet zeigt die Zeile nur die Bereichstasten. „Neuer Bereich …“ bleibt im Bereichsmenü verfügbar.",
              keys: [Preferences.spacePlusKey],
              words: ["plus", "+", "new space", "add", "button", "hide", "spaces", "footer"], parent: "spaces.buttons", advanced: true, within: "spaces.extras"),
        .init(id: "spaces.heading", group: "spaces", icon: "text.alignleft",
              title: "Bereichsname über den Tabs", detail: "Symbol und Name des Bereichs wie in Arc",
              more: "Eine dezente Zeile unter den angehefteten Kacheln zeigt den aktuellen Bereich mit einem Symbol in seiner Farbe. In der reinen Symbolansicht entfällt die Zeile.",
              keys: [Preferences.spaceHeadingKey],
              words: ["arc", "spaces", "name", "title", "heading", "header", "label"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.wrap", group: "spaces", icon: "arrow.triangle.2.circlepath",
              title: "Am Ende zum ersten Bereich wechseln", detail: "Nach dem letzten Bereich folgt der erste und vor dem ersten der letzte",
              more: "Wischen, das Mausrad über den Tabs, „Nächster Bereich“, „Vorheriger Bereich“ und die Navigationstasten der Maus wechseln im Kreis. „Neuer Bereich …“ bleibt im Menü verfügbar. Bei nur einem Bereich erscheint weiterhin die Karte zum Erstellen eines Bereichs. Standardmäßig aus.",
              keys: [Preferences.wrapSpacesKey],
              words: ["spaces", "wrap", "loop", "cycle", "round", "ends", "circular", "ring"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spread", group: "spaces", icon: "rectangle.split.3x1",
              title: "Alle Bereiche nebeneinander", detail: "Eine Taste am unteren Rand zeigt die Tabs aller Bereiche gleichzeitig",
              more: "Ein weiterer Klick auf die Taste oder auf einen beliebigen Tab schließt die Übersicht. Ein Klick auf den Namen öffnet den jeweiligen Bereich.",
              keys: [Preferences.spreadDoorKey],
              words: ["spaces", "all", "overview", "expand", "side by side", "columns", "panels", "spread", "footer", "bottom"], advanced: true, within: "spaces.extras"),
        .init(id: "spaces.spreadPages", group: "spaces", icon: "sidebar.left",
              title: "Interne Seiten neben den Bereichen", detail: "Lesezeichen, Downloads, Einstellungen, Verlauf und Archiv anstelle der Seitenleisten",
              more: "Solange die Bereichsübersicht offen ist, erscheinen dort auch Einstellungen (⌘,), Downloads (⇧⌘J), Verlauf, archivierte Tabs und Lesezeichen. Mit „Bereiche“ kehrst du zur Übersicht zurück.",
              keys: [Preferences.spreadPagesKey],
              words: ["spaces", "side by side", "tray", "bookmarks", "downloads", "settings", "history", "archive", "panel", "spread"], advanced: true, within: "spaces.extras"),
        .init(id: "profiles", group: "spaces", icon: "person.2",
              title: "Profile", detail: "Bereiche mit eigenen Anmeldungen, eigenem Verlauf und eigenen Lesezeichen",
              more: "Jedes Profil hat ein eigenes Fenster, sofern „Profile in einem Fenster“ aus ist. Erweiterungen, Passwörter und Einstellungen sind gemeinsam. Mit den Pfeilen neben den Profilen änderst du die Reihenfolge und damit die nummerierten Kurzbefehle.",
              words: ["profile", "accounts", "work", "personal", "reorder", "order", "shortcuts"]),
        .init(id: "profiles.oneWindow", group: "spaces", icon: "macwindow",
              title: "Profile in einem Fenster", detail: "Wechsle im selben Fenster zwischen den Bereichen aller Profile",
              more: "Beim Wechsel zu einem Bereich eines anderen Profils tritt dessen Fenster an die Stelle des bisherigen. So bleiben die Anmeldungen getrennt. Beim Schließen schließen sich alle zugehörigen Fenster.",
              keys: ["profiles.oneWindow"], words: ["arc", "profiles", "single window", "merge"], parent: "profiles", advanced: true),
        .init(id: "spaces.links", group: "spaces", icon: "arrow.triangle.branch",
              title: "Links einem Bereich zuweisen", detail: "Links zu ausgewählten Websites öffnen sich im zugehörigen Bereich mit dessen Anmeldungen",
              more: "Gilt für Links aus anderen Apps und Links, die Seiten in anderen Bereichen in einem neuen Tab öffnen. Subdomains zählen zur Website. Eingetippte Adressen, Links im selben Tab und private Tabs bleiben im bisherigen Bereich. Per Rechtsklick auf einen Tab ordnest du die Website dem aktuellen Bereich zu. „Alles andere“ legt das Ziel für übrige externe Links fest.",
              keys: [SpaceRoutes.key, SpaceRoutes.rulesKey, SpaceRoutes.otherKey],
              words: ["arc", "air traffic control", "route", "routing", "rules", "domain", "site", "open in space", "default space", "default profile", "everything else", "links from other apps"],
              parent: "spaces"),
        .init(id: "links.ask", group: "spaces", icon: "questionmark.square.dashed",
              title: "Bei externen Links nach dem Bereich fragen",
              detail: "Wähle vor dem Laden eines Links aus einer anderen App den Bereich aus",
              more: "Ein kleines Fenster zeigt alle Bereiche. Mit einer Ziffer öffnest du den Link im jeweiligen Bereich, mit der Eingabetaste im markierten Bereich. Ist „Links einem Bereich zuweisen“ aktiv, speichert „Immer“ eine Regel für diese Website.",
              keys: ["links.ask", "links.ask.last"],
              words: ["choose space", "which space", "links from other apps", "panel", "ask"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.sameTab", group: "spaces", icon: "pin",
              title: "Denselben Tab in mehreren Bereichen verwenden",
              detail: "Ein überall angehefteter Tab behält seine Seite in Bereichen mit gemeinsamen Anmeldungen",
              more: "Öffne einen gemeinsamen angehefteten Tab im selben Fenster in einem anderen Bereich. Du kannst ohne Neuladen dort weitermachen, wo du aufgehört hast.",
              keys: ["pins.sameTab"], words: ["shared pins", "video", "playback", "scroll"], advanced: true, within: "spaces.extras"),
        .init(id: "pins.keep", group: "pins", icon: "pin.circle",
              title: "Angeheftete Tabs behalten ihre Website", detail: "Externe Links öffnen sich über dem angehefteten Tab. ⌘W führt zur Ausgangsseite zurück",
              more: "Wie in Arc und Safari öffnet ein Link zu einer anderen Website eine Vorschau über dem angehefteten Tab. Nach ⌘W oder einem Neustart von Search kehrt der Tab zur angehefteten Seite zurück. Bei „Links aus angehefteten Tabs in neuem Tab öffnen“ erscheinen die Ziele in eigenen Tabs.",
              keys: ["pins.home", "pins.peek"], words: ["pinned tabs", "go home", "reset pin"], kind: .note, findOnly: true),
        .init(id: "pins.list", group: "pins", icon: "list.bullet.rectangle",
              title: "Angeheftete Zeilen", detail: "Angeheftete Tabs als Zeilen unter den Kacheln, „Aufräumen“ über den übrigen Tabs",
              more: "Wie in Arc kannst du häufig genutzte Websites als Kacheln und dauerhaft benötigte Seiten als Zeilen anheften. Über den übrigen Tabs steht „Aufräumen“. Per Rechtsklick heftest du einen Tab als Zeile an. Ein Klick auf dessen Symbol bringt dich zur Ausgangsseite zurück.",
              keys: ["pins.list"], words: ["arc", "pinned", "back to pinned page", "reset pin", "favicon", "go home"], parent: "tabs.layout"),
        .init(id: "pins.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "Vorschau beim Zeigen auf Pins", detail: "Zeige auf einen angehefteten Tab, um die Seitenvorschau und die Anzahl ungelesener Einträge zu sehen",
              more: "Nach kurzer Zeit zeigt eine Karte neben dem angehefteten Tab die Seite mit Titel und bei Gmail oder anderem Webmail die Zahl ungelesener Nachrichten. Ruhende Tabs zeigen den letzten Stand. Dafür wird keine Seite geladen oder geweckt. Private Seiten erhalten nie ein Vorschaubild.",
              keys: ["pins.preview"],
              words: ["preview", "hover", "hover card", "glance", "peek", "thumbnail", "pinned", "gmail", "unread", "calendar", "arc"], kind: .note, findOnly: true),
        .init(id: "pins.folders", group: "pins", icon: "folder",
              title: "Ordner in angehefteten Zeilen", detail: "Angeheftete Zeilen in Ordnern und Unterordnern wie in Arc",
              more: "Wähle per Rechtsklick auf eine angeheftete Zeile „Neuer Ordner“ oder ziehe sie in einen Ordner. Ordner lassen sich per Klick einklappen und bis zu drei Ebenen verschachteln. Beim Import aus Arc bleiben Ordner erhalten. „Neuer Live-Ordner …“ liest einen RSS- oder Atom-Feed ein und aktualisiert ihn alle 30 Minuten.",
              keys: ["pins.folders"],
              words: ["arc", "folder", "folders", "nested", "subfolder", "pinned folder", "pinned tabs", "organise", "organize",
                      "live folder", "feed", "rss", "atom"], kind: .note, findOnly: true),
        .init(id: "pins.clicks", group: "pins", icon: "pin",
              title: "Klicks auf angeheftete Tabs", detail: "⌘-Klick öffnet einen Tab. Links aus einem angehefteten Tab öffnen sich daneben",
              kind: .wide, advanced: true),
        .init(id: "pins.folderPeek", group: "pins", icon: "folder.badge.questionmark",
              title: "Vorschau für eingeklappte Ordner und Gruppen", detail: "Zeige auf einen eingeklappten Ordner oder eine Tabgruppe, um die Seiten aufzulisten",
              more: "Nach einer halben Sekunde erscheinen neben der Leiste die Seiten des Ordners ohne Unterordner. Zuletzt geöffnete Seiten stehen oben, ungeöffnete folgen in Ordnerreihenfolge. Ein Klick öffnet die Seite, der Ordner bleibt zu. Live-Ordner sind ausgenommen. Bei eingeklappten Tabgruppen erscheint dieselbe Liste an der Überschrift, bei oberen Tabs darunter.",
              keys: ["pins.folderPeek"],
              words: ["arc", "folder", "folded", "collapsed", "peek", "preview", "hover", "list", "pinned folder", "recent", "tab group", "group"],
              parent: "pins.list", advanced: true),
        .init(id: "tabs.preview", group: "pins", icon: "rectangle.on.rectangle",
              title: "Vorschau beim Zeigen auf Tabs", detail: "Die Vorschau angehefteter Tabs steht für alle Tabs in der Seitenleiste bereit",
              more: "Zeige kurz auf eine Tabzeile, eine Kachel in der Symbolleiste oder eine Seite in einer Vorschauliste. Eine Karte zeigt Seite, Titel und Anzahl ungelesener Einträge. Ruhende Tabs zeigen den letzten Stand. Für den aktiven Tab gibt es keine Vorschau. Angeheftete Tabs zeigen sie auch ohne diese Option.",
              keys: ["tabs.preview"],
              words: ["preview", "hover", "hover card", "glance", "thumbnail", "tab preview", "tab hover", "chrome"],
              advanced: true, within: "pins.folderPeek"),
        .init(id: "pins.slash", group: "pins", icon: "slash.circle",
              title: "Abweichende Seite mit Schrägstrich kennzeichnen",
              detail: "Zwischen Symbol und Titel, solange der angeheftete Tab eine andere Seite zeigt",
              more: "Wie in Arc erscheint zwischen Symbol und Titel ein Schrägstrich, wenn du in einer angehefteten Zeile einem Link folgst oder eine andere Adresse eingibst. Er verschwindet bei der Rückkehr oder wenn du das neue Ziel zur Ausgangsseite machst. Gilt nur für angeheftete Zeilen.",
              keys: ["pins.slash"],
              words: ["arc", "slash", "pinned row", "pinned url", "away", "wandered", "navigated", "indicator", "separator"],
              advanced: true, within: "pins.clicks"),
        .init(id: "pins.commandNewTab", group: "pins", icon: "command",
              title: "Mit ⌘-Klick auf einen Pin neuen Tab öffnen",
              detail: "Öffnet die angeheftete Website in einem neuen Tab oder verschiebt die abweichende Seite zu den übrigen Tabs",
              more: "Wie in Arc öffnet ein ⌘-Klick die angeheftete Adresse in einem neuen Tab. Warst du im angehefteten Tab schon weitergesurft, bleibt die aktuelle Seite als normaler Tab erhalten und der angeheftete Tab kehrt zum Ausgangspunkt zurück. Sonst erweitert ⌘-Klick die Auswahl.",
              keys: ["pins.commandNewTab"],
              words: ["command click", "cmd click", "pinned", "arc", "selection", "multi select"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.linksNewTab", group: "pins", icon: "arrow.up.forward.square",
              title: "Links aus angehefteten Tabs in neuem Tab öffnen",
              detail: "Links öffnen sich bei den übrigen Tabs. Der angeheftete Tab behält seine Seite",
              more: "Gilt für alle angehefteten Tabs, auch in Ordnern, sowie für interne und externe Links. Weiterleitungen, Formulare, Sprungmarken und Anmeldeseiten der Website bleiben im angehefteten Tab. Ausgeschaltet öffnen sich interne Links dort wie in Arc. Eingeschaltet ersetzt diese Funktion die Linkvorschau angehefteter Tabs.",
              keys: ["pins.linksNewTab"],
              words: ["pinned", "pinned folder", "links", "new tab", "arc", "pin stays", "open links"], advanced: true, within: "pins.clicks"),
        .init(id: "pins.crossDeletes", group: "pins", icon: "xmark.circle",
              title: "Kreuz in angehefteter Zeile löst den Pin",
              detail: "Beim Zeigen erscheint ein Kreuz anstelle des Minuszeichens zum Ablegen",
              more: "Das Kreuz entfernt die angeheftete Zeile samt Seite wie „Löschen“ im Menü. ⇧⌘T bringt die Seite als normalen Tab zurück. Auch abgelegte Einträge zeigen das Kreuz. Ausgeschaltet legt das Minus die Seite ab und behält die Zeile wie in Arc. Kacheln bleiben unverändert.",
              keys: ["pins.crossDeletes"],
              words: ["remove pin", "delete pin", "unpin", "minus", "cross", "close pin", "pinned row", "arc"], advanced: true, within: "pins.clicks"),
        .init(id: "newtab.floating", group: "opening", icon: "rectangle.and.text.magnifyingglass",
              title: "Neue Tabs im schwebenden Feld", detail: "⌘T blendet das Adressfeld wie in Arc über der Seite ein",
              more: "Die Eingabetaste öffnet deine Eingabe in einem neuen Tab. Esc, ⌘W oder ein Klick außerhalb schließen das Feld.",
              keys: ["newtab.floating"], words: ["command bar", "cmd t", "spotlight"]),
        .init(id: "field.extras", group: "opening", icon: "character.cursor.ibeam",
              title: "Eingabefeld für ⌘T", detail: "Mittig im Fenster und mit Suche in geöffneten Tabs",
              kind: .wide, advanced: true),
        .init(id: "field.window", group: "opening", icon: "rectangle.center.inset.filled",
              title: "Eingabefeld in der Fenstermitte", detail: "Schwebendes Adressfeld und Eingabefeld leerer Tabs im Fenster zentrieren",
              more: "Über einer Seite liegt das Feld von ⌘T und ⌘L wie in Arc und Zen etwas höher. Die Seitenleiste wird mit der Seite abgedunkelt. In leeren Tabs bleibt die Höhe gleich. In der geteilten Ansicht behält jede leere Seite ihr eigenes Feld. Sonst liegt das Feld mittig über der Seite neben der Seitenleiste.",
              keys: ["field.window"], words: ["command bar", "cmd t", "cmd l", "spotlight", "centre", "center", "position", "arc", "zen"], advanced: true, within: "field.extras"),
        .init(id: "newtab.high", group: "opening", icon: "arrow.up.to.line",
              title: "Eingabefeld in neuen Tabs weiter oben", detail: "Das Eingabefeld leerer Tabs erscheint näher am oberen Fensterrand",
              more: "Das Feld sitzt auf derselben Höhe wie das zentrierte Feld von ⌘L. So bleibt die Bildmitte bei neuen Tabs frei. Ausgeschaltet liegt das Feld wie bisher etwas über der Mitte.",
              keys: ["newtab.high"], words: ["new tab", "empty tab", "field", "position", "higher", "top", "y axis", "theme", "background", "picture"], advanced: true, within: "field.extras"),
        .init(id: "newtab.recent", group: "opening", icon: "clock.arrow.circlepath",
              title: "Zuletzt geöffnete Seiten in neuen Tabs", detail: "Vor deiner Eingabe zeigt ⌘T die drei zuletzt besuchten Seiten",
              more: "„Leeren Tab öffnen“ ist vorausgewählt. Mit ↓ erreichst du zuletzt besuchte Seiten aus dem lokalen Verlauf. Bereits offene Seiten sind ausgenommen. In privaten Tabs gibt es keine solchen Vorschläge.",
              keys: ["newtab.recent"], words: ["recent", "history", "suggestions", "cmd t", "last visited"], kind: .note, findOnly: true),
        .init(id: "newtab.arc", group: "opening", icon: "rectangle.stack",
              title: "Offene Tabs mit ⌘T finden", detail: "Beim Tippen wird ein passender offener oder angehefteter Tab ausgewählt. Die Eingabetaste öffnet ihn",
              more: "Beim Tippen wählt Search zuerst einen passenden offenen Tab, dann einen angehefteten Tab und zuletzt einen Eintrag aus dem Verlauf. Die Eingabetaste wechselt zum vorhandenen Tab. Mit ↑ löst du die Auswahl und öffnest per Eingabetaste deine Eingabe.",
              keys: ["newtab.arc"], words: ["arc", "open tabs", "switch tab", "pins", "cmd t", "tab search"], advanced: true, within: "field.extras"),
        .init(id: "commandbar", group: "opening", icon: "chevron.right.square",
              title: "Befehle in der Adressleiste", detail: "Ein Befehl wie „Einstellungen“ öffnet direkt die passende Seite.",
              more: "Wie in der Befehlsleiste von Arc genügen Teile eines Namens wie „down“ oder „dwn“. Weiter unten in der Liste erscheinen passende Menübefehle und Einstellungsseiten.",
              keys: ["commandbar"], words: ["commands", "command palette"], kind: .note, findOnly: true),
        .init(id: "news.note", group: "opening", icon: "sparkles",
              title: "Hinweis nach Updates anzeigen", detail: "Kurzer Hinweis beim ersten Start einer neuen Version",
              keys: [Preferences.updateNoteKey], words: ["update", "updates", "what's new", "whats new", "popup", "pop-up", "card", "release notes", "after update"]),
        .init(id: "start.fresh", group: "opening", icon: "sunrise",
              title: "Beim Start von Search", detail: "Bei „Neuer Tab“ werden nur angeheftete, gruppierte und benannte Tabs wiederhergestellt",
              keys: [Preferences.freshKey], words: ["restore", "session", "startup", "fresh window", "continue where you left off", "new tab page"]),

        // Passwords
        .init(id: "passwords.open", group: "passwords", icon: "key.viewfinder",
              title: "Deine Passwörter", detail: "Sicher auf deinem Mac gespeichert und mit Touch ID einsehbar", words: ["keychain"]),
        .init(id: "passwords.save", group: "passwords", icon: "square.and.arrow.down",
              title: "Speichern von Passwörtern anbieten", detail: "Search fragt einmal pro Website. Nach einer Ablehnung fragt Search dort nicht erneut",
              keys: ["passwords.save"], words: ["save password"]),
        .init(id: "passwords.fill", group: "passwords", icon: "rectangle.and.pencil.and.ellipsis",
              title: "Anmeldedaten ausfüllen", detail: "Beim Klick in ein Anmeldefeld erscheinen darunter deine Konten für die Website",
              keys: ["passwords.fill"], words: ["autofill", "login"]),
        .init(id: "passwords.fill.prove", group: "passwords", icon: "touchid",
              title: "Vor dem Ausfüllen Touch ID verlangen", detail: "Vor dem Eintragen eines gespeicherten Passworts kannst du auch dein Mac-Passwort verwenden",
              more: "Nach deiner Bestätigung fragt Search eine Minute lang nicht erneut. Sperrst du den Mac oder geht er in den Ruhezustand, endet die Freigabe früher. Apple-Passwörter und Erweiterungen haben eigene Abfragen.",
              keys: ["passwords.fill.prove"], words: ["touch id", "authenticate", "autofill", "lock", "biometric", "fingerprint", "password", "secure"],
              parent: "passwords.fill"),
        .init(id: "passkeys", group: "passwords", icon: "person.badge.key",
              title: "Passkeys anbieten", detail: "Mit Touch ID auf Websites anmelden, die Passkeys unterstützen",
              keys: ["passkeys"], words: ["webauthn", "touch id"]),
        .init(id: "passwords.apple", group: "apple", icon: "applelogo",
              title: "Passwörter aus Apples App „Passwörter“", detail: "Konten und Bestätigungscodes erscheinen, wenn „Anmeldedaten ausfüllen“ aktiv ist",
              more: "Inoffizielle Anbindung. Search meldet sich beim Hilfsprogramm von Apple als dessen Chrome-Erweiterung an. In privaten Tabs ist die Funktion ausgeschlossen.",
              keys: ["passwords.apple"], words: ["icloud keychain", "apple"]),
        .init(id: "passwords.apple.keep", group: "apple", icon: "timer",
              title: "Nach dem Beenden verbunden bleiben", detail: "Bis zum Trennen brauchst du nach einem Neustart oder Update von Search keinen neuen Code",
              more: "Ein kleiner Hintergrundprozess von Search hält das Hilfsprogramm von Apple nach dem Beenden aktiv. Nur Search hat darauf Zugriff. „Trennen“ oder das Ausschalten der Apple-Passwörter beendet den Prozess. Nach einem Neustart des Mac ist der Code erneut nötig.",
              keys: ["passwords.apple.keep"], words: ["apple passwords", "code", "pairing", "relaunch", "restart", "keep"],
              within: "passwords.apple"),
        .init(id: "contacts.fill", group: "forms", icon: "person.crop.rectangle",
              title: "Kontaktdaten ausfüllen", detail: "Unter Feldern für Name, E-Mail, Telefon und Adresse erscheinen Vorschläge aus deinen Kontakten",
              more: "Ein Klick füllt auch die übrigen leeren Felder des Formulars aus. Search liest nur deine eigene Kontaktkarte. macOS fragt dich vorher.",
              keys: ["contacts.fill"], words: ["autofill", "address", "email", "phone", "name", "contacts", "me card"]),
        .init(id: "cards.fill", group: "forms", icon: "creditcard",
              title: "In Search gespeicherte Karten und Adressen", detail: "Nach Touch ID unter den Karten- und Adressfeldern beim Bezahlen",
              more: "Karten bleiben im lokalen Schlüsselbund dieses Mac und werden nicht synchronisiert. Die Prüfnummer wird nie gespeichert. Vor dem Ausfüllen ist Touch ID oder dein Mac-Passwort nötig. Eine Freigabe gilt eine Minute pro Website. Ausgefüllt werden nur Kartenfelder der Seite oder eines bekannten Zahlungsdienstes wie Stripe. Private Tabs sind ausgeschlossen. Nach einer Zahlung bietet Search an, die eingegebene Karte zu speichern.",
              keys: ["cards.fill"], words: ["credit card", "debit card", "payment", "checkout", "autofill", "wallet", "visa", "mastercard", "address", "shipping", "billing"],
              within: "contacts.fill"),

        // Privacy
        .init(id: "shield", group: "blocking", icon: "shield.lefthalf.filled",
              title: "Werbung und Tracker blockieren", detail: "Blockiert reine Trackingdienste und YouTube-Werbung",
              more: "Auf YouTube entfernt Search vor dem Start Werbung, die in den Playerdaten angekündigt wird. Du kannst den Schutz über die Ausnahmeliste oder die Website-Karte für eine Website samt Subdomains abschalten. Eigene Filter lassen sich hier ergänzen.",
              keys: ["shield", "shield.custom"], words: ["adblock", "ad blocker", "ads", "youtube", "allowlist", "whitelist", "filters", "easylist", "ublock"]),
        .init(id: "sites.keep", group: "blocking", icon: "eye.slash",
              title: "Websiteübergreifendes Tracking verhindern", detail: "Wie in Chrome zunächst aus. In privaten Tabs immer aktiv",
              more: "Wie in Safari können Websites, die du meist über Tracking-Links erreichst, nach einer Woche Surfen ohne Klick oder Eingabe auf der Website gespeicherte Einstellungen und später die Anmeldung verlieren. Das betrifft etwa YouTube über Google oder GitHub über eine Anmeldetaste. Ausgeschaltet bleiben Anmeldungen selten besuchter Websites erhalten. Eingebettete Tracker können dir dann wie in Chrome über mehrere Websites folgen.",
              keys: ["sites.keep"], words: ["itp", "cookies", "tracking", "cross-site", "intelligent tracking prevention"]),
        .init(id: "privacy.clickIDs", group: "blocking", icon: "scissors",
              title: "Tracking-Parameter aus Links entfernen", detail: "Entfernt Tracking-Codes wie gclid und fbclid aus Links. In privaten Tabs immer aktiv",
              more: "Werbenetzwerke hängen solche Kennungen an Links, um Klicks einzelnen Personen zuzuordnen. Kampagnenparameter mit utm_ bleiben wie in Safari erhalten.",
              keys: ["privacy.clickIDs"], words: ["gclid", "fbclid", "click id", "link tracking", "tracking parameters"]),
        .init(id: "privacy.gpc", group: "blocking", icon: "hand.raised",
              title: "Websites zum Schutz deiner Daten auffordern", detail: "Bittet Websites, deine Daten nicht zu verkaufen. In privaten Tabs immer aktiv",
              more: "Sendet das Signal „Sec-GPC: 1“. Je nach Rechtslage müssen Websites dieses Signal beachten.",
              keys: ["privacy.gpc"], words: ["gpc", "do not sell", "do not track", "dnt", "global privacy control"]),
        .init(id: "privacy.httpsFirst", group: "blocking", icon: "lock",
              title: "HTTPS bevorzugen und WLAN-Anmeldungen erkennen", detail: "Lädt die sichere Version einer Seite, sofern verfügbar",
              more: "Search versucht zuerst HTTPS. Fehlt HTTPS, lädt die Seite wie angefordert. Lokale Adressen wie localhost, .test, .local und IP-Adressen bleiben unverändert. Die optionale WLAN-Anmeldeprüfung läuft nur bei Netzwerkwechseln oder Ladefehlern. Sie fragt captive.apple.com über HTTP und 8.8.8.8 über HTTPS ab und bietet bei Bedarf die Anmeldung an. Ausgeschaltet erfolgen diese Prüfungen nicht.",
              keys: ["privacy.httpsFirst", "network.captivePortal"], words: ["https", "https only", "https first", "secure", "upgrade", "http", "wifi", "wi-fi", "captive", "portal", "login", "sign in", "hotspot", "gateway"]),
        .init(id: "notifications.ask", group: "permissions", icon: "bell.badge",
              title: "Benachrichtigungsanfragen zulassen", detail: "Nur von dir zugelassene Websites dürfen Mitteilungen an deinen Mac senden",
              keys: ["notifications.ask"], words: ["notifications", "alerts", "push"]),
        .init(id: "privacy.forget", group: "permissions", icon: "arrow.uturn.backward.circle",
              title: "Kamera, Mikrofon, Standort und Mitteilungen", detail: "Was du den einzelnen Websites erlaubt oder verweigert hast",
              words: ["permissions", "camera", "microphone", "location", "reset"]),
        .init(id: "clear.history", group: "clear", icon: "clock.arrow.circlepath",
              title: "Verlauf", detail: "Alle bisher besuchten Adressen",
              more: "„Exportieren …“ speichert pro Profil eine JSON-Datei mit jeder besuchten Seite, ihrem Titel und dem letzten Besuch. Das Format entspricht dem Safari-Export. Über „Daten importieren › Datei …“ kannst du die Datei wieder einlesen. Bei „Löschen …“ wählst du den Zeitraum. Der Export ist auch unter „Ablage › Verlauf exportieren …“ verfügbar.",
              words: ["clear history", "export", "save", "backup", "json", "download", "archive"]),
        .init(id: "clear.cookies", group: "clear", icon: "person.crop.circle.badge.xmark",
              title: "Cookies und Anmeldungen", detail: "Meldet dich auf allen Websites ab", words: ["cookies", "sign out"]),
        .init(id: "clear.cache", group: "clear", icon: "internaldrive",
              title: "Cache", detail: "Nur zwischengespeicherte Bilder und Dateien von Webseiten", words: ["clear cache", "empty caches", "cache storage"]),

        // Keyboard & Mouse
        // Drawn with the shortcut list; also reachable from Find a setting.
        .init(id: "keys.singleNavigation", group: "shortcuts", icon: "keyboard",
              title: "Mit einzelnen Tasten navigieren", detail: "Nutze J, K, D, V, die Leertaste oder /, sofern die Seite die Taste nicht selbst belegt",
              more: "Textfelder, Formulare und seiteneigene Kurzbefehle behalten ihre Tasten.",
              keys: ["keys.singleNavigation"], words: ["single key", "keyboard shortcuts"], findOnly: true),
        .init(id: "links.peek", group: "mouse", icon: "eye",
              title: "Linkvorschau", detail: "Die verlinkte Seite erscheint als Vorschau über der aktuellen Seite",
              more: "Esc schließt die Vorschau. Mit der anderen Taste übernimmst du die Seite als Tab.",
              keys: ["links.peek", "links.peekClick"], words: ["preview", "shift click", "peek"]),
        .init(id: "peek.split", group: "mouse", icon: "rectangle.split.2x1",
              title: "Vorschau und geteilte Ansicht", detail: "Vorschau beim Tab belassen, mit ⌥-Klick teilen, geteilte Seiten steuern und Tabs aufeinander ziehen",
              kind: .wide, advanced: true),
        .init(id: "links.peek.stays", group: "mouse", icon: "eye.slash",
              title: "Vorschau beim zugehörigen Tab belassen", detail: "Beim Tabwechsel pausieren Bild und Ton. Bei deiner Rückkehr erscheint die Vorschau wieder",
              keys: ["links.peek.stays"], words: ["peek", "keep peek", "switch tabs"], advanced: true, within: "peek.split"),
        .init(id: "links.optionSplit", group: "mouse", icon: "rectangle.split.2x1",
              title: "Mit ⌥-Klick Link in geteilter Ansicht öffnen", detail: "Öffnet die Seite neben der aktuellen Seite wie „Link in geteilter Ansicht öffnen“",
              more: "Ausgeschaltet öffnet ein ⌥-Klick den Link wie ein normaler Klick. In Safari lädt er das Ziel herunter.",
              keys: ["links.optionSplit"], words: ["option click", "alt click", "split", "side by side", "link", "open beside"], advanced: true, within: "peek.split"),
        .init(id: "split.controls", group: "mouse", icon: "rectangle.split.2x1",
              title: "Bedienelemente über geteilten Seiten", detail: "Beim Zeigen kannst du die Seite nach links oder rechts verschieben, aus der Teilung lösen oder schließen",
              more: "Die gleichen Befehle findest du auch per Rechtsklick auf die Trennlinie und im Menü „Tabs“.",
              keys: ["split.controls"], words: ["split", "side by side", "move page", "swap", "close page", "separate", "buttons", "controls"], advanced: true, within: "peek.split"),
        .init(id: "tabs.dropOnto", group: "mouse", icon: "rectangle.split.2x1",
              title: "Tabs durch Ziehen aufeinander teilen", detail: "Ziehe einen Tab auf die Mitte eines anderen Tabs in der Seitenleiste und lasse ihn dort los",
              more: "Der gezogene Tab landet auf der Hälfte, auf die der Zeiger zeigt. Ausgeschaltet ändert das Ziehen in der Seitenleiste nur die Reihenfolge.",
              keys: ["tabs.dropOnto"], words: ["drag", "drop", "split", "side by side", "merge", "combine", "column", "sidebar"], advanced: true, within: "peek.split"),
        .init(id: "tabs.splitRow", group: "mouse", icon: "rectangle.split.2x1.fill",
              title: "Geteilte Seiten in der Seitenleiste nebeneinander", detail: "Beide Seiten teilen sich eine Zeile und belegen je eine Hälfte",
              keys: ["tabs.splitRow"], words: ["split", "side by side", "half", "50/50", "one line", "column", "sidebar"],
              parent: "tabs.dropOnto", advanced: true, within: "peek.split"),
        .init(id: "mouse.habits", group: "mouse", icon: "computermouse",
              title: "Maus und Tastatur", detail: "Rückschritttaste, Wischfeedback, mittlere Maustaste, sanftes Scrollen und zusätzliche Menübefehle",
              kind: .wide, advanced: true),
        .init(id: "keys.backspaceBack", group: "mouse", icon: "delete.left",
              title: "Mit Rückschritttaste zurückgehen", detail: "⌫ geht eine Seite zurück und ⇧⌫ eine Seite vor",
              more: "Gilt nur außerhalb von Eingabefeldern und bearbeitbarem Text, wenn keine weitere Taste gedrückt ist. Ausgeschaltet führt wie in Safari ⌘[ zurück.",
              keys: ["keys.backspaceBack"], words: ["backspace", "delete key", "back", "previous page", "go back", "history", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.tabLinks", group: "mouse", icon: "arrow.right.to.line",
              title: "Mit Tabulatortaste alle Seitenelemente auswählen", detail: "Mit der Tabulatortaste erreichst du wie in Safari auch Links",
              more: "Ausgeschaltet erreichst du wie in Safari mit ⌥Tab alle Elemente. Eingeschaltet überspringt ⌥Tab die Links. Für Tasten und andere Bedienelemente gilt zusätzlich „Systemeinstellungen › Tastatur › Tastaturnavigation“.",
              keys: ["keys.tabLinks"], words: ["tab", "tab key", "keyboard navigation", "focus", "links", "highlight", "accessibility", "full keyboard access", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "keys.escapeStops", group: "mouse", icon: "escape",
              title: "Laden mit Esc abbrechen", detail: "Wie das ✕ anstelle der Taste „Neu laden“ oder die Tastenkombination ⌘.",
              more: "Esc schließt zuerst offene Adressfelder, Suchleisten, Vorschauen oder Seitenleisten. Ist die Seite vollständig geladen, kann sie Esc selbst verwenden.",
              keys: ["keys.escapeStops"], words: ["escape", "esc", "stop", "stop loading", "cancel", "loading", "safari", "keyboard"], advanced: true, within: "mouse.habits"),
        .init(id: "media.keepKeys", group: "mouse", icon: "playpause",
              title: "Medientasten dem pausierten Tab zugeordnet lassen", detail: "Wiedergabetaste und AirPods bleiben auch nach zehn Sekunden dem pausierten Tab zugeordnet",
              more: "Ausgeschaltet gibt Search die Medientasten zehn Sekunden nach einer Pause im Hintergrund für andere Apps frei. Schalte die Option ein, wenn du in Search weiterhören möchtest und die Wiedergabetaste sonst Apple Music öffnet.",
              keys: ["media.keepKeys"], words: ["media keys", "play", "pause", "airpods", "now playing", "apple music", "youtube music", "spotify", "audio"], advanced: true, within: "mouse.habits"),
        .init(id: "swipe.taps", group: "mouse", icon: "hand.tap",
              title: "Trackpad-Tipps beim Vor- und Zurückwischen", detail: "Spürbares Feedback, sobald die Geste zum Wechseln ausreicht. Beim Zurückziehen ist es schwächer",
              more: "Ausgeschaltet kannst du wie gewohnt vor- und zurückwischen. Das Trackpad gibt dabei kein fühlbares Signal.",
              keys: ["swipe.taps"], words: ["haptic", "haptics", "force touch", "tap", "click", "vibration", "feedback", "trackpad", "swipe", "gesture", "back", "forward"],
              advanced: true, within: "mouse.habits"),
        .init(id: "autoscroll", group: "mouse", icon: "arrow.up.and.down.circle",
              title: "Mit der mittleren Maustaste scrollen", detail: "Klicke wie in Windows auf das Mausrad und bewege die Maus zum Scrollen",
              keys: ["autoscroll"], words: ["middle click", "autoscroll", "wheel"], advanced: true, within: "mouse.habits"),
        .init(id: "wheel.smooth", group: "mouse", icon: "computermouse",
              title: "Mit dem Mausrad sanft scrollen", detail: "Jede Raststufe des Mausrads scrollt wie in Chrome in einer kurzen, fließenden Bewegung",
              more: "Trackpads und Mäuse mit eigener stufenloser Bewegung bleiben unverändert. Hältst du ⌘, ⌃ oder ⌥ gedrückt, erreicht jede Raststufe die Seite direkt, etwa zum Zoomen.",
              keys: ["wheel.smooth"], words: ["smooth scrolling", "mouse wheel", "notch", "logitech", "jumpy", "choppy", "chrome"], advanced: true, within: "mouse.habits"),
        .init(id: "bookmarks.fromMenu", group: "mouse", icon: "contextualmenu.and.cursorarrow",
              title: "Im Kontextmenü", detail: "Tab oder Seite als Lesezeichen sichern und markierte Adressen wie example.com öffnen",
              more: "„Lesezeichen“ entspricht „Lesezeichen › Diese Seite hinzufügen“ (⇧⌘B) für den angeklickten Tab. Bei bereits gespeicherten Seiten erscheint „Lesezeichen bearbeiten …“. Enthält die Textauswahl eine Adresse, öffnet „Gehe zu“ oberhalb von „Suchen mit“ die Adresse in einem neuen Tab.",
              keys: ["bookmarks.fromMenu", "menu.goToSelection"],
              words: ["add bookmark", "favorite", "context menu", "contextual menu", "right click", "save page", "tab menu",
                      "go to", "open address", "selected text", "selection", "url", "domain"],
              kind: .wide, advanced: true, within: "mouse.habits"),
        .init(id: "swipe.history", group: "mouse", icon: "hand.draw",
              title: "Wischgeste halten, um aus dem Verlauf zu wählen", detail: "Lass die Finger nach dem Zurückwischen auf dem Trackpad, um eine Seite auszuwählen",
              more: "Wische vor oder zurück und lass die Finger auf dem Trackpad. Die Seiten in dieser Richtung erscheinen. Mit einer Bewegung nach oben oder unten wählst du eine aus.",
              keys: ["swipe.history"], words: ["gesture", "trackpad", "back"], kind: .note, findOnly: true),
        .init(id: "launcher.on", group: "anywhere", icon: "rectangle.and.text.magnifyingglass",
              title: "Adressfeld aus jeder App öffnen", detail: "Ein eigener Kurzbefehl öffnet das Feld wie Spotlight über der aktuellen App",
              more: "Die Eingabetaste öffnet die Seite im vordersten Search-Fenster als neuen Tab oder wechselt zu einem vorhandenen Tab. Search kommt in den Vordergrund. Esc, ein Klick außerhalb oder dieselbe Taste schließen das Feld und lassen dich in der bisherigen App. Ist Search bereits vorne, bleibt die Taste für die Webseite frei. Das Adressfeld öffnest du dort mit ⌘L.",
              keys: ["launcher.on", "launcher.key"],
              words: ["spotlight", "launcher", "global", "hotkey", "shortcut", "quick search", "raycast", "alfred", "anywhere"]),
        .init(id: "launcher.key", group: "anywhere", icon: "keyboard",
              title: "Taste", detail: "Drücke die Taste in einer beliebigen App, um das Adressfeld zu öffnen",
              keys: ["launcher.key"], words: ["hotkey", "global shortcut", "shift command space"], parent: "launcher.on"),
        .init(id: "launcher.inSearch", group: "anywhere", icon: "macwindow.on.rectangle",
              title: "Auch wenn Search im Vordergrund ist", detail: "Die Taste öffnet das Feld auch über dem Fenster von Search",
              more: "Eine Taste öffnet das Adressfeld überall. Ausgeschaltet bleibt die Taste in Search für die Webseite frei. Dort öffnet ⌘L das Feld.",
              keys: ["launcher.inSearch"], words: ["hotkey", "global shortcut", "search focused", "in front", "everywhere", "launcher", "spotlight"], within: "launcher.on"),
        .init(id: "launcher.little", group: "anywhere", icon: "macwindow",
              title: "In kleinem Fenster öffnen", detail: "Die Eingabetaste öffnet die Seite in einem kleinen Fenster über deiner aktuellen App",
              more: "Wie bei Links aus anderen Apps unter „Einstellungen › Surfen › Links“ erscheint die Seite rechts in einem kleinen Fenster. Du kannst sie lesen, schließen oder mit „In Search öffnen“ behalten. Ein bereits offener Tab aus der Liste wird direkt aktiviert. Die Taste funktioniert dann auch in Search.",
              keys: ["launcher.little"], words: ["little arc", "little window", "small window", "quick look", "option command n"], parent: "launcher.on", within: "launcher.on"),

        // About
        .init(id: "updates.version", group: "updates", icon: "arrow.down.app",
              title: "Updates", detail: "Lokale Fassung mit manuellen Updates", words: ["version", "update"]),
        .init(id: "updates.auto", group: "updates", icon: "arrow.triangle.2.circlepath",
              title: "Updates automatisch installieren", detail: "Diese Funktion ist in der lokalen Fassung deaktiviert.",
              keys: [Updater.installKey], words: ["automatic updates"]),
        .init(id: "updates.notice", group: "updates", icon: "arrow.down.circle",
              title: "Auf verfügbare Updates hinweisen", detail: "Hinweis auf eine neue Version am unteren Rand der Seitenleiste oder neben den Tabs",
              more: "Nur sichtbar, wenn eine neue Version bereitsteht. Das × oder „Ausblenden“ per Rechtsklick verbirgt den Hinweis bis zur nächsten Version. „Neustarten“ findest du auch im Menü „Search“.",
              keys: [UpdateNotice.key], words: ["update ready", "restart to update", "update notice", "new version"], kind: .note, findOnly: true),
        .init(id: "about.feedback", group: "updates", icon: "envelope",
              title: "Problem gefunden?", detail: "Öffnet einen Entwurf mit der Versionsnummer", words: ["bug", "feedback", "report"]),
        .init(id: "about.notes", group: "updates", icon: "sparkles",
              title: "Neuigkeiten", detail: "Hinweise zu allen Versionen, die neuesten zuerst", words: ["release notes", "changelog"]),
        // An email field each, never sent without a press (OptIn.swift).
        // Only booleans are kept, never the address.
        .init(id: "news.updates", group: "news", icon: "envelope",
              title: "Neuigkeiten per E-Mail", detail: "Gelegentliche E-Mails zu nützlichen Funktionen und großen Updates",
              more: "Deine E-Mail-Adresse, die Kennung „app-settings“ und die geladene Mac-Version gehen an searchbrowser.app. Der Versand läuft über den E-Mail-Dienst Resend. Jede Nachricht enthält einen Abmeldelink. Dieser Mac merkt sich nur deine Anmeldung und speichert die Adresse dafür nicht.",
              keys: [OptIn.joinedKey],
              words: ["newsletter", "email", "mailing list", "subscribe", "news", "updates by email"], kind: .wide),
        .init(id: "news.iphone", group: "news", icon: "iphone",
              title: "Search für iPhone als Beta", detail: "Fordere die iPhone-Beta per E-Mail an",
              more: "Deine E-Mail-Adresse geht mit der Kennung „app-settings“ an searchbrowser.app. Du erhältst den Beta-Zugang und gelegentlich Neuigkeiten dazu. Jede E-Mail enthält einen Abmeldelink. Dieser Mac merkt sich nur deine Anfrage und speichert die Adresse dafür nicht.",
              keys: [OptIn.betaKey],
              words: ["iphone", "ios", "beta", "testflight", "mobile", "phone", "email"], kind: .wide),
        .init(id: "devtools", group: "developer", icon: "hammer",
              title: "Entwicklerwerkzeuge", detail: "Zusätzliche Werkzeuge für die Webentwicklung als Lite- oder Vollversion wie in Chrome",
              more: "Der Web-Inspektor bleibt unter „Darstellung › Web-Inspektor“ verfügbar. Ist die Vollversion unter „Darstellung › Entwicklung“ ausgewählt, nutzt sie ⌥⌘I, ⌥⌘J und ⌥⌘C. Search lädt Pakete nur auf Wunsch herunter, prüft vor jeder Nutzung die Signatur von Office Commun und lädt das Paket erst beim ersten Werkzeugaufruf. Skripte laufen isoliert und nur im ausgewählten Tab. „Entfernen“ löscht alle Paketdateien.",
              keys: ["devtools.primary"],
              words: ["devtools", "developer tools", "lighthouse", "audit", "accessibility", "seo", "performance", "recorder",
                      "device toolbar", "responsive", "emulation", "sensors", "geolocation", "mobile",
                      "chrome devtools", "elements", "styles", "console", "network", "sources", "debugger", "breakpoints",
                      "application", "storage", "cookies", "memory", "heap snapshot", "coverage", "css overview", "issues"], advanced: true),
        .init(id: "developer.local", group: "developer", icon: "chevron.left.forwardslash.chevron.right",
              title: "Entwicklermodus für lokale Websites", detail: "Lokale Seiten wie localhost und .test zeigen die vollständige Adresse und eine Werkzeugleiste",
              more: "Die Leiste in der Seitenecke zeigt die vollständige Adresse sowie den Web-Inspektor und „Ohne Cache neu laden“. Beim Neuladen bleibt der Cache für die Website aus. Über die Website-Karte oder ⇧⌥⌘I wechselst du den Entwicklermodus je Website. Search merkt sich die Auswahl. Ausgeschaltet erscheint die Leiste nur auf ausdrücklich aktivierten Websites.",
              keys: [DevMode.localKey, DevMode.sitesKey],
              words: ["developer mode", "dev mode", "localhost", "local", "127.0.0.1", "dev server", "full url", "full address",
                      "cache", "disable cache", "hard reload", "inspector", "devtools", "web developer"], advanced: true),
        .init(id: "bench", group: "developer", icon: "terminal",
              title: "Search über ein Skript steuern", detail: "Ein Programm auf diesem Mac darf zu Testzwecken eigene Tabs steuern",
              more: "Die Testtabs öffnen sich neben deinen Tabs und tragen ein Kolbensymbol. Siehe ./bench.",
              keys: ["bench"], words: ["automation", "script", "developer", "socket"], advanced: true),
        .init(id: "agents", group: "developer", icon: "cursorarrow.rays",
              title: "Coding-Agenten Zugriff auf Search erlauben", detail: "Claude Code oder Codex können um Erlaubnis bitten, unter deiner Aufsicht in eigenen Tabs zu arbeiten",
              more: "Search fragt bei jeder Verbindung nach. „Immer erlauben“ gibt es ausschließlich für das von Anthropic signierte Programm „claude“ von Claude Code. Die Freigabe gilt höchstens 30 Tage und endet spätestens sieben Tage nach der letzten Nutzung. Sie umfasst nie deine Tabs. Nach „Stopp“ fragt Search erneut. Hier kannst du die Freigabe löschen. Ein Punkt markiert den genutzten Tab. „Stopp“ bleibt unten in der Seitenleiste oder in der Tableiste sowie unter „Ablage › Agent stoppen“ (⌃⌥⌘.) erreichbar. Der Agent arbeitet nur in eigenen Tabs. Deine offenen Tabs darf er mit ausdrücklicher Freigabe ansehen, aber nie bedienen. Passwörter, Kartennummern, Einmalcodes, private Tabs, Cookies und Einstellungen bleiben verborgen. Er kann keine Dateien herunterladen oder auswählen. Der native Adapter nutzt für die direkte Verbindung zu Search nur einen lokalen Socket auf diesem Mac. Für Claude Code lautet der Befehl „claude mcp add search -- /path/to/Search/search-mcp“.",
              keys: ["agents"],
              words: ["agent", "ai", "claude", "claude code", "codex", "mcp", "automation", "computer use", "developer"]),

        // Moved to a menu, or always on: only the find field says so.
        .init(id: "autocorrect", group: "pages", icon: "textformat.abc.dottedunderline",
              title: "Rechtschreibung bei der Eingabe korrigieren", detail: "Jetzt wie in Safari unter „Bearbeiten › Rechtschreibung und Grammatik“",
              keys: ["autocorrect"], words: ["autocorrect", "spelling", "spell"], findOnly: true),
        .init(id: "inlinePredictions", group: "pages", icon: "text.cursor",
              title: "Textvorschläge bei der Eingabe anzeigen", detail: "Beim Tippen erscheint der Wortrest grau. Zu finden unter „Bearbeiten › Rechtschreibung und Grammatik“",
              keys: ["inlinePredictions"], words: ["inline", "predictions", "predictive text", "suggestions", "completion", "autocomplete", "autocorrect", "spelling"], findOnly: true),
        .init(id: "note.split", group: "window", icon: "rectangle.split.2x1",
              title: "Geteilte Ansicht", detail: "Jederzeit per ⌥-Klick auf einen Tab, durch Ziehen auf eine Seite oder mit ⌥⌘N",
              keys: ["splitView"], words: ["split", "side by side"], kind: .note, findOnly: true),
        .init(id: "note.groups", group: "newtabs", icon: "folder",
              title: "Tabgruppen", detail: "Jederzeit per Rechtsklick auf einen Tab und „In Gruppe verschieben › Neue Gruppe“",
              keys: ["tabs.groups"], words: ["groups", "folders"], kind: .note, findOnly: true),
        .init(id: "note.panel", group: "links", icon: "sidebar.right",
              title: "Websites in der Seitenleiste", detail: "Jederzeit über „Darstellung › Seitenleiste“ oder per Rechtsklick auf einen Tab",
              keys: ["panel.sites"], words: ["side panel", "claude", "chatgpt"], kind: .note, findOnly: true),
        .init(id: "note.translate", group: "pages", icon: "translate",
              title: "Webseiten auf diesem Mac übersetzen", detail: "Jederzeit per Rechtsklick auf eine Seite und „Seite übersetzen“",
              keys: ["translate.pages"], words: ["translate", "language"], kind: .note, findOnly: true),
        .init(id: "extensions.sites", group: "extensions", icon: "globe",
              title: "Zugriff von Erweiterungen", detail: "Lege je Erweiterung fest, ob sie auf allen Websites, auf ausgewählten Websites oder auf Klick läuft",
              more: "Je weniger Websites freigegeben sind, desto weniger Speicher braucht die Erweiterung auf anderen Seiten. Per Rechtsklick auf ihre Taste aktivierst du sie für die aktuelle Website.",
              keys: ["extensions.sites"],
              words: ["site access", "sites", "permissions", "host", "on click", "activetab", "memory", "extension"],
              kind: .note, findOnly: true),
        .init(id: "extensions.safariApps", group: "extensions", icon: "safari",
              title: "Aus Safari-Apps", detail: "Standardmäßig aus. Unten unter „Einstellungen › Erweiterungen“ einschaltbar",
              more: "Zeigt Safari-Erweiterungen aus Apps im Ordner „Programme“. Du kannst sie als entpackte Erweiterungen hinzufügen. Nur JavaScript läuft. Native Messaging und Inhaltsblocker funktionieren dabei nicht.",
              keys: [SafariApps.key],
              words: ["safari", "safari extension", "app extension", "appex", "mac app"],
              kind: .note, findOnly: true),
        .init(id: "note.awake", group: "memory", icon: "sun.max",
              title: "Ausgewählte Websites aktiv halten", detail: "Jederzeit über „Diese Website aktiv halten“ in der Website-Karte",
              keys: ["tabs.keepAwake"], words: ["awake", "sleep"], kind: .note, findOnly: true),
        .init(id: "note.sitesearch", group: "search", icon: "arrow.right.to.line.compact",
              title: "Websites direkt über die Adressleiste durchsuchen", detail: "Gib „red“ ein, drücke die Tabulatortaste und suche auf Reddit",
              keys: ["search.sites"], words: ["tab to search", "site search"], kind: .note, findOnly: true),
        .init(id: "note.spaceGradient", group: "spaces", icon: "paintpalette",
              title: "Farbe oder Verlauf eines Bereichs", detail: "Bei aktiven Bereichen jederzeit im Bereichsmenü unter „Farbe …“ eine Farbe oder einen Verlauf wählen",
              keys: ["spaces.gradient"], words: ["gradient", "theme", "colour", "color", "tint", "grain", "arc"], kind: .note, findOnly: true),
        .init(id: "note.sharedpins", group: "pins", icon: "pin",
              title: "Angeheftete Tabs in allen Bereichen", detail: "Bei aktiven Bereichen per Rechtsklick auf einen angehefteten Tab und „In allen Bereichen behalten“",
              keys: ["pins.shared"], words: ["favorites", "shared pins"], kind: .note, findOnly: true),
        .init(id: "note.pinback", group: "pins", icon: "arrow.uturn.backward",
              title: "Erneuter Nummerndruck springt zurück", detail: "Drücke ⌘ und die Ziffer des angehefteten Tabs erneut, um zurückzukehren",
              keys: ["pins.numberBack"], words: ["cmd 1", "toggle"], kind: .note, findOnly: true),
        .init(id: "note.switcher", group: "mouse", icon: "rectangle.stack",
              title: "Tasten im Tabwechsler", detail: "Bei geöffnetem Tabwechsler ⌃Tab stehen ⌃W, ⌃R, ⌃M und ⌃O bereit",
              keys: ["switcher.keys"], words: ["ctrl tab", "switcher"], kind: .note, findOnly: true),
        .init(id: "note.links", group: "links", icon: "link",
              title: "Linkziel anzeigen", detail: "Die Linkadresse erscheint unten auf der Seite",
              keys: ["links.show"], words: ["status bar", "hover"], kind: .note, findOnly: true),
        .init(id: "note.flick", group: "video", icon: "hand.raised.fingers.spread",
              title: "Schwebendes Video in eine Ecke schieben", detail: "Wische das schwebende Video mit zwei Fingern in die gewünschte Ecke",
              keys: ["float.flicks"], words: ["flick", "corner"], kind: .note, findOnly: true),
    ] as [SettingsItem]).filter(offered)

    /// Rows for a feature this Mac's WebKit doesn't have aren't listed at
    /// all, on the page or in the find field (see Privacy.swift).
    private static func offered(_ item: SettingsItem) -> Bool {
        switch item.id {
        case "privacy.clickIDs": return ClickIDs.possible
        case "privacy.gpc": return PrivacySignal.possible
        case "tabs.tidy": return TidyTitles.available
        default: return true
        }
    }

    static func item(_ id: String) -> SettingsItem? { items.first { $0.id == id } }

    // MARK: - finding

    /// The rows whose words match what was typed, in the order of the
    /// sections. Every word typed has to be found somewhere in the row; a
    /// single letter, at the start of one of its words (a lone "d" was in
    /// 175 of the rows, every one of them drawn at the first key).
    static func find(_ typed: String) -> [SettingsItem] {
        let words = typed.lowercased().split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return [] }
        let bytes = words.map { Array($0.utf8) }
        return sought
            .filter { row in
                zip(words, bytes).allSatisfy { word, bytes in
                    word.count == 1 ? row.starts.contains(word.first!) : Self.holds(row.hay, bytes)
                }
            }
            .map(\.item)
    }

    /// Whether the row's words hold the typed ones, byte for byte: both are
    /// lowercased the same way, and String's own search, Unicode-aware,
    /// cost a millisecond a key over the index.
    private static func holds(_ hay: [UInt8], _ word: [UInt8]) -> Bool {
        hay.withUnsafeBytes { hay in
            word.withUnsafeBytes { word in
                memmem(hay.baseAddress, hay.count, word.baseAddress, word.count) != nil
            }
        }
    }

    /// Each row's words, lowercased, and the letters its words start with,
    /// worked out once and in the order of the sections, rather than again
    /// for every row at every key typed (idea 1333).
    private static let sought: [(item: SettingsItem, hay: [UInt8], starts: Set<Character>)] = {
        let order = SettingsPanel.Page.allCases
        let groupIndex = Dictionary(groups.enumerated().map { ($1.id, $0) }, uniquingKeysWith: { first, _ in first })
        let pageOf = Dictionary(groups.map { ($0.id, $0.page) }, uniquingKeysWith: { first, _ in first })
        return items
            .map { item -> (item: SettingsItem, hay: String, starts: Set<Character>, rank: (Int, Int)) in
                let page = pageOf[item.group] ?? .general
                // A row under Advanced is found by that word too.
                let hay = ([item.title, item.detail, item.more ?? "", group(item.group)?.title ?? "", page.title,
                            item.advanced ? "erweitert advanced" : ""]
                    + item.words + item.keys).joined(separator: " ").lowercased()
                let starts = Set(hay.split { !$0.isLetter && !$0.isNumber }.compactMap(\.first))
                return (item, hay, starts, (order.firstIndex(of: page) ?? 0, groupIndex[item.group] ?? 0))
            }
            // Stable: rows of one group keep the order they are written in.
            .enumerated()
            .sorted { ($0.element.rank.0, $0.element.rank.1, $0.offset) < ($1.element.rank.0, $1.element.rank.1, $1.offset) }
            .map { ($0.element.item, Array($0.element.hay.utf8), $0.element.starts) }
    }()

    /// Whether a dependent row means anything as things are set now. Its
    /// section hides it otherwise; the find field shows it dimmed.
    @MainActor static func applies(_ item: SettingsItem, _ prefs: Preferences) -> Bool {
        if ["updates.auto","updates.notice","news.note"].contains(item.id) { return false }
        // A row of several lines counts while one of them does; a row with
        // a switch of its own and a line under it counts by its own switch.
        if item.within == nil, item.keys.isEmpty, case let lines = lines(of: item.id), !lines.isEmpty {
            return lines.contains { applies($0, prefs) }
        }
        switch item.id {
        // Shown while on whatever the look, so it can always be turned off.
        case "pages.dusk": return prefs.look != .light || prefs.darkensPages
        case "inspector.dark": return prefs.look != .dark
        case "sidebar.roomy", "sidebar.player", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return prefs.sidebar && !prefs.sideIcons
        case "sidebar.roomy.squares": return prefs.sidebar && !prefs.sideIcons && prefs.roomyTabs
        case "tabs.sleep.selfSaving": return prefs.sleepsTabs
        case "sidebar.hides", "sidebar.slides", "layout.cards", "pins.list": return prefs.sidebar
        case "extensions.atAddress": return prefs.sidebar && !prefs.iconColumn && prefs.addressLine && !prefs.toolbar
        case "layout.cardsFullScreen": return prefs.sidebar && prefs.cards
        case "sidebar.floating": return prefs.sidebar && !prefs.cards
        case "window.squareFolded": return prefs.sidebar
        case "sidebar.icons.crossMiddle": return prefs.sidebar && (prefs.sideIcons || prefs.narrowsToIcons)
        case "address.width": return prefs.addressLine && !prefs.sidebar
        case "address.place": return prefs.addressLine && prefs.sidebar
        case "address.floatingOnCommand", "address.floatingOnClick": return prefs.addressLine
        case "tabs.livePages": return prefs.mirrorsTabs
        case "tabs.clickKeepsName": return prefs.addressLine && !prefs.iconColumn && !prefs.tabClickRenames
        // A click that edits nothing, or edits the name, has no card to leave out.
        case "tabs.clickRenames": return !prefs.iconColumn
        case "tabs.liquid": return LiquidTab.available && !(prefs.sidebar && prefs.sideIcons)
        case "tabs.liquid.pins": return LiquidTab.available && prefs.liquidTabs && !(prefs.sidebar && prefs.sideIcons)
        case "window.glass.style": return prefs.glass && GlassStyle.liquidAvailable
        // With spaces on they are in the space's Colour…, beside its colour.
        case "window.glass.clear", "window.glass.grain": return prefs.glass && !prefs.usesSpaces
        case "pins.folders", "pins.slash": return prefs.sidebar && prefs.listsPins
        case "pins.folderPeek": return prefs.sidebar || prefs.usesTabGroups
        case "tabs.preview": return prefs.sidebar
        case "sidebar.foldIcons", "sidebar.foldStays": return prefs.sidebar && !prefs.sideHides
        case "bookmarks.side": return prefs.sidebar && prefs.bookmarksBar
        // Icons only: on the bar above the page or in the column alike.
        case "bookmarks.iconsOnly": return prefs.bookmarksBar
        case "bookmarks.newTabOnly": return prefs.bookmarksBar && !prefs.sideBookmarks
        case "passwords.fill.prove": return prefs.fillsPasswords
        case "passwords.apple.keep": return prefs.applePasswords
        case "toolbar.left", "tabs.compact": return !prefs.sidebar
        case "address.paneToolbars": return prefs.toolbar && prefs.splitView
        case "profiles.oneWindow": return Profiles.shared.several
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return prefs.usesSpaces
        case "spaces.dots", "spaces.plus": return prefs.showsSpaceButtons
        case "spaces.spreadPages": return prefs.usesSpaces && prefs.spreadDoor
        case "tabs.frontBeside", "tabs.newAfterCurrent": return prefs.newTabPlace == .next
        case "newtab.recent", "newtab.arc": return prefs.floatingNewTab
        case "mail.default": return prefs.webmail != .none
        case "links.peek.stays": return prefs.peeksLinks || prefs.pinsPeek
        case "tabs.dropOnto": return prefs.sidebar
        case "tabs.splitRow": return prefs.sidebar && prefs.splitsOnDrop
        case "launcher.key", "launcher.inSearch": return prefs.launcher
        case "pages.capture.copyOnly": return prefs.capturesPages
        case "icloud.erase": return ICloudSync.shared.on
        default: return true
        }
    }

    /// What a dimmed dependent row says instead of its own line, as things
    /// are set now: Transparency and Grain are dimmed for two reasons, and
    /// with Glass off the space's Colour… has no Glass section to send you to.
    @MainActor static func needs(_ item: SettingsItem, _ prefs: Preferences) -> String {
        // Not a `case … where`: its condition would hold for the last name only.
        if ["window.glass.clear", "window.glass.grain"].contains(item.id), !prefs.glass {
            return "Nur mit aktivem Glaseffekt unter „Erscheinungsbild › Fenster“"
        }
        return needs(item)
    }

    /// What a dimmed dependent row says instead of its own line.
    static func needs(_ item: SettingsItem) -> String {
        switch item.id {
        case "pages.dusk": return "Nur wenn Search nicht auf „Hell“ eingestellt ist"
        case "inspector.dark": return "Nur solange Search nicht auf Dunkel eingestellt ist"
        case "toolbar.left", "tabs.compact", "address.width", "window.top": return "Nur bei Tabs am oberen Fensterrand"
        case "bookmarks.extras": return "Nur bei sichtbarer Lesezeichenleiste"
        case "tabs.click": return "Nur mit Titeln in der Seitenleiste oder Tabs oben"
        case "sidebar.roomy", "sidebar.doorsUp", "sidebar.foldButton", "sidebar.narrowIcons": return "Nur mit Titeln in der Seitenleiste"
        case "sidebar.roomy.squares": return "Nur mit Roomier Tabs auf und Titel in der Seitenleiste"
        case "extensions.atAddress": return "Nur mit der Adresse in der Seitenleiste"
        case "address.floatingOnCommand", "address.floatingOnClick": return "Nur bei „Adressleiste immer anzeigen“"
        case "tabs.livePages": return "Nur bei „Gleiche Tabs in allen Fenstern“"
        case "address.paneToolbars": return "Nur mit Split View auf und die Adressleiste über der Seite"
        case "tabs.liquid": return LiquidTab.available ? "Nur mit Titeln in der Seitenleiste oder den Tabs oben" : "Liquid Glass erfordert macOS 26"
        case "window.glass.style": return GlassStyle.liquidAvailable ? "Nur mit aktivem Glaseffekt" : "Liquid Glass erfordert macOS 26"
        case "window.glass.clear", "window.glass.grain": return "Bei aktiven Bereichen im Bereichsmenü unter „Farbe …“"
        case "sidebar.foldIcons", "sidebar.foldStays": return "Nur mit der Seitenleiste eine Seite nach unten und nicht bis zum Rand verborgen"
        case "layout.cardsFullScreen": return "Nur mit den Tabs unten eine Seite und Die Seite als Karte auf"
        case "sidebar.floating": return "Nur bei seitlichen Tabs und randloser Ansicht"
        case "icloud.erase": return "Nur bei aktiver iCloud-Synchronisierung"
        case "tabs.clickKeepsName": return "Nur mit der Adressleiste immer angezeigt, Titel in der Seitenleiste oder Tabs oben und Doppelklick zum Umbenennen"
        case "tabs.clickRenames": return "Nur mit Titeln in der Seitenleiste oder Tabs oben"
        case "profiles.oneWindow": return "Nur mit mehr als einem Profil"
        case "spaces.links", "links.ask", "spaces.buttons", "spaces.spread", "spaces.wrap", "spaces.heading", "pins.sameTab": return "Nur bei aktivierten Bereichen"
        case "spaces.dots", "spaces.plus": return "Nur bei „Eine Taste pro Bereich“"
        case "spaces.spreadPages": return "Nur bei „Alle Bereiche nebeneinander“"
        case "sidebar.player": return "Nur mit Titeln in der Seitenleiste"
        case "tabs.frontBeside", "tabs.newAfterCurrent": return "Nur bei der Tabposition „Nach aktuellem Tab“"
        case "newtab.recent", "newtab.arc": return "Nur bei neuen Tabs im schwebenden Feld"
        case "mail.default": return "Nur mit ausgewähltem Webmail-Dienst für E-Mail-Links"
        case "links.peek.stays": return "Nur bei aktiver Vorschau für Links oder angeheftete Tabs"
        case "tabs.splitRow": return "Nur mit Drop ein Tab auf einen anderen, um sie zu teilen"
        case "launcher.key", "launcher.inSearch": return "Nur bei aktivem Adressfeld für alle Apps"
        case "bookmarks.side": return "Nur mit der Lesezeichenleiste und den Tabs an einer Seite"
        case "pins.folderPeek": return "Nur bei seitlichen Tabs oder aktivierten Tabgruppen"
        case "pins.slash": return "Nur bei aktivierten angehefteten Zeilen"
        default: return "Nur bei seitlichen Tabs"
        }
    }
}

// MARK: - merged controls

/// Tabs: across the top, a column down either side, or that column as
/// icons only. Reads and writes `sidebar` and `sidebar.position`, as the
/// two switches did, and `sidebar.icons`. Icons only keeps the side the
/// column was on.
enum TabsLayout: String, CaseIterable, Identifiable {
    case top, left, right, icons
    var id: String { rawValue }
    var title: String {
        switch self {
        case .top: return "Oben"
        case .left: return "Links"
        case .right: return "Rechts"
        case .icons: return "Nur Symbole"
        }
    }
}

/// Sleep tabs: Never, or how soon. `tabs.sleep` and `tabs.sleep.pace`.
enum SleepChoice: String, CaseIterable, Identifiable {
    case never, later, normal, sooner
    var id: String { rawValue }
    var title: String { self == .never ? "Nie" : pace!.title }
    var pace: SleepPace? { SleepPace(rawValue: rawValue) }
    var detail: String {
        guard let pace else { return "Jeder Tab behält seine Seite, egal wie lange Sie sie verlassen." }
        return pace.detail.replacingOccurrences(of: ".", with: "") + ", a tab rests and wakes when you go back to it."
    }
}

/// Float the video on its own: `float.leave` and `float.away`.
enum FloatOwn: String, CaseIterable, Identifiable {
    case never, tabs, tabsOrApps
    var id: String { rawValue }
    var title: String {
        switch self {
        case .never: return "Nie"
        case .tabs: return "Beim Tabwechsel"
        case .tabsOrApps: return "Tabs oder Apps"
        }
    }
}

/// Auto-play, as Safari's three. `media.sound` and `media.click`.
enum AutoplayChoice: String, CaseIterable, Identifiable {
    case all, muted, never
    var id: String { rawValue }
    var title: String {
        switch self {
        case .all: return "Alle automatisch abspielen"
        case .muted: return "Medien mit Ton stoppen"
        case .never: return "Nie automatisch abspielen"
        }
    }
}

/// Peek at a link: Off, or the click that does it. `links.peek` and
/// `links.peekClick`.
enum PeekChoice: String, CaseIterable, Identifiable {
    case off, shift, optionShift, optionCommand
    var id: String { rawValue }
    var title: String { self == .off ? "Aus" : click!.title }
    var click: PeekClick? { PeekClick(rawValue: rawValue) }
}

extension Preferences {
    var tabsLayout: TabsLayout {
        get { !sidebar ? .top : sideIcons ? .icons : (sidePosition == .right ? .right : .left) }
        set {
            switch newValue {
            case .top:
                sidebar = false
            case .icons:
                sideIcons = true
                sidebar = true
            case .left, .right:
                sidePosition = newValue == .right ? .right : .left
                sideIcons = false
                sidebar = true
            }
        }
    }

    var sleepChoice: SleepChoice {
        get { sleepsTabs ? (SleepChoice(rawValue: sleepPace.rawValue) ?? .normal) : .never }
        set {
            if let pace = newValue.pace { sleepPace = pace; sleepsTabs = true } else { sleepsTabs = false }
        }
    }

    /// Away alone (never seen from the switches, but possible) reads as the
    /// nearest choice that includes it.
    var floatOwn: FloatOwn {
        get { floatsAway ? .tabsOrApps : (floatsOnLeave ? .tabs : .never) }
        set {
            floatsOnLeave = newValue != .never
            floatsAway = newValue == .tabsOrApps
        }
    }

    var pinsKeepSite: Bool {
        get { pinsGoHome || pinsPeek }
        set { pinsGoHome = newValue; pinsPeek = newValue }
    }

    /// Both on (never from Settings, but possible) reads as Never.
    var autoplay: AutoplayChoice {
        get { waitsForPlay ? .never : (playsSound ? .all : .muted) }
        set {
            waitsForPlay = newValue == .never
            playsSound = newValue == .all
        }
    }

    var peekChoice: PeekChoice {
        get { peeksLinks ? (PeekChoice(rawValue: peekClick.rawValue) ?? .shift) : .off }
        set {
            if let click = newValue.click { peekClick = click; peeksLinks = true } else { peeksLinks = false }
        }
    }

    /// Set Up Like Arc: what it turns on, and what was there before, so
    /// Undo can put it back.
    struct ArcSetup {
        /// The three keys the tabs' layout is made of, so Undo puts back
        /// the side and icons a top layout kept underneath.
        var side: (shown: Bool, icons: Bool, position: SidebarPosition)
        var spaces: Bool
        var rows: Bool
        var keep: (home: Bool, peek: Bool)
        var floating: Bool
        /// Arc's habits, added after 1.0.7: tabs that close themselves,
        /// the video that floats out, swipe back closing a link's tab, and
        /// peek. Kept key by key, so Undo puts back the exact choice.
        var life: TabLife
        var float: (leave: Bool, away: Bool)
        var swipeCloses: Bool
        var peek: (on: Bool, click: PeekClick)
    }

    var arcSnapshot: ArcSetup {
        ArcSetup(side: (sidebar, sideIcons, sidePosition), spaces: usesSpaces, rows: listsPins, keep: (pinsGoHome, pinsPeek), floating: floatingNewTab,
                 life: tabLife, float: (floatsOnLeave, floatsAway), swipeCloses: swipeBackCloses, peek: (peeksLinks, peekClick))
    }

    /// Any duration, float or click someone chose counts: Set Up only
    /// turns on what is off, with Arc's own (12 hours, on leaving a tab,
    /// Shift-click), and leaves a choice already made alone.
    var looksLikeArc: Bool {
        tabsLayout == .left && usesSpaces && listsPins && pinsGoHome && pinsPeek && floatingNewTab
            && tabLife != .never && floatOwn != .never && swipeBackCloses && peeksLinks
    }

    /// Turns Arc's way on and says what changed.
    @discardableResult
    func setUpLikeArc() -> [String] {
        var changed: [String] = []
        if tabsLayout != .left { tabsLayout = .left; changed.append("Tabs links") }
        if !usesSpaces { usesSpaces = true; changed.append("Bereiche") }
        if !listsPins { listsPins = true; changed.append("Angeheftete Zeilen") }
        if !(pinsGoHome && pinsPeek) { pinsKeepSite = true; changed.append("Angeheftete Tabs behalten ihre Website") }
        if !floatingNewTab { floatingNewTab = true; changed.append("Neuer Tab im schwebenden Feld") }
        if tabLife == .never { tabLife = .halfDay; changed.append("Tabs schließen nach 12 Stunden") }
        if floatOwn == .never { floatOwn = .tabs; changed.append("Videos automatisch schwebend anzeigen") }
        if !swipeBackCloses { swipeBackCloses = true; changed.append("Zurückwischen schließt den per Link geöffneten Tab") }
        if !peeksLinks { peekChoice = .shift; changed.append("Linkvorschau per ⇧-Klick") }
        return changed
    }

    /// Only what differs is written back, so a key Set Up never touched
    /// stays as unwritten as it was.
    func restore(_ before: ArcSetup) {
        if sidePosition != before.side.position { sidePosition = before.side.position }
        if sideIcons != before.side.icons { sideIcons = before.side.icons }
        if sidebar != before.side.shown { sidebar = before.side.shown }
        if usesSpaces != before.spaces { usesSpaces = before.spaces }
        if listsPins != before.rows { listsPins = before.rows }
        if pinsGoHome != before.keep.home { pinsGoHome = before.keep.home }
        if pinsPeek != before.keep.peek { pinsPeek = before.keep.peek }
        if floatingNewTab != before.floating { floatingNewTab = before.floating }
        if tabLife != before.life { tabLife = before.life }
        if floatsOnLeave != before.float.leave { floatsOnLeave = before.float.leave }
        if floatsAway != before.float.away { floatsAway = before.float.away }
        if swipeBackCloses != before.swipeCloses { swipeBackCloses = before.swipeCloses }
        if peekClick != before.peek.click { peekClick = before.peek.click }
        if peeksLinks != before.peek.on { peeksLinks = before.peek.on }
    }

}

/// Set Up Like Arc, wherever it is offered (Settings, the welcome, after
/// Arc's spaces are brought over): what was there before it, for one Undo
/// shared by all three.
@MainActor
final class LikeArc: ObservableObject {
    static let shared = LikeArc()
    @Published private(set) var before: Preferences.ArcSetup?

    /// Sets it up, keeps what was there, and says what changed.
    @discardableResult
    func setUp(_ prefs: Preferences) -> [String] {
        let was = prefs.arcSnapshot
        let changed = prefs.setUpLikeArc()
        if !changed.isEmpty { before = was }
        return changed
    }

    func undo(_ prefs: Preferences) {
        guard let before else { return }
        prefs.restore(before)
        self.before = nil
    }

    /// Undo is there while it is still set up like Arc: changed by hand
    /// since, there is nothing to undo.
    func undoable(_ prefs: Preferences) -> Bool { before != nil && prefs.looksLikeArc }

    static func said(_ changed: [String]) -> String {
        changed.isEmpty ? "Bereits eingerichtet wie Arc" : "Turned on: " + changed.joined(separator: ", ")
    }
}

// MARK: - for the bench

extension SettingsIndex {
    /// The merged controls as Settings shows them, and the switches whose
    /// defaults changed: what Tests/settings_layout.py reads back.
    @MainActor static func values(_ prefs: Preferences) -> [String: Any] {
        [
            "glyph": prefs.glyph.rawValue,
            "tabs.layout": prefs.tabsLayout.rawValue,
            "tabs.sleep": prefs.sleepChoice.rawValue,
            "float.own": prefs.floatOwn.rawValue,
            "pins.keep": prefs.pinsKeepSite,
            "pins.sameTab": prefs.pinsSameTab,
            "pins.home": prefs.pinsGoHome,
            "pins.peek": prefs.pinsPeek,
            "pins.linksNewTab": prefs.pinLinksOpenTabs,
            "keys.singleNavigation": prefs.singleKeyNavigation,
            "keys.backspaceBack": prefs.backspaceGoesBack,
            "keys.tabLinks": prefs.tabHighlightsLinks,
            "keys.escapeStops": prefs.escapeStopsLoading,
            "media.keepKeys": prefs.keepsMediaKeys,
            "motion.snappySpaces": prefs.snappySpaces,
            "swipe.taps": prefs.swipeTaps,
            "sites.scripts": prefs.userScripts,
            "tabs.newEveryTime": prefs.newTabEveryTime,
            "tabs.newAfterCurrent": prefs.newTabAfterCurrent,
            "links.peek": prefs.peekChoice.rawValue,
            "media.click": prefs.autoplay.rawValue,
            "pages.120": prefs.fastPages.rawValue,
            "swipe.history": prefs.holdsHistory,
            "tabs.address": prefs.showsAddress,
            "tabs.pullRequestStatus": prefs.showsPullRequestStatus,
            "links.show": prefs.showsLinks,
            "float.flicks": prefs.floatFlicks,
            "arc": prefs.looksLikeArc,
            "profiles.oneWindow": prefs.profilesInOneWindow,
            "tabs.privateWindow": prefs.privateTabsInSeparateWindow,
            "tabs.newPrivate": prefs.newTabsArePrivate,
            "tabs.mirror": prefs.mirrorsTabs,
            "tabs.livePages": prefs.movesLivePages,
            "sidebar.slides": prefs.slidesColumn,
            "always": [
                "splitView": prefs.splitView, "tabs.groups": prefs.usesTabGroups,
                "panel.sites": prefs.sitesInPanel, "translate": PageTranslator.enabled,
                "tabs.keepAwake": prefs.keepsSitesAwake, "search.sites": prefs.searchesSites,
                "pins.shared": prefs.sharesPins, "pins.numberBack": prefs.pinNumberGoesBack,
                "switcher.keys": prefs.switcherKeys,
            ],
        ]
    }

    /// A merged control moved as Settings moves it. False for an id or a
    /// value it doesn't know.
    @MainActor static func apply(_ id: String, _ value: Any, to prefs: Preferences) -> Bool {
        switch id {
        case "tabs.layout":
            guard let layout = (value as? String).flatMap(TabsLayout.init) else { return false }
            prefs.tabsLayout = layout
        case "tabs.pullRequestStatus":
            guard let on = value as? Bool else { return false }
            prefs.showsPullRequestStatus = on
        case "tabs.sleep":
            guard let choice = (value as? String).flatMap(SleepChoice.init) else { return false }
            prefs.sleepChoice = choice
        case "float.own":
            guard let choice = (value as? String).flatMap(FloatOwn.init) else { return false }
            prefs.floatOwn = choice
        case "pins.keep":
            guard let on = value as? Bool else { return false }
            prefs.pinsKeepSite = on
        case "tabs.privateWindow":
            guard let on = value as? Bool else { return false }
            prefs.privateTabsInSeparateWindow = on
        case "tabs.newPrivate":
            guard let on = value as? Bool else { return false }
            prefs.newTabsArePrivate = on
        case "tabs.mirror":
            guard let on = value as? Bool else { return false }
            prefs.mirrorsTabs = on
        case "tabs.livePages":
            guard let on = value as? Bool else { return false }
            prefs.movesLivePages = on
        case "pins.sameTab":
            guard let on = value as? Bool else { return false }
            prefs.pinsSameTab = on
        case "pins.folders":
            guard let on = value as? Bool else { return false }
            prefs.pinFolders = on
        case "pins.linksNewTab":
            guard let on = value as? Bool else { return false }
            prefs.pinLinksOpenTabs = on
        case "keys.singleNavigation":
            guard let on = value as? Bool else { return false }
            prefs.singleKeyNavigation = on
        case "keys.backspaceBack":
            guard let on = value as? Bool else { return false }
            prefs.backspaceGoesBack = on
        case "keys.tabLinks":
            guard let on = value as? Bool else { return false }
            prefs.tabHighlightsLinks = on
        case "keys.escapeStops":
            guard let on = value as? Bool else { return false }
            prefs.escapeStopsLoading = on
        case "media.keepKeys":
            guard let on = value as? Bool else { return false }
            prefs.keepsMediaKeys = on
        case "motion.snappySpaces":
            guard let on = value as? Bool else { return false }
            prefs.snappySpaces = on
        case "swipe.taps":
            guard let on = value as? Bool else { return false }
            prefs.swipeTaps = on
        case "sites.scripts":
            guard let on = value as? Bool else { return false }
            prefs.userScripts = on
        case "tabs.newEveryTime":
            guard let on = value as? Bool else { return false }
            prefs.newTabEveryTime = on
        case "tabs.newAfterCurrent":
            guard let on = value as? Bool else { return false }
            prefs.newTabAfterCurrent = on
        case "sidebar.slides":
            guard let on = value as? Bool else { return false }
            prefs.slidesColumn = on
        case "downloads.icons":
            guard let on = value as? Bool else { return false }
            prefs.downloadIcons = on
        case "sidebar.floating":
            guard let on = value as? Bool else { return false }
            prefs.floatingColumn = on
        case "window.lightsFullScreen":
            guard let on = value as? Bool else { return false }
            prefs.lightsInFullScreen = on
        case "window.menuBarOver":
            guard let on = value as? Bool else { return false }
            prefs.menuBarOverPage = on
        case "profiles.oneWindow":
            guard let on = value as? Bool else { return false }
            prefs.profilesInOneWindow = on
        case "links.peek":
            guard let choice = (value as? String).flatMap(PeekChoice.init) else { return false }
            prefs.peekChoice = choice
        case "media.click":
            guard let choice = (value as? String).flatMap(AutoplayChoice.init) else { return false }
            prefs.autoplay = choice
        case "arc.setup":
            LikeArc.shared.setUp(prefs)
        case "arc.undo":
            LikeArc.shared.undo(prefs)
        default:
            return false
        }
        return true
    }

    static func describe(_ item: SettingsItem) -> [String: Any] {
        ["id": item.id, "page": item.page.rawValue, "group": item.group,
         "groupTitle": group(item.group)?.title ?? "", "title": item.title, "detail": item.detail,
         "keys": item.keys, "findOnly": item.findOnly, "note": item.kind == .note,
         "parent": item.parent ?? "", "advanced": item.advanced, "within": item.within ?? ""]
    }
}
