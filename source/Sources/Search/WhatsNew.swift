import SwiftUI

// What's new, once, after an update.
//
// The first time a newer version opens, a small calm card says how many
// new features and changes and how many fixes it brought, with one button
// to Settings › What's New and a Close (27 Nov 2026: a list of switches
// to decide on was stressful, a reply on X). Every new setting keeps its
// default, so nobody has to decide anything. Closed, it doesn't come back
// for that version. Not after a fresh install: the welcome is for that.
// Every version's notes are in Settings › About › What's New…
//
// Settings › What's New, at the top of its sections, lists the settings
// the last update added or changed, each its live row, and a short line
// for each notable change with no setting; a dot on it until it's opened.
//
// A release edits `releases` (its counts from CHANGELOG, its SettingsIndex
// ids and lines; WhatsNewTests checks them) and `notes` (what it brought).
// `toggles` is the older record of every switch that came off by default,
// version by version; the card no longer shows it.

enum WhatsNew {
    /// A switch the card offers: the same setting as in Settings.
    struct Toggle {
        let title: String
        let detail: String
        /// The version it came in.
        let since: String
        let get: @MainActor (Preferences) -> Bool
        let set: @MainActor (Preferences, Bool) -> Void
        /// Whether it can do anything now: a switch that needs another one
        /// on stays off the card until it is.
        var shown: @MainActor (Preferences) -> Bool = { _ in true }
        /// First on every card while it is off, whatever its version.
        var lead = false
        /// Its row in Settings (SettingsIndex), for What's New's Worth a look.
        var settingsID: String? = nil
    }

    /// A version that has a card.
    struct Release {
        let version: String
        /// Its CHANGELOG section's lines under Added and Changed, and under
        /// Fixed: the card's one sentence (WhatsNewTests holds them to the
        /// CHANGELOG). Nil until the version has its section.
        var changes: Int? = nil
        var fixes: Int? = nil
        /// Settings › What's New: the SettingsIndex rows it added or
        /// changed, each drawn as its live row, in this order.
        var settings: [String] = []
        /// And a short line for each notable change with no setting.
        var lines: [String] = []
        /// What the card and Settings › What's New open with: four to six
        /// things the person will notice, each a symbol, a short title and
        /// one plain sentence (WhatsNewTests holds the count and the symbols).
        var highlights: [Highlight] = []
    }

    /// One thing a release changed, in the user's words.
    struct Highlight: Equatable {
        let symbol: String
        let title: String
        let text: String
    }

    /// Every switch worth meeting, the leading ones first, then oldest
    /// last. The card shows the leading ones still off, this version's, and
    /// the older ones still off. Only switches that are off unless turned
    /// on: the ones on for everyone who never touched them since 25 Nov 2026
    /// (HTTPS first, video keys, smooth wheel, the loading line, unread
    /// counts, swipe back closes, Home tiles, site styles, commands, Capture,
    /// pin folders) left the card then, so turning one off isn't asked about
    /// again.
    static let toggles: [Toggle] = [
        // Leading, in this order (see the top of this file).
        Toggle(title: "Mit iCloud synchronisieren", detail: "Ihre Tabs, Pins und Bereiche auf Ihrem iPhone und Ihren anderen Macs, Ende-zu-Ende verschlüsselt.",
               since: "1.0.16", get: { _ in ICloudSync.shared.on },
               set: { _, on in on ? ICloudSync.shared.turnOnOrWait() : ICloudSync.shared.turnOff() },
               lead: true, settingsID: "icloud"),
        Toggle(title: "Handoff für dein iPhone", detail: "Die Seite vorne erscheint im App-Switcher Ihres iPhone und iPad.",
               since: "1.0.16", get: { $0.handoff }, set: { $0.handoff = $1 }, lead: true, settingsID: "handoff"),
    ] + (AI.shipped ? [
        Toggle(title: "KI auf Webseiten", detail: "Fassen Sie eine Seite zusammen oder fragen Sie danach. Wählen Sie, wo es läuft in Einstellungen › AI.",
               since: "1.0.5", get: { $0.ai }, set: { $0.ai = $1 }),
    ] : []) + [
        Toggle(title: "Auch mit ⌘T nach dem aktuellen Tab öffnen", detail: "Ist „Nach dem aktuellen Tab“ eingestellt, öffnet auch ⌘T den neuen Tab direkt hinter dem aktiven Tab.",
               since: "1.0.27", get: { $0.newTabAfterCurrent }, set: { $0.newTabAfterCurrent = $1 },
               shown: { $0.newTabPlace == .next }, settingsID: "tabs.newAfterCurrent"),

        Toggle(title: "Fenstertasten neben den Tabs im Vollbild", detail: "Schließen und lassen Sie den Vollbildbildschirm, ohne dass der Zeiger nach oben geht.",
               since: "1.0.25", get: { $0.lightsInFullScreen }, set: { $0.lightsInFullScreen = $1 }, settingsID: "window.lightsFullScreen"),

        Toggle(title: "Ausgeblendete Seitenleiste als Karte einblenden", detail: "Rand zu rand, die spalte kommt über die seite als gerundete karte heraus.",
               since: "1.0.25", get: { $0.floatingColumn }, set: { $0.floatingColumn = $1 },
               shown: { $0.sidebar && !$0.cards }, settingsID: "sidebar.floating"),

        Toggle(title: "Abweichende Seite mit Schrägstrich kennzeichnen", detail: "Wie in Arc folgen auf das Symbol ein Schrägstrich und der Name der aktuellen Seite.",
               since: "1.0.25", get: { $0.pinSlash }, set: { $0.pinSlash = $1 },
               shown: { $0.sidebar && $0.listsPins }, settingsID: "pins.slash"),

        Toggle(title: "Vorschau beim Zeigen auf Tabs", detail: "Die Kartenpins zeigen, auch für jeden Tab in der Seitenleiste.",
               since: "1.0.25", get: { $0.tabPreviews }, set: { $0.tabPreviews = $1 },
               shown: { $0.sidebar }, settingsID: "tabs.preview"),

        Toggle(title: "Beim Aufräumen aktuellen Tab behalten", detail: "Der erste Klick hält den Tab auf dem Bildschirm und alle Tabs, die Sie ausgewählt haben.",
               since: "1.0.25", get: { $0.clearKeepsFront }, set: { $0.clearKeepsFront = $1 }, settingsID: "tabs.clearKeepsFront"),

        Toggle(title: "Mit ⌘T immer einen weiteren Tab öffnen", detail: "Auch mit einem leeren neuen Tab bereits geöffnet, wie in Safari.",
               since: "1.0.25", get: { $0.newTabEveryTime }, set: { $0.newTabEveryTime = $1 }),

        Toggle(title: "Laden mit Esc abbrechen", detail: "Sobald nichts anderes für Escape verfügbar ist, wie in Safari.",
               since: "1.0.25", get: { $0.escapeStopsLoading }, set: { $0.escapeStopsLoading = $1 }),

        Toggle(title: "Mit Tabulatortaste alle Seitenelemente auswählen", detail: "Tab geht auch zu jedem Link, nicht nur zu Feldern und Schaltflächen, wie in Safari.",
               since: "1.0.25", get: { $0.tabHighlightsLinks }, set: { $0.tabHighlightsLinks = $1 }),

        Toggle(title: "In Search gespeicherte Karten und Adressen", detail: "Unter den Kästchen einer Kasse nach Touch ID. Der Sicherheitscode wird nie beibehalten.",
               since: "1.0.25", get: { $0.fillsCards }, set: { prefs, on in if !on || CardKeeper.usable { prefs.fillsCards = on } },
               settingsID: "cards.fill"),

        Toggle(title: "Medientasten dem pausierten Tab zugeordnet lassen", detail: "Die Spieltaste und die AirPods bleiben mit dem Tab, den Sie angehalten haben, mit Search im Hintergrund.",
               since: "1.0.25", get: { $0.keepsMediaKeys }, set: { $0.keepsMediaKeys = $1 }, settingsID: "media.keepKeys"),

        Toggle(title: "Seiten mit automatischem Speichern ruhen lassen", detail: "Google Docs, Sheets und Slides schlafen wie andere Tabs, sogar mit etwas eingegeben.",
               since: "1.0.25", get: { $0.sleepsSelfSaving }, set: { $0.sleepsSelfSaving = $1 }),

        Toggle(title: "Schließtaste in der Symbolmitte", detail: "Mit nur Symbolen, ein großes x auf dem Tab sind Sie auf, sobald der Zeiger darüber ist.",
               since: "1.0.25", get: { $0.iconCrossInMiddle }, set: { $0.iconCrossInMiddle = $1 },
               shown: { $0.sidebar && $0.sideIcons }, settingsID: "sidebar.icons.crossMiddle"),

        Toggle(title: "Adressfeld in allen Apps, auch in Search", detail: "Ihr Schlüssel bringt das gleiche schwimmende Feld mit Search vor.",
               since: "1.0.25", get: { $0.launcherInSearch }, set: { $0.launcherInSearch = $1 },
               shown: { $0.launcher && $0.launcherKey != nil }, settingsID: "launcher.inSearch"),

        Toggle(title: "Adressleiste über der Seite", detail: "Mit den Tabs auf einer Seite, die Adresse in einer Reihe von seinen eigenen über die Seite oben, wie in Chrome.",
               since: "1.0.23", get: { $0.addressPlace == .page }, set: { $0.addressPlace = $1 ? .page : .side },
               shown: { $0.addressLine && $0.sidebar }),

        Toggle(title: "Vorschau eingeklappter Ordner", detail: "Legen Sie den Zeiger auf einem gefalteten Pin-Ordner für eine Liste seiner Seiten; ein Klick öffnet einen.",
               since: "1.0.23", get: { $0.pinFolderPeek }, set: { $0.pinFolderPeek = $1 },
               shown: { $0.sidebar && $0.listsPins && $0.pinFolders }),

        Toggle(title: "Kreuz in angehefteter Zeile löst den Pin", detail: "Das Kreuz nimmt den Pin und seine Seite mit einem Klick weg; ⇧⌘T bringt die Seite zurück.",
               since: "1.0.23", get: { $0.pinCrossDeletes }, set: { $0.pinCrossDeletes = $1 },
               shown: { $0.sidebar && $0.listsPins }),

        Toggle(title: "Doppelklick neben Tabs wie in der Titelleiste", detail: "Zoom, minimieren oder nichts, wie macOS sagt, anstelle eines neuen Tabs.",
               since: "1.0.23", get: { $0.tabRowDoubleClickLikeTitleBar }, set: { $0.tabRowDoubleClickLikeTitleBar = $1 }),

        Toggle(title: "Ladefortschritt am oberen Seitenrand", detail: "Eine dünne Linie zeigt an, wie weit eine Seite geladen ist.",
               since: "1.0.23", get: { $0.showsLoadingLine }, set: { $0.showsLoadingLine = $1 }),

        Toggle(title: "Website-Kacheln im neuen Tab", detail: "Kleine Chips Ihrer Websites unter dem Adressfeld; fügen Sie hinzu, bearbeiten und verschieben Sie sie direkt dort.",
               since: "1.0.22", get: { $0.homeTiles }, set: { $0.homeTiles = $1 }),

        Toggle(title: "Screenshots in Downloads", detail: "Ein Screenshot, den Sie machen, wird oben in der Download-Liste angezeigt, bereit, auf eine Seite zu ziehen.",
               since: "1.0.22", get: { $0.screenshotsInDownloads }, set: { $0.screenshotsInDownloads = $1 }),

        Toggle(title: "Aufnahmen nur in die Zwischenablage kopieren", detail: "Capture... stellt das Bild auf die Zwischenablage und speichert kein PNG in Ihrem Download-Ordner.",
               since: "1.0.22", get: { $0.copiesCapturesOnly }, set: { $0.copiesCapturesOnly = $1 }),

        Toggle(title: "Elemente verschieben und skalieren", detail: "Ziehen Sie, was skizziert ist, um es zu verschieben, oder seine rechte oder untere Kante, um die Größe zu ändern, für die Website behalten.",
               since: "1.0.22", get: { $0.hidingShapes }, set: { $0.hidingShapes = $1 }),

        Toggle(title: "Bedienelemente über geteilten Seiten", detail: "Eine kleine Kapsel auf der Seite unter dem Zeiger: Bewegen Sie sie nach links oder rechts, nehmen Sie sie heraus oder schließen Sie sie.",
               since: "1.0.22", get: { $0.splitControls }, set: { $0.splitControls = $1 }),

        Toggle(title: "Downloads animieren", detail: "Ein neuer download gleitet in den download-button, und ein check zeigt an, sobald er drin ist.",
               since: "1.0.22", get: { $0.animatesDownloads }, set: { $0.animatesDownloads = $1 }),

        Toggle(title: "Mit Doppelklick umbenennen", detail: "Klicken Sie auf den Tab, auf dem Sie sich befinden, um ihn umzubenennen, wie es Rename im Menü tut, anstatt seine Adresse zu bearbeiten.",
               since: "1.0.22", get: { $0.tabClickRenames }, set: { $0.tabClickRenames = $1 },
               shown: { !$0.iconColumn }),

        Toggle(title: "Mit Rückschritttaste zurückgehen", detail: "⌫ geht eine Seite zurück und ⇧⌫ vorwärts, wenn Sie kein Feld eingeben.",
               since: "1.0.21", get: { $0.backspaceGoesBack }, set: { $0.backspaceGoesBack = $1 }),

        Toggle(title: "Mit Eingabetaste ersten Vorschlag übernehmen", detail: "Die Rückkehr geht an die Stelle oben auf der Liste des Feldes, während Sie eingeben, wie in Arcs Kommandoleiste; ↑ lässt sie los.",
               since: "1.0.21", get: { $0.returnTakesTop }, set: { $0.returnTakesTop = $1 }),

        Toggle(title: "Links aus angehefteten Tabs in neuem Tab öffnen", detail: "Ein Link, der in einem angehefteten Tab geklickt wird, öffnet sich in einem eigenen Tab und der Pin bleibt auf seiner Seite.",
               since: "1.0.20", get: { $0.pinLinksOpenTabs }, set: { $0.pinLinksOpenTabs = $1 }),

        Toggle(title: "Fenster nach dem letzten Tab offen lassen", detail: "⌘W auf der letzten, leeren Tab lässt es dort, wie in Arc; ⇧⌘W schließt immer noch das Fenster.",
               since: "1.0.20", get: { $0.keepWindowAfterLast }, set: { $0.keepWindowAfterLast = $1 }),

        Toggle(title: "Beim Klick auf den aktuellen Tab Titel beibehalten", detail: "Mit der immer angezeigten Adressleiste wird die Adresse dort oder mit ⌘L bearbeitet.",
               since: "1.0.20", get: { $0.tabClickKeepsName }, set: { $0.tabClickKeepsName = $1 },
               shown: { $0.addressLine && !$0.iconColumn && !$0.tabClickRenames }),

        Toggle(title: "Rollbalken ausblenden", detail: "Dünne Balken über der Seite, die auftauchen, wenn sie scrollt und verblasst, wenn sie aufhört, sogar mit einer Maus.",
               since: "1.0.20", get: { $0.scrollbarsFade }, set: { $0.scrollbarsFade = $1 }),

        Toggle(title: "Lesezeichenleiste nur auf neuen Tabs", detail: "Die Lesezeichenleiste über einem neuen Tab nur, weg einmal eine Seite öffnet, wie in Chrome und Edge.",
               since: "1.0.20", get: { $0.bookmarksNewTabOnly }, set: { $0.bookmarksNewTabOnly = $1 },
               shown: { $0.bookmarksBar && !$0.sideBookmarks }),

        Toggle(title: "Lesezeichenleiste in der Seitenleiste", detail: "Die Lesezeichenleiste oben in der Seitenleiste, in jedem Raum, seine Ordner öffnen sich inline.",
               since: "1.0.19", get: { $0.bookmarksInSidebar }, set: { $0.bookmarksInSidebar = $1 }),
        Toggle(title: "Eingabefeld in der Fenstermitte", detail: "⌘Ts und ⌘Ls Feld zentriert auf dem Fenster und höher oben, wie in Arc.",
               since: "1.0.19", get: { $0.fieldOnWindow }, set: { $0.fieldOnWindow = $1 }),
        Toggle(title: "Touch ID vor dem Ausfüllen eines Passworts", detail: "Touch ID oder das Passwort Ihres Mac, bevor ein gespeichertes Passwort in eine Seite gelangt.",
               since: "1.0.19", get: { $0.asksBeforeFilling }, set: { $0.asksBeforeFilling = $1 }),
        Toggle(title: "Nur Symbole in der Lesezeichenleiste", detail: "Jedes Lesezeichen markiert das Icon seiner Website, seinen Namen auf dem Schwebeweg. Die Ordner behalten ihre Namen.",
               since: "1.0.19", get: { $0.bookmarksIconsOnly }, set: { $0.bookmarksIconsOnly = $1 },
               shown: { $0.bookmarksBar }),

        Toggle(title: "Taste für Seitenleiste", detail: "Neben den Tasten des Fensters verbirgt es die Seitenleiste wie ⌘S.",
               since: "1.0.18", get: { $0.foldButton }, set: { $0.foldButton = $1 }),
        Toggle(title: "Offene Tabs mit ⌘T finden", detail: "Wenn Sie das Feld von ⌘T eingeben, steht eine passende offene Tab oder Pin an erster Stelle.",
               since: "1.0.17", get: { $0.arcTabPopup }, set: { $0.arcTabPopup = $1 },
               shown: { $0.floatingNewTab }),
        Toggle(title: "Eine Taste pro Bereich", detail: "Alle Bereiche direkt neben den Lesezeichen.",
               since: "1.0.17", get: { $0.spaceButtons }, set: { $0.spaceButtons = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "Adressleiste immer anzeigen", detail: "Die vollständige Adresse der Seite bleibt in Sicht, um einzugeben.",
               since: "1.0.16", get: { $0.addressLine }, set: { $0.addressLine = $1 }),
        Toggle(title: "Glasfenster", detail: "Die Seitenleiste und der Rand des Fensters als gefrorenes Glas über Ihrem Desktop.",
               since: "1.0.16", get: { $0.glass }, set: { $0.glass = $1 }),
        Toggle(title: "Tasten oben", detail: "Die unteren Tasten der Seitenleiste neben dem Zurück, Vorwärts und Neuladen.",
               since: "1.0.16", get: { $0.doorsUp }, set: { $0.doorsUp = $1 }),
        Toggle(title: "Vor dem Öffnen eines Links nach dem Bereich fragen", detail: "Für Links von anderen Apps.",
               since: "1.0.16", get: { $0.asksSpaceForLinks }, set: { $0.asksSpaceForLinks = $1 }),
        Toggle(title: "Ruhende Tabs abdunkeln", detail: "Ein Tab, der in den Schlaf gelegt wird, verblasst, bis Sie wieder dazu kommen.",
               since: "1.0.16", get: { $0.dimsSleepingTabs }, set: { $0.dimsSleepingTabs = $1 }),
        Toggle(title: "Kontrastreiche Tabtitel", detail: "Tabtitel in Schwarz oder Weiß.",
               since: "1.0.16", get: { $0.highContrastText }, set: { $0.highContrastText = $1 }),

        Toggle(title: "Mit ⌘1 bis ⌘9 den Bereich wechseln", detail: "Wie in Arc wechselst du mit ⌃1–⌃9 zwischen Tabs.",
               since: "1.0.15", get: { $0.spacesOnCommand }, set: { $0.spacesOnCommand = $1 },
               shown: { $0.usesSpaces }),
        Toggle(title: "Gleiche Tabs in allen Fenstern", detail: "Jedes Fenster listet die gleichen offenen Tabs auf, wie es in der Sidebar von Arc der Fall ist.",
               since: "1.0.15", get: { $0.mirrorsTabs }, set: { $0.mirrorsTabs = $1 }),
        Toggle(title: "Mit ⌥-Klick Link in geteilter Ansicht öffnen", detail: "Neben der Seite, die du liest.",
               since: "1.0.15", get: { $0.optionClickSplits }, set: { $0.optionClickSplits = $1 }),
        Toggle(title: "Seitenleiste gleitend einblenden", detail: "Sanftes Einblenden der Seitenleiste mit ⌘S.",
               since: "1.0.15", get: { $0.slidesColumn }, set: { $0.slidesColumn = $1 }),

        Toggle(title: "Kartenansicht im Vollbild beibehalten", detail: "Die Seite behält ihren Raum und abgerundete Ecken, wenn das Fenster den Bildschirm füllt.",
               since: "1.0.14", get: { $0.cardsInFullScreen }, set: { $0.cardsInFullScreen = $1 },
               shown: { $0.sidebar && $0.cards }),
        Toggle(title: "Mit ⌘-Klick auf einen Pin neuen Tab öffnen", detail: "Wie in Arc, oder nimmt eine Seite, die weg in die losen Tabs wanderte.",
               since: "1.0.14", get: { $0.pinCommandOpensTab }, set: { $0.pinCommandOpensTab = $1 }),

        Toggle(title: "Links einem Bereich zuweisen", detail: "Links zu den von Ihnen ausgewählten Websites öffnen sich in ihrem Bereich mit ihren Anmeldungen, wie in Arc.",
               since: "1.0.11", get: { $0.sendsLinksToSpaces }, set: { $0.sendsLinksToSpaces = $1 },
               shown: { $0.usesSpaces }),

        Toggle(title: "Profile in einem Fenster", detail: "Ein raum eines anderen profils öffnet sich im selben fenster mit den anmeldungen dieses profils wie in arc.",
               since: "1.0.9", get: { $0.profilesInOneWindow }, set: { $0.profilesInOneWindow = $1 }),

        Toggle(title: "Nach dem Schließen zum vorherigen Tab", detail: "Das Schließen des Tabs, auf dem Sie sich befinden, führt Sie zu dem Tab, auf dem Sie vorher waren, wie ⌃Tab es tun würde.",
               since: "1.0.8", get: { $0.closeGoesBack }, set: { $0.closeGoesBack = $1 }),

        Toggle(title: "Deine Apple-Passwörter", detail: "Beim Anmelden erscheinen Konten aus Apples App „Passwörter“ unter dem Eingabefeld. Ein Code vom Mac bestätigt die Verbindung.",
               since: "1.0.7", get: { $0.applePasswords }, set: { $0.applePasswords = $1 }),
        Toggle(title: "Vor dem Beenden nachfragen", detail: "Q fragt zuerst, also schließt ein schein nicht jedes fenster.",
               since: "1.0.7", get: { $0.confirmsQuit }, set: { $0.confirmsQuit = $1 }),
        Toggle(title: "Tab-Nummern während ⌘ gehalten wird", detail: "Zeigt, welchen Tab ⌘1–⌘9 auswählt.",
               since: "1.0.7", get: { $0.showsTabShortcuts }, set: { $0.showsTabShortcuts = $1 }),
        Toggle(title: "Seitenleiste nur mit Symbolen", detail: "Die Tabs als Symbole an der Seite, nichts, was unter dem Zeiger wächst.",
               since: "1.0.7", get: { $0.sideIcons }, set: { $0.sideIcons = $1 }),
        Toggle(title: "Vollbild mit zweimal Esc beenden", detail: "Ein Escape bleibt bei der Seite, ein zweiter lässt den Vollbildbildschirm.",
               since: "1.0.7", get: { $0.escapeTwice }, set: { $0.escapeTwice = $1 }),

        Toggle(title: "Suchvorschläge der Suchmaschine", detail: "Die Suchmaschine erhält während der Eingabe den Suchtext und liefert passende Vorschläge. In privaten Tabs bleibt diese Funktion aus.",
               since: "1.0.6", get: { $0.engineSuggests }, set: { $0.engineSuggests = $1 }),
        Toggle(title: "Helle Seiten abdunkeln", detail: "Während Search dunkel ist, sind Seiten ohne eigenes dunkles Aussehen abgedunkelt.",
               since: "1.0.6", get: { $0.darkensPages }, set: { $0.darkensPages = $1 }),
        Toggle(title: "Mehr Platz für Tabs", detail: "Höhere Reihen, größere Titel und größere angeheftete Quadrate in der Seitenleiste.",
               since: "1.0.6", get: { $0.roomyTabs }, set: { $0.roomyTabs = $1 }),
        Toggle(title: "Neue Tabs im schwebenden Feld", detail: "⌘T hebt das Adressfeld über der Seite, auf der Sie sich befinden, wie in Arc.",
               since: "1.0.6", get: { $0.floatingNewTab }, set: { $0.floatingNewTab = $1 }),

        Toggle(title: "Angeheftete Zeilen", detail: "Pins als Reihen mit ihren Namen, unter den Quadraten, wie in Arc. Rechtsklicken Sie auf einen Tab, um es als Zeile zu pinnen.",
               since: "1.0.5", get: { $0.listsPins }, set: { $0.listsPins = $1 }),
        Toggle(title: "Mit neuem Fenster starten", detail: "Ihre angehefteten Tabs, Tabgruppen und benannten Tabs und keine der anderen des letzten Mals.",
               since: "1.0.5", get: { $0.startsFresh }, set: { $0.startsFresh = $1 }),

        Toggle(title: "Seitenleiste rechts", detail: "Tabs am rechten Fensterrand.",
               since: "1.0.4", get: { $0.sidebar && $0.sidePosition == .right },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sidePosition = on ? .right : .left
               }),
        Toggle(title: "Videos warten auf einen Klick", detail: "Videos beginnen nicht von selbst, auch ohne Ton.",
               since: "1.0.4", get: { $0.waitsForPlay }, set: { $0.waitsForPlay = $1 }),
        Toggle(title: "Downloadtaste immer anzeigen", detail: "Ihre Downloads einen Klick entfernt, neben den anderen Buttons.",
               since: "1.0.4", get: { $0.alwaysShowsDownloads }, set: { $0.alwaysShowsDownloads = $1 }),

        Toggle(title: "Bereiche", detail: "Separate Tabs mit jeweils eigenen Anmeldungen. ⌃1–⌃9 zum Umschalten.",
               since: "1.0.1", get: { $0.usesSpaces }, set: { $0.usesSpaces = $1 }),
        Toggle(title: "Automatisch ausgeblendete Seitenleiste", detail: "Die Seite nimmt das ganze Fenster; die Tabs kommen am Rand heraus.",
               since: "1.0.1", get: { $0.sidebar && $0.sideHides },
               set: { prefs, on in
                   if on { prefs.sidebar = true }
                   prefs.sideHides = on
               }),
        Toggle(title: "Lesezeichenleiste", detail: "Deine Lesezeichen in einer Zeile über der Seite.",
               since: "1.0.2", get: { $0.bookmarksBar }, set: { $0.bookmarksBar = $1 }),
        Toggle(title: "Video beim App-Wechsel schwebend anzeigen", detail: "Ein abspielendes Video folgt Ihnen in ein kleines Fenster.",
               since: "1.0.2", get: { $0.floatsAway }, set: { prefs, on in if on { prefs.floatOwn = .tabsOrApps } else { prefs.floatsAway = false } }),
        Toggle(title: "Seiten mit 120 Hz", detail: "Glatteres scrollen und animationen auf bildschirmen, die können. Verwendet mehr Batterie.",
               since: "1.0.2", get: { $0.fastPages != .never }, set: { $0.fastPages = $1 ? .onPower : .never }),
        Toggle(title: "Mit der mittleren Maustaste scrollen", detail: "Wie unter Windows genügt ein Klick auf das Mausrad. Anschließend lässt sich durch Bewegen der Maus scrollen.",
               since: "1.0.3", get: { $0.autoScroll }, set: { $0.autoScroll = $1 }),
    ]

    /// Newest first. A release fills in its counts, settings and lines.
    static let releases: [Release] = [
        Release(version: "1.0.29", changes: 0, fixes: 3,
                settings: [],
                lines: [
                    "Die Lesezeichenleiste befindet sich wieder unter den Tabs oben.",
                    "Wenn nur die Site in der Adressleiste ist, bleibt die Site in der Mitte.",
                ],
                highlights: [
                    Highlight(symbol: "bookmark", title: "Lesezeichenleiste wieder am richtigen Platz",
                              text: "Mit den Tabs über der Oberseite sitzt die Lesezeichenleiste wieder unter ihnen, anstatt sie zu bedecken."),
                    Highlight(symbol: "macwindow", title: "Auch im Vollbild",
                              text: "Die Tabs und die Schaltflächen des Fensters bleiben anklickbar, in einem Fenster und im Vollbild."),
                    Highlight(symbol: "text.aligncenter", title: "Die Website bleibt zentriert",
                              text: "Wenn nur die Site in der Adressleiste angezeigt wird, rutscht die Site nicht mehr nach rechts oder wird abgeschnitten."),
                    Highlight(symbol: "heart", title: "Danke",
                              text: "An alle, die über die Lesezeichenleiste geschrieben und einen Fix geschickt haben."),
                ]),
        Release(version: "1.0.28", changes: 5, fixes: 3,
                settings: ["tabs.closeGroupedTabs"],
                lines: [
                    "Search öffnet sich wieder auf macOS 14 Sonoma.",
                    "⌘Return im Feld von ⌘T öffnet genau das, was Sie eingegeben haben.",
                    "View › Websitedaten löschen und neu laden ... löscht die Website, auf der Sie sich befinden, nachdem Sie gefragt haben.",
                    "Das + nach dem letzten Leerzeichen kann ausgeschaltet werden.",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "Zurück zu macOS 14",
                              text: "Search öffnet sich wieder auf macOS 14 Sonoma, wo 1.0.25 bis 1.0.27 beim Start gestoppt wurden."),
                    Highlight(symbol: "arrow.clockwise", title: "Website-Daten löschen und neu laden",
                              text: "Im Menü Ansicht: Cookies, Speicherung und Cache der Website nach Abfrage."),
                    Highlight(symbol: "return", title: "Genau deine Eingabe",
                              text: "⌘Return im Feld von ⌘T öffnet Ihre Adresse oder Suche als eingegeben, in einem neuen Tab."),
                    Highlight(symbol: "square.stack", title: "Einmal ⌘W für die ganze Gruppe",
                              text: "Ausschalten, bis Sie es in Einstellungen › Tabs: ⌘W schließt gruppierte Tabs in einem Drücker."),
                ]),
        Release(version: "1.0.27", changes: 34, fixes: 47,
                settings: ["address.siteOnly", "address.paneToolbars", "address.floatingOnCommand", "address.floatingOnClick",
                           "tabs.newAfterCurrent", "tabs.livePages", "spaces.heading", "spaces.wrap", "motion.snappySpaces",
                           "keys.singleNavigation", "tabs.pullRequestStatus", "markdown.local"],
                lines: [
                    "Split View stapelt auch Seiten übereinander, bis zu vier in jedem Mix, wie in Arc.",
                    "View › Show Toolbar stellt die Adresse über der Seite.",
                    "Ein + nach dem letzten Space-Button erstellt einen neuen Space, und die Anmeldeinformationen eines Spaces können sich ändern, nachdem er erstellt wurde.",
                    "Auto-play bietet Safari drei Möglichkeiten, und Pop-unders werden mit Block Ads und Trackers abgelehnt.",
                    "Datei › Verlauf exportieren ... und Verlauf löschen ... für einen Zeitraum.",
                ],
                highlights: [
                    Highlight(symbol: "rectangle.split.2x2", title: "Geteilte Ansicht wie in Arc",
                              text: "Lassen Sie einen Tab auf der oberen oder unteren Kante einer Seite fallen, um sie zu stapeln, bis zu vier Seiten in einem beliebigen Mix."),
                    Highlight(symbol: "menubar.rectangle", title: "Eine Adressleiste über der Seite",
                              text: "Ansicht › Symbolleiste anzeigen, wobei nur die Website angezeigt wird und eine Symbolleiste auf jeder Seite eines Splits angezeigt wird, wenn Sie möchten."),
                    Highlight(symbol: "play.rectangle", title: "Auto-Play wie in Safari",
                              text: "Alle zulassen, Medien mit Sound oder nie stoppen, in Einstellungen › Allgemein."),
                    Highlight(symbol: "hand.raised", title: "Keine Werbung in Hintergrundfenstern",
                              text: "Mit Block Ads und Trackern öffnet ein erster Klick eine Anzeige in einem neuen Tab nicht mehr."),
                    Highlight(symbol: "puzzlepiece.extension", title: "Erweiterungen bleiben aktuell",
                              text: "LastPass und Proton Pass bleiben angemeldet, und Alle Seiten laufen nicht mehr oft Skripte."),
                ]),
        Release(version: "1.0.26", changes: 8, fixes: 16,
                settings: ["spaces.dots", "tabs.sleep.dimWaitingPins"],
                lines: [
                    "Downloads sind jedes Profil eigen, mit einem Ordner Speichern für jedes Profil.",
                    "Mit ⌥⇧ und einem Klick lässt sich ein Hintergrundtab in den Ruhezustand versetzen, ohne ihn zu öffnen.",
                    "Ziehen Sie die Taste eines Spaces entlang der Zeile, um die Bereiche in eine andere Reihenfolge zu bringen.",
                    "Lassen Sie eine Besprechungsseite immer ihre App öffnen, in der Frage Open App.",
                    "Ein Ring zeigt, wie weit ein Swipe für einen neuen Raum gehen muss.",
                ],
                highlights: [
                    Highlight(symbol: "checkmark.shield", title: "Keine unerwarteten Programmabbrüche mehr unter macOS 15",
                              text: "Das Öffnen, Ändern oder Schließen von Tabs beendet Search unter macOS 15 nicht mehr."),
                    Highlight(symbol: "arrow.down.circle", title: "Downloads nach Profil",
                              text: "Jedes Profil hat seine eigene Downloads-Liste und einen eigenen Ordner Speichern."),
                    Highlight(symbol: "circle.grid.2x1", title: "Bereiche als Punkte",
                              text: "Andere Bereiche als kleine Punkte am Fuß der Seitenleiste und ein Raumknopf gezogen, um neu zu ordnen."),
                    Highlight(symbol: "moon.zzz", title: "Ungeöffnete Tabs ruhen lassen",
                              text: "Klicken Sie auf einen Tab im Hintergrund, um ihn einzuschlafen."),
                    Highlight(symbol: "puzzlepiece.extension", title: "Erweiterungen bleiben aktuell",
                              text: "Der Wechsel von Bereichen mit vielen Pins hängt nicht mehr, und iCloud.com hält Sie bei Hide My Email angemeldet."),
                ]),
        Release(version: "1.0.25", changes: 44, fixes: 85,
                settings: ["window.menuBarOver", "window.lightsFullScreen", "sidebar.floating", "tabs.preview",
                           "keys.tabLinks", "swipe.taps", "keys.escapeStops", "tabs.newEveryTime", "tabs.newPrivate",
                           "newtab.high", "tabs.clearKeepsFront", "tabs.keysLeaveOutPins", "pins.slash", "pins.colours",
                           "pins.sameTab", "spaces.spreadPages", "sidebar.icons.crossMiddle", "tabs.liquid.pins",
                           "tabs.sleep.selfSaving", "downloads.icons", "media.keepKeys", "launcher.inSearch",
                           "cards.fill", "passwords.apple.keep", "sites.scripts"],
                lines: [
                    "Ziehen Sie ein Wort auf die Tabs und eine neue Tab sucht es mit Ihrer Standard-Engine.",
                    "⌘-klicken Sie auf eine Seite in History, um sie hinter sich zu öffnen, ⇧⌘-klicken Sie, um sie vor sich zu öffnen.",
                    "Bearbeiten Sie den Namen und die Adresse eines Lesezeichens, wo es sich befindet, auf der Seite \"Lesezeichen\".",
                    "Schließen Sie Tabs Oben und Unten im Tabs-Menü und Fenster > Fenster oben halten.",
                    "⌘D bringt die Back- und Forward-Historie des Tabs mit.",
                ],
                highlights: [
                    Highlight(symbol: "arrow.up.left.and.arrow.down.right", title: "Vollbild-Zooms",
                              text: "Das Fenster wächst zu einem Vollbild und schrumpft wieder heraus, anstelle des Crossfade."),
                    Highlight(symbol: "sidebar.left", title: "Schmalere Seitenleiste",
                              text: "Ziehen Sie den Rand der Seitenleiste auf 120 Punkte herunter und die Titel bleiben."),
                    Highlight(symbol: "mic", title: "Anrufe in den zugehörigen Tabs",
                              text: "Eine Kamera und ein Mikrofon markieren einen Tab in einem Anruf; Klicken Sie auf einen, um ihn anzuhalten."),
                    Highlight(symbol: "doc.richtext", title: "Die ganze Seite als PDF",
                              text: "Seiten, die wie Bankauszüge in einem Feld scrollen, werden vollständig exportiert."),
                    Highlight(symbol: "puzzlepiece.extension", title: "Erweiterungen sparen Speicher",
                              text: "Der Helfer von 1Password stapelt keine Kopien mehr auf und Einige Websites benötigen keine Gigabyte mehr."),
                ]),
        Release(version: "1.0.24", changes: 35, fixes: 70,
                settings: ["tabs.privateWindow", "spaces.spread", "tabs.closeWindowWithPage", "tabs.keysLeaveOutPins",
                           "tabs.dropOnto", "extensions.atAddress", "sidebar.foldStays", "window.squareFolded",
                           "bookmarks.fromMenu", "general.exportBookmarks", "sidebar.narrowIcons"],
                lines: [
                    "Gehen Sie zu einer ausgewählten Adresse aus dem Rechtsklick-Menü einer Seite und Teilen ... für einen Tab.",
                    "Die Verlauf › Clear ... klärt die letzte Stunde, heute oder alles.",
                    "Ein kleines Fenster benennt den Raum, in dem es sich öffnet, und kann seine Seite an eine andere senden.",
                    "In der Tab-Übersicht (⌃Tab) haben die Vorschaukarten ein × zum Schließen. Tabs mit laufendem Anruf sind rot markiert.",
                    "Narrow to icons hat seinen schalter zurück, unter advanced.",
                ],
                highlights: [
                    Highlight(symbol: "eye.slash", title: "Private Tabs im eigenen Fenster",
                              text: "Schalten Sie es in Einstellungen ein › Tabs, und jeder private Tab geht zu einem privaten Fenster."),
                    Highlight(symbol: "rectangle.split.3x1", title: "Alle Bereiche nebeneinander",
                              text: "Ein Knopf am Fuß der Seitenleiste legt alle Ihre Bereiche als Panels aus."),
                    Highlight(symbol: "music.note", title: "Musik läuft weiter",
                              text: "Ein Lied in einem Tab hinter einem anderen geht zum nächsten weiter, und ein angehaltener behält seinen Platz."),
                    Highlight(symbol: "video", title: "Anrufe laufen weiter",
                              text: "Google Meet friert nicht mehr ein, wenn eine andere App Search abdeckt."),
                    Highlight(symbol: "xmark.octagon", title: "Kein Absturz mehr bei ⌘W",
                              text: "Das Schließen von Tabs, die noch geladen werden, ist wieder sicher."),
                ]),
        Release(version: "1.0.23", changes: 27, fixes: 62,
                settings: ["sidebar.roomy", "fold.loadingLine", "address.place", "pins.folderPeek", "pins.crossDeletes",
                           "tabs.doubleClickTitleBar", "sites.keep", "news.note"],
                lines: [
                    "Finden Sie eine Einstellung, die immer noch jeden findet, und öffnet Advanced, um es zu zeigen.",
                    "Herausgenommen: Der Lesevorgang füllt eine Tab aus, Tabs geben beim Drücken an, Markdown-Kopien im Lesemodus, verstecken die Seite hinter dem ⌘T-Feld, einen Klick auf eine Tab, die nur ihre Adresse bearbeitet, und die Seite springt.",
                    "Für den Hintergrund der Startseite bleiben „Aus“, „Einfarbig“, „Farbverlauf“ und „Bild“ verfügbar. Bei „Wandbild“ und „Stickern“ wechselt die Einstellung auf „Aus“.",
                ],
                highlights: [
                    Highlight(symbol: "slider.horizontal.3", title: "Kompaktere Einstellungen",
                              text: "Die meisten Switches sind jetzt eingebaut, und die seltenen warten unter Erweitert am Fuße jeder Seite."),
                    Highlight(symbol: "person.crop.circle.badge.checkmark", title: "Anmeldungen bleiben erhalten",
                              text: "Websites wie Ihre Bank melden Sie nicht mehr jedes Mal ab, wenn Sie Search neu starten."),
                    Highlight(symbol: "network", title: "Namen im Heimnetz werden erkannt",
                              text: "Adressen wie umbrel.local, .lan oder .home öffnen sich sofort."),
                    Highlight(symbol: "eye.slash", title: "Übersichtlichere private Fenster",
                              text: "⇧⌘N ohne offenes Fenster beginnt auf einem privaten Tab, ohne leeren Tab vorne."),
                    Highlight(symbol: "icloud", title: "Große Lesezeichensammlungen synchronisieren",
                              text: "Tausende von Lesezeichen, von einem Zen- oder Arc-Import, erreichen Ihr iPhone jetzt über iCloud."),
                    Highlight(symbol: "rectangle.topthird.inset.filled", title: "Ladebalken nach Wunsch",
                              text: "Die dünne Linie entlang der Seite ist wieder ausgeschaltet; ihr Schalter befindet sich in Einstellungen › Aussehen."),
                ]),
        Release(version: "1.0.22", changes: 26, fixes: 63,
                settings: ["meet.pip", "home.tiles", "pins.preview", "glyph", "downloads.screenshots",
                           "pages.capture.copyOnly", "hiding.shapes", "split.controls", "motion.downloads",
                           "tabs.clickRenames", "developer.local", "profiles"],
                lines: [
                    "Bring Things Over bringt die Bereiche von Dia, Ardia und Yab mit ihren Pins und Ordnern.",
                    "Datei › Workspaces exportieren... speichert jeden Speicherplatz in einer Datei.",
                    "Per Rechtsklick ins Adressfeld erreichst du „Einfügen und öffnen“.",
                    "Spielt ein angehefteter Tab Ton ab, erscheint auf seiner Kachel ein Lautsprecher. Ein Klick darauf schaltet den Ton stumm.",
                    "Elemente ausblenden: Halten Sie ⌥, um jedes Element wie das zu verbergen, auf das Sie zeigen.",
                    "Hunderte von Tabs bleiben hell und Search ruht in etwa 42 MB.",
                ]),
        Release(version: "1.0.21"),
        Release(version: "1.0.20"),
        Release(version: "1.0.19"),
        Release(version: "1.0.18"),
        Release(version: "1.0.17"),
        Release(version: "1.0.16"),
        Release(version: "1.0.15"),
        Release(version: "1.0.14"),
        Release(version: "1.0.13"),
        Release(version: "1.0.12"),
        Release(version: "1.0.11"),
        Release(version: "1.0.10"),
        Release(version: "1.0.9"),
        Release(version: "1.0.8"),
        Release(version: "1.0.7"),
        Release(version: "1.0.6"),
        Release(version: "1.0.5"),
        Release(version: "1.0.4"),
    ]

    /// What a card opened now lists: first the leading switches still off,
    /// then the version's own; under their caption, the earlier ones still
    /// off.
    @MainActor static func rows(for release: Release, prefs: Preferences) -> (leading: [Toggle], own: [Toggle], earlier: [Toggle]) {
        (toggles.filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) },
         toggles.filter { !$0.lead && $0.since == release.version && $0.shown(prefs) },
         toggles.filter { !$0.lead && older($0.since, than: release.version) && !$0.get(prefs) && $0.shown(prefs) })
    }

    /// This version's card, when it has one.
    static var current: Release? { releases.first { $0.version == Updater.version } }

    /// What Settings › What's New shows: this version's release, or the
    /// newest one before it (a build between releases).
    static var latest: Release? { latest(for: Updater.version) }

    static func latest(for version: String) -> Release? {
        releases.first { !older(version, than: $0.version) } ?? releases.first
    }

    /// The card's one sentence: "26 new features and changes, 63 fixes in
    /// 1.0.22", or plainer while the counts aren't in.
    static func summary(_ release: Release) -> String {
        let parts = [release.changes.map { "\($0) new \($0 == 1 ? "feature or change" : "features and changes")" },
                     release.fixes.map { "\($0) \($0 == 1 ? "fix" : "fixes")" }].compactMap { $0 }
        guard !parts.isEmpty else { return "Was ist neu in \(release.version)" }
        return parts.joined(separator: ", ") + " in \(release.version)"
    }

    /// The rows Settings › What's New lists for a release: its ids, in its
    /// order, that SettingsIndex still has.
    static func items(_ release: Release) -> [SettingsItem] {
        release.settings.compactMap { id in SettingsIndex.items.first { $0.id == id } }
    }

    /// Settings › What's New › Worth a look: the leading switches (Sync with
    /// iCloud, Handoff), on for a new install, as their usual rows for whoever
    /// had Search before and has them off, until they have been seen there
    /// once. No card asks any more (27 Nov 2026).
    static let worthSeenKey = "whatsnew.worth.seen"

    @MainActor static func worthALook(_ prefs: Preferences, _ store: UserDefaults = Store.settings) -> [String] {
        let seen = Set(store.stringArray(forKey: worthSeenKey) ?? [])
        return toggles
            .filter { $0.lead && !$0.get(prefs) && $0.shown(prefs) }
            .compactMap(\.settingsID)
            .filter { !seen.contains($0) && SettingsIndex.item($0) != nil }
    }

    /// Shown once: not offered again, whatever they are left at.
    static func sawWorth(_ ids: [String], _ store: UserDefaults = Store.settings) {
        guard !ids.isEmpty else { return }
        let seen = store.stringArray(forKey: worthSeenKey) ?? []
        store.set(seen + ids.filter { !seen.contains($0) }, forKey: worthSeenKey)
    }

    /// Settings › What's New wears a dot until it's opened once after an
    /// update: set as the card comes (due), never on a fresh install.
    static let dotKey = "whatsnew.dot"

    static func unopened(_ store: UserDefaults = Store.settings) -> Bool {
        guard let latest, let dot = store.string(forKey: dotKey) else { return false }
        return dot == latest.version
    }

    static func opened(_ store: UserDefaults = Store.settings) {
        store.removeObject(forKey: dotKey)
    }

    /// Version strings in order: 1.0.10 after 1.0.9.
    static func older(_ one: String, than other: String) -> Bool {
        let a = one.split(separator: ".").compactMap { Int($0) }
        let b = other.split(separator: ".").compactMap { Int($0) }
        for i in 0..<max(a.count, b.count) {
            let x = i < a.count ? a[i] : 0, y = i < b.count ? b[i] : 0
            if x != y { return x < y }
        }
        return false
    }

    private static let seenKey = "whatsnew.seen"

    /// At launch, once: whether the card is due. Not on a fresh install (the
    /// welcome is up, and this version counts as seen), nor in a test world
    /// unless the bench asks; otherwise once per version that has a card.
    /// With the note switched off (Settings, or the card's own line) the
    /// version still counts as seen and Settings › What's New still gets its
    /// dot, but nothing is shown.
    @MainActor static func due(prefs: Preferences, welcoming: Bool, store: UserDefaults = Store.settings,
                               release: Release? = WhatsNew.current, testing: Bool = Store.testing) -> Bool {
        guard let current = release, !testing else { return false }
        if welcoming {
            store.set(current.version, forKey: seenKey)
            return false
        }
        guard store.string(forKey: seenKey) != current.version else { return false }
        // A card seen since the iPhone block came onto it (1.0.18) already
        // offered it, or the welcome did: not offered again (OptIn.shownKey).
        if let before = store.string(forKey: seenKey), !older(before, than: OptIn.shownSince) { OptIn.markShown(store) }
        store.set(current.version, forKey: seenKey)
        store.set(current.version, forKey: dotKey)
        return prefs.updateNote
    }

    /// Search › What's New… and the About window's button (idea 968): this
    /// version's card again, exactly as after an update, switches and all.
    /// Nothing is marked: the card was already seen once.
    @MainActor static func showAgain(in browser: Browser) {
        guard current != nil else { return }
        browser.newsShowing = true
    }

    // MARK: - every version's notes

    /// What a version brought, for Settings › About › What's New…
    struct Notes {
        let version: String
        let date: String
        /// A sentence or two: what the version is about.
        let headline: String
        let new: [String]
        let better: [String]
        let fixed: [String]
    }

    /// Newest first.
    static let notes: [Notes] = [
        Notes(
            version: "1.0.29", date: "13 December 2026",
            headline: "Die Lesezeichen stehen unter den Tabs oben hinten.",
            new: [],
            better: [],
            fixed: [
                "Die Lesezeichenleiste, die die Tabs oben und die Tasten des Fensters seit 1.0.27 abdeckt.",
                "Mit nur der Site in der Adressleiste, die Website nach rechts geschoben und am Ende der Bar abgeschnitten.",
            ]
        ),
        Notes(
            version: "1.0.28", date: "9 December 2026",
            headline: "Search öffnet sich wieder auf macOS 14 Sonoma, und Ihre Fixes.",
            new: [
                "⌘Return im Feld von ⌘T öffnet genau das, was Sie eingegeben haben, und das leere Floating ⌘T-Menü beginnt auf Open Blank Tab.",
                "View › Websitedaten löschen und neu laden ... löscht die Website, auf der Sie sich befinden, nachdem Sie gefragt haben.",
                "⌘W Schließen gruppierter Tabs in einem Drücker, ausgeschaltet, bis Sie es einschalten.",
            ],
            better: [
                "Das + nach dem letzten Leerzeichen kann ausgeschaltet werden.",
            ],
            fixed: [
                "Search startet wieder unter macOS 14 Sonoma. Seit Version 1.0.25 konnte die App beim Start hängen bleiben.",
                "⇧⌘B Bookmarking der Seite unter ⌘T Feld anstelle der Adresse in sie eingegeben.",
                "Tab-nummern, die gepinnte symbole abdecken, während sie einen screenshot machen.",
            ]
        ),
        Notes(
            version: "1.0.27", date: "9 December 2026",
            headline: "Split View, wie in Arc, eine Adressleiste über der Seite und Ihre Fixes.",
            new: [
                "Split View stapelt auch Seiten übereinander, bis zu vier in jedem Mix.",
                "Ansicht › Symbolleiste anzeigen stellt die Adresse über der Seite, mit nur der Website und einer Symbolleiste auf jeder Seite eines Split, wenn Sie möchten.",
                "Ein + nach dem letzten Space-Button erstellt einen neuen Space, und die Anmeldeinformationen eines Spaces können sich ändern, nachdem er erstellt wurde.",
                "Auto-play bietet Safari drei Möglichkeiten, und Pop-unders werden mit Block Ads und Trackers abgelehnt.",
                "Datei › History exportieren..., History löschen... für einen Zeitbereich, Bookmark All Tabs... und New Bookmark... für eine von Ihnen eingegebene Adresse.",
                "⌘T nach dem Tab, auf dem Sie sich befinden, eine Live-Seite über Fenster, Bereiche, Single-Key-Navigation und mehr, jeweils ausgeschaltet, bis Sie es einschalten.",
            ],
            better: [
                "Reload Page lädt jeden Tab, den Sie ausgewählt haben, neu und das Mini-Fenster von Google Meet hat Zurück zum Tab.",
                "Mehrere Codieragenten können Search gleichzeitig verwenden.",
                "Das Fenster verzögert sich nicht mehr, wenn es zoomt oder auf den Vollbildbildschirm geht, und ein Wischen zwischen Bereichen trägt ihre Farben mit sich.",
            ],
            fixed: [
                "Bookmark-Namen werden durch Öffnen der Bookmark-Liste geleert.",
                "Eine Erweiterung, die auf Alle Seiten eingestellt ist, auf denen die Skripte mehrmals ausgeführt werden.",
                "LastPass und Proton Pass verlieren ihre Anmeldung.",
                "Entwickler-Tools Vollständig beenden Search auf sehr große Zahlen, und eine Erweiterung Abkürzung Stoppen Search beim Start.",
                "YouTube bleibt schwarz, wo eine Anzeige herausgenommen wurde.",
                "Google Sheets verweigert Bearbeitungen mit dunklen Seiten.",
                "Die iCloud-Synchronisierung löscht keine Arbeitsbereiche mehr, die auf einem anderen Mac erstellt wurden.",
                "Eine angeheftete Gmail, die die ungelesene Anzahl eines anderen Profils anzeigt.",
            ]
        ),
        Notes(
            version: "1.0.26", date: "6 December 2026",
            headline: "Nicht mehr beenden auf macOS 15, und Ihre Fixes.",
            new: [
                "Downloads sind jedes Profil eigen, mit einem Ordner Speichern für jedes Profil.",
                "Mit ⌥⇧ und einem Klick lässt sich ein Hintergrundtab in den Ruhezustand versetzen, ohne ihn zu öffnen.",
                "Lassen Sie eine Besprechungsseite immer ihre App öffnen, in der Frage Open App.",
                "Der Button eines Spaces, der entlang seiner Reihe gezogen wird, bringt die Bereiche in eine andere Reihenfolge.",
                "Andere Bereiche als Punkte und Pins, die seit dem Start nicht geöffnet wurden, wurden abgeblendet, bis Sie sie einschalten.",
            ],
            better: [
                "Ein Ring zeigt an, wie weit ein Wischvorgang in der Seitenleiste für einen neuen Raum gehen muss.",
                "Eine neue Karte des Spaces bringt seine Teile nacheinander ein.",
            ],
            fixed: [
                "Search beendet auf macOS 15, wenn Tabs geöffnet, geändert oder ihre Adresse eingegeben wurden oder wenn der letzte Tab geschlossen wurde.",
                "Schalten von Bereichen mit einer installierten Erweiterung und vielen Tabs oder Pins.",
                "Synchronisieren durch einen Ordner, der das Fenster nach einer Änderung blockiert.",
                "Mit einer Erweiterung für „E-Mail-Adresse verbergen“ bleibt die Anmeldung auf iCloud.com erhalten.",
                "Eine Erweiterung, die bei jedem Öffnen erneut nach Mikrofon oder Kamera fragt.",
                "Versteckte Erweiterungen außer Sichtweite mit der Seitenleiste als Symbole und dem Rand des Liquid Glass Tab.",
                "⌘ Geben Sie die eigene Adresse eines Tabs zurück und entkommen Sie auf einem neuen Tab, indem Sie eine Pin öffnen, die Sie geschlossen haben.",
                "Eine Lichtlinie entlang der Seitenleiste Rand neben dunklen Seiten.",
            ]
        ),
        Notes(
            version: "1.0.25", date: "5 December 2026",
            headline: "Vollbild, das ein- und auszoomt, eine schmalere spalte, auf ihren tabs markierte aufrufe und ihre fixes.",
            new: [
                "Die Seitenleiste verengt sich auf 120 Punkte, wobei die Titel beibehalten werden.",
                "Bei laufenden Anrufen zeigt der Tab Kamera und Mikrofon an. Ein Klick auf das jeweilige Symbol pausiert die Kamera oder schaltet das Mikrofon stumm.",
                "Ein Wort, das auf die Tabs gezogen wird, wird gesucht, und eine Zeile, die aus der Seitenleiste herausgezogen wird, öffnet sich in einem eigenen Fenster.",
                "Der Verlauf unterstützt ⌘-Klick und ⇧⌘-Klick. Name und Adresse eines Lesezeichens lassen sich direkt im Eintrag bearbeiten.",
                "Schließen Sie Tabs oben und unten, behalten Sie das Fenster oben und ein Auge neben einem Passwort, das Sie hinzufügen.",
                "Die Menüleiste über der Seite im Vollbild, Vorschau jeder Tab auf dem Hover, neue Tabs, die privat sind und Ihre eigenen Seitenskripte, jeweils ausgeschaltet, bis Sie es einschalten.",
            ],
            better: [
                "Das Fenster zoomt in den Vollbild- und wieder nach draußen, anstelle des Crossfade.",
                "⌘D bringt die Back- und Forward-Historie des Tabs mit.",
                "Jeder Raum Seite an Seite hat Verlauf und Archiv in seinem Fach.",
                "Die neue Tab-Reihe sitzt oben mit der neuen Tab-Position oben.",
            ],
            fixed: [
                "Apps, mit denen Erweiterungen sprechen, 1Password ist unter ihnen, so dass Kopien laufen, bis Search abgestürzt ist.",
                "Eine Erweiterung, die auf einige Websites eingestellt ist, die Gigabyte benötigen.",
                "Exportieren Sie als PDF, das auf der Höhe des Fensters auf Seiten stoppt, die in einem Feld scrollen.",
                "Eigene Filter greifen nun auch auf Subdomains. Ein Benutzerskript für …/docs/* erfasst jetzt auch …/docs/.",
                "Ein Doppelklick auf die Leiste eines kleinen Fensters und die Schließtasten von Split View mit den Tabs oben.",
                "Schalten von Profilen in einem Fenster und das Feld in der Mitte des Fensters außermittig.",
                "Search bietet das Speichern von Anmeldedaten auch nach dem Einblenden des Passworts an. Die Zuordnung von Konten aus Apples App „Passwörter“ zu Domains wurde korrigiert.",
                "Ein Import aus dem Zen, der nie beendet wurde.",
            ]
        ),
        Notes(
            version: "1.0.24", date: "1 December 2026",
            headline: "Private Fenster, jeder Raum Seite an Seite und Ihre Fixes.",
            new: [
                "Private Tabs in einem eigenen Fenster und New Private Tab im Menü des Docks.",
                "Jeder Raum nebeneinander, jeder ein eigenes Panel.",
                "Gehen Sie zu einer ausgewählten Adresse aus dem Rechtsklick-Menü, Teilen ... für einen Tab und Verlauf › Clear ... für einen Zeitraum.",
                "Datei › Bookmarks exportieren ..., Ordner der Lesezeichen in der Seitenleiste öffnen sich und Bookmark Diese Seite im Rechtsklick-Menü.",
                "Angeheftete Erweiterungen in Ihrer eigenen Bestellung oder an die Adresse wie in Arc.",
                "⌘W das Fenster mit seiner letzten Seite schließen, Tab-Tasten, die angeheftete Tabs auslassen, eine Tab auf eine andere fallen gelassen, um sie zu teilen, jeweils aus, bis Sie es einschalten.",
                "Ihre eigenen Filter und Site-Ausnahmen für Shield sowie das Wechseln von Profilen aus AppleScript.",
            ],
            better: [
                "Ein kleines Fenster benennt den Raum, in dem es sich öffnet, und kann seine Seite an eine andere senden.",
                "Der ⌃Tab Switcher hat ein x auf seiner Karte und markiert Tabs in einem Anruf.",
                "Feeds und andere XML-Dateien werden als Baum gezeichnet.",
                "Narrow to icons hat seinen schalter zurück, unter advanced.",
            ],
            fixed: [
                "Ein Crash-Schließregister wird immer noch mit ⌘W geladen.",
                "Musik in einem Tab hinter einem anderen Zwischenstopp zwischen den Songs und einem angehaltenen Spieler, der seinen Platz verliert.",
                "Google meet es mini-fenster und anrufe einfrieren mit dem fenster abgedeckt.",
                "Ein Tab Wachen ausgeschildert, und Ton geht auf, nachdem das letzte Fenster geschlossen.",
                "Senden Sie eine Nachricht zurück, während Sie Chinesisch oder Japanisch in Threads eingeben.",
                "Ein kleines Fenster zieht Sie aus einer Vollbild-App und rahmt runde gepinnte Symbole.",
                "Hinzufügen eines Passkeys auf Websites, die nach einer Bescheinigung fragen, und das Popup von Bitwarden wird verkürzt.",
                "Ein Update, das nicht jede Stunde heruntergeladen wird.",
            ]
        ),
        Notes(
            version: "1.0.23", date: "29 November 2026",
            headline: "Nach einem Relaunch angemeldet, sind Ihre Workspaces und Pins mit iCloud sicherer, leichteres Scrollen und viel schnellere Agenten.",
            new: [
                "Die Adressleiste kann über der Seite mit den Tabs auf einer Seite sitzen, wie in Chrome, in Einstellungen › Aussehen.",
                "Schauen Sie in gefaltete Pin-Ordner, ein gepinntes Zeilenkreuz, das den Pin löscht, einen Doppelklick neben den Tabs, die als Titelleiste fungieren, und die Ladelinie entlang der Seite oben, jeweils aus, bis Sie es einschalten.",
                "Coding-Agenten erledigen eine ganze Aufgabe in einem Aufruf mit Run, warten nur so lange wie eine Seite dauert und geben viel weniger Token aus.",
                "Synchronisieren mit iCloud und Sync Macs durch einen Ordner kann zusammen sein, ein Mac die beiden überbrückt.",
                "Helle oder dunkle Symbole angehefteter Tabs haben einen kontrastreichen Hintergrund. Symbole mit eigener Kachel wie das von X behalten sie.",
                "Halten ⌃ zeigt die Nummer jedes Raumes, und ein Bild, das von selbst geöffnet wird, sitzt auf dunkelgrau.",
            ],
            better: [
                "Die Einstellungen sind halb so lang. Die meisten Schalter sind jetzt eingebaut: Was jeder will, funktioniert einfach, ohne dass man sich einschalten kann. Die seltenen warten unter Erweitert am Fuße jeder Seite, und Finden Sie eine Einstellung findet immer noch jede und öffnet Erweitert, um sie anzuzeigen.",
                "Entfallen sind der Lesefortschritt im aktiven Tab, der Druckeffekt beim Anklicken von Tabs, die Markdown-Leseansicht, das Ausblenden der Seite hinter dem ⌘T-Feld, das direkte Bearbeiten der Adresse per Tab-Klick und das Nachfedern der Seite. Die Hintergründe „Wandbild“ und „Sticker“ wechseln auf „Aus“. Einfarbige Hintergründe, Farbverläufe und Bilder bleiben verfügbar.",
                "Scrollen kostet weniger: Das Rad wird nur während eines seitlichen Wischens gehört, die Scrollposition wird zehnmal pro Sekunde notiert und Glass verwischt nicht mehr hinter der Seite.",
                "Das Zertifikat einer Website wird vom Hauptthread abgehakt, sodass Gmail und YouTube das Fenster beim Laden nicht mehr halten.",
                "Der Schutz vor websiteübergreifendem Tracking lässt sich wie in Chrome bei Bedarf einschalten. In privaten Tabs bleibt er aktiv.",
                "Vorschläge führen mit dem Titel der Seite, und ein Tab in einer Gruppe schließt sich mit einem Klick.",
            ],
            fixed: [
                "Websites, die Ihre Anmeldung als Sitzungscookie beibehalten und Sie bei jedem Relaunch anmelden.",
                "Leere oder unvollständige Listen von anderen Geräten löschen bei der iCloud-Synchronisierung keine angehefteten Tabs oder Arbeitsbereiche mehr. Sicherungen enthalten nun auch Arbeitsbereiche, angeheftete Tabs und weitere Tabs.",
                "Pins, die nicht mit Sync mit iCloud und Workspaces ausgeschaltet sind.",
                "Ein Vollbild-Video, das nach einem Wischen, einem Klick auf den Tab oder ⌘1–⌘9 nicht mehr zurückkehrt.",
                "Der aktivierte Schutz blockiert gesponserte Kacheln und Banner auf YouTube sowie Werbung auf RaiPlay. YouMath und Chimica-online sperren den Zugriff wegen des Werbeblockers nicht mehr.",
                "Ein Tab Coupert oder eine andere Erweiterung öffnet sich, wenn Sie an den Pin gepinnt werden und einer Ihrer Pins werden.",
                "Lesezeichen von einem großen Import, die nie das iPhone erreichen.",
                "Google Meet findet Ihre Kamera und Ihr Mikrofon nicht auf einer Website, die Sie immer zulassen.",
                "Die Play-Taste öffnet Music nach einer Pause und MetaMask bleibt beim Laden hängen.",
                "Geben Sie in Suchen einer Einstellung nacheilend und ⌘V in den Feldern Einstellungen ein.",
            ]
        ),
        Notes(
            version: "1.0.22", date: "27 November 2026",
            headline: "Licht mit Hunderten von Tabs und Licht in Ruhe.",
            new: [
                "Beim Wechsel aus einem Google-Meet-Tab erscheint wie in Chrome das Mini-Fenster des Anrufs. Kamera, Mikrofon und Hintergrundunschärfe bleiben aktiv. Die Funktion ist standardmäßig eingeschaltet und lässt sich unter „Einstellungen › Videos“ ausschalten.",
                "Bring Things Over bringt die Bereiche von Dia, Ardia und Yab mit ihren Pins, Ordnern und Profilen.",
                "Site-Chips unter einem neuen Tab Adressfeld, um hinzuzufügen, zu bearbeiten und verschieben Sie direkt dort, in Einstellungen › Tabs.",
                "Vorschau von angehefteten Tabs auf dem Schwebeflug und einem Lautsprecher auf einem angehefteten Quadrat, dessen Seite Sound abspielt.",
                "Screenshots in Downloads, erfasst nur kopiert, bewegt und die Größe mit Hide Elements ändern, steuert über eine Seite in Split View, animierte Downloads und einen Klick, um den Tab, auf dem Sie sich befinden, umzubenennen, bis Sie ihn einschalten.",
                "Entwicklermodus für lokale Websites, Hide Elements mit jedem Element wie dem, auf das Sie zeigen, Datei › Workspaces exportieren ... und Paste and Go.",
            ],
            better: [
                "Auch bei 400 Tabs lassen sich Tabs schneller öffnen und schließen, angeheftete Seiten aufrufen und Arbeitsbereiche wechseln. Die Seitenleiste scrollt flüssig.",
                "In Ruhe läuft Search als ein Prozess in etwa 42 MB, wo 1.0.21 66 MB in 3 nahm und viele Tabs weniger Speicher benötigen.",
                "Tabs und Pins zeigen standardmäßig das Icon der Site anstelle eines Buchstabens an.",
                "Tabs, die Sie nicht betrachten, laden Sie einige auf einmal, so dass das Nachladen vieler das Fenster nicht mehr blockiert.",
                "Einem Link zu folgen oder ein Formular zu senden kostet das Fenster mit vielen Tabs weniger.",
                "Synchronisieren mit iCloud sagt immer, warum es nicht synchronisiert wird.",
            ],
            fixed: [
                "Beim Abdunkeln bleiben die Farben und Umrandungen der Seite wieder erkennbar.",
                "Eine Seite, die für einen Moment nicht gefunden werden konnte, da sich das WLAN ändert oder ein VPN auftaucht: Es wird erneut versucht und lädt von selbst.",
                "ClickUp Brain startet nicht und Seiten werden in einer Schleife mit dem Fabric Clipper neu geladen.",
                "Verwehrt macOS den Zugriff auf den Downloadordner, fragt Search einmal nach einem Speicherort. Downloads sind damit wieder möglich.",
                "Ein Klick auf den Tab, den Sie beim Schließen mit Icons nur sind.",
                "OneDrive und SharePoint Öffnen in Desktop-App, ohne Word oder Excel zu öffnen.",
                "Eine Seite, die von Ihrem iPhone übergeben wurde, schließt die Tabs des Fensters.",
                "Vollbildvideos lassen sich in Discord, Zoom und Google Meet wieder für die Bildschirmfreigabe auswählen.",
                "Melden Sie sich mit Apple Schließen seiner eigenen Tab auf Websites, die durch Umleitungen zurückkommen.",
                "Die versteckte Seitenleiste kommt auf halbem Weg durch einen Zug entlang der linken Kante heraus.",
                "Was spielt, zeigt nur die neueste von mehreren tabs, die außerhalb der sichtweite spielen.",
                "Löschen eines Profils, dessen Bereiche nie geöffnet wurden, zum Absturz von Search.",
            ]
        ),
        Notes(
            version: "1.0.21", date: "25 November 2026",
            headline: "Ihre Fixes, von NordPass bis zur Anmeldung von YouTube.",
            new: [
                "Backspace kann eine Seite zurückgehen und ⇧⌫ vorwärts, wenn Sie nicht tippen, in Einstellungen › Tastatur & Maus.",
                "Die Seite kann hinter dem Feld von ⌘T und ⌘L versteckt werden, über einem einfachen Boden, in Einstellungen › Workspaces & Pins.",
                "Return kann den oberen Vorschlag beim Tippen, wie in Arcs Kommandoleiste, in Einstellungen › Browsing nehmen.",
            ],
            better: [
                "Hide Elements nennt genau das, was Sie ausgewählt haben, so dass es bei späteren Besuchen diese eine Sache verbirgt, nicht alles, was so aussieht, und es geht sofort von jeder offenen Seite der Website.",
                "Ein geschlafener Tab erwacht, wo Sie sich auf einer Seite befanden, die in sich selbst scrollt, wie es bei einem langen Google Doc der Fall ist.",
                "Eine mit ⌘S gefaltete Seitenleiste kommt heraus, wenn der Zeiger an der Fensterseite vorbeigeschleudert wird.",
                "Zens offene Tabs kommen in den Raum ihres Zen-Raumnamens und kommen überhaupt, wenn Zen sie nur in seiner eigenen Datei hält.",
                "Darken Pages hält Bilder in SVG gezeichnet, wie sie sind, und lässt Google Docs, Sheets und Folien, wie sie sind.",
                "Erweiterungen, die nach chrome.identity.AccountStatus fragen, finden es, wie Fathom AI Note Taker vor jeder Anfrage tut.",
                "Ein Download mit nichts kommt in sagt Stalled, und die Downloads-Liste hält jede Zeile Tasten unter seinem Text und verblasst an seinem Kopf einmal gescrollt.",
                "Tabs nacheinander oben schließen: Das Kreuz des nächsten Tabs kommt dahin, wo der letzte war.",
                "Fragt Apples App „Passwörter“ erneut nach dem Code, zeigt das Protokoll den Grund für das Ende der letzten Kopplung. Es erfasst auch, warum die Verbindung zwischen einer Erweiterung und ihrer Mac-App getrennt wurde.",
            ],
            fixed: [
                "NordPass friert ein, sein Popup eine leere dunkle Box.",
                "YouTube meldet Sie alle paar Wochen an, wenn Sie hauptsächlich zuschauen: Die Steuerung des Floating-Videos und des Sidebar-Players zählt jetzt als die Nutzung der Website.",
                "Gespeicherte Passwörter und Passschlüssel, die nicht im Popup-Fenster einer Website angezeigt werden, wenn Gmail ein anderes Konto hinzufügt.",
                "Gespeicherte Passwörter, die in Anmeldeinformationen nicht angeboten werden und jede Box als neu markieren, wie es einige Crew-Portale tun.",
                "Eine Seite, die sich in einem kleinen Fenster schließt und das Fenster offen lässt.",
                "Updates von Erweiterungen, die eine Bestätigung benötigen, gehen im Hintergrund nicht mehr verloren. Sie erscheinen unter „Einstellungen › Erweiterungen“.",
                "Site-Informationen eines gepinnten Tabs ... nichts auf dem Pin tun, auf dem Sie waren, einer mit ⌘W, Pins, die beim Start zurückgebracht wurden, und in der Seitenleiste der Symbole.",
                "Arcs Bereiche wurden leer gehalten, bis Workspaces aus- und eingeschaltet wurde.",
                "Mit Profilen in einem Fenster erscheint der Name eines Spaces auf fast jedem Profilschalter.",
                "Zwei Macs wurden von einem anderen eingerichtet, wobei der Migrationsassistent eine Synchronisierungs-ID teilt und sich gegenseitig die Tabs nimmt.",
                "The floating video's return arrow bringing forward another window instead of the video's own.",
                "Mit Liquid Glass bleiben die Schaltflächen neben den Tabs und die Buchstaben auf den Tabs besser sichtbar. Der Glaseffekt folgt dem Tab beim Scrollen in der Seitenleiste.",
                "Eine Erweiterung der neuen Tab öffnen als leere Seite anstelle von ⌘T leeren Tab, und der Heimathintergrund an den abgerundeten Ecken des Fensters gezogen.",
                "LOCALHOST und andere lokale Namen, die in Großbuchstaben eingegeben werden, die nicht über HTTP geöffnet werden.",
            ]
        ),
        Notes(
            version: "1.0.20", date: "24 November 2026",
            headline: "Ihre Fixes, vom Dock bis zu Erweiterungs-Popups.",
            new: [
                "Synchronisieren mit iCloud trägt Ihre Tab-Gruppen mit Ihren offenen Tabs: Auf einem anderen Mac listet History › Tabs auf Ihren anderen Geräten sie nach Gruppen auf, mit Open All in Tab Group.",
                "Links von angehefteten Tabs können sich in einem eigenen Tab öffnen, unter Einstellungen › Workspaces & Pins.",
                "Behalten Sie das Fenster, wenn sich der letzte Tab schließt: ⌘W auf dem letzten Tab lässt es leer, wie in Arc, in Einstellungen › Tabs.",
                "Klicken Sie auf den Tab, auf dem Sie sich befinden, kann seinen Namen beibehalten, während die Adressleiste in Einstellungen angezeigt wird.",
                "Eine angeheftete Zeile, die von ihrer Seite weggenommen wurde, geht mit einem Klick auf ihr Symbol zurück, wie in Arc.",
                "Mehrere ausgewählte Tabs bewegen sich zusammen in einen Pin-Ordner oder eine Gruppe, und ⌘Z setzt sie in einem Schritt zurück.",
                "Wenn ein Programmieragent Search verwendet, erscheint unten in der Seitenleiste eine Karte mit „Stopp“, ähnlich dem Hinweis „Update bereit“.",
                "Scroll-Balken, die verblassen, sobald das Scrollen aufhört, auch mit der Maus, in Einstellungen › Aussehen › Fenster.",
                "Ziehen Sie einen fertigen Download aus der Liste der Downloads als Datei auf eine Seite oder in den Finder.",
                "Senden Sie Links zu einem Space: Links von anderen Apps, die keiner Ihrer Websites entsprechen, können in einen Space gehen, den Sie auswählen.",
                "Ein Blick kann Ihren Bildschirm teilen, so dass Google Meet's Present jetzt von einem angehefteten Kalender oder Gmail aus funktioniert.",
                "Adressen wie vnc:// und ssh:// öffnen sich nach der Eingabe in der jeweils zugehörigen App.",
                "Raum und die Pfeiltasten spielen, pausieren und suchen ein angeklicktes Video, in Einstellungen › Videos.",
                "Wenn ein Update fertig ist, werden \"Update ready\" und Restart am Fuß der Seitenleiste oder als Pille an den Tabs angezeigt. In den Settings: About.",
                "Developer Tools Lite (Lighthouse, Recorder, Gerätesymbolleiste) und Developer Tools Full (Chrome-Stil Panels neben der Seite angedockt): optionale Downloads unter Einstellungen › Über › Entwickler. Web Inspector bleibt standardmäßig.",
                "Angeheftete Tabs haben Websiteinformationen ... in ihrem Rechtsklick-Menü, so dass die Anzeigenblockierung einer angehefteten Website und andere Einstellungen geändert werden können.",
                "Die Lesezeichenleiste kann nur auf neuen Tabs angezeigt werden, in Einstellungen › Aussehen › Tabs.",
                "Eine benutzerdefinierte Suchmaschine kann eine Vorschlagsadresse haben, in Einstellungen › Browsing › Search mit.",
            ],
            better: [
                "Einstellungen sind einfacher zu finden: Synchronisieren und andere Geräte sowie Schließen und Schalten haben eigene Gruppen, und die beiden Syncs sagen, wie sie sich unterscheiden.",
                "⌘S mit der Seite als Karte: Die Seite, die Seitenleiste und die Tasten des Fensters gleiten zusammen, die Seite und die Seitenfläche werden einmal gefaltet, und die darüber hinaus gebrachte Seitenleiste schwebt als abgerundete Karte.",
                "Gehen Sie zu einem Tab, auf dem die Seite auch ohne kleine Fenster funktioniert.",
                "Auf Seite finden findet Text in den eigenen Komponenten der Seiten, wie auf Reddit und MSN.",
                "Erweiterung Popups nehmen ihre Inhalte Größe und folgen ihm, wächst und schrumpft.",
                "Bei aktivem AdGuard erstellt Search die Filterregeln beim Start nur noch einmal.",
                "Ein gespeichertes Passwort wird in der E-Mail-Box mit weiteren Anmeldungen angeboten.",
                "Versteckt auf dieser Seite ... lässt eine wiederhergestellte Reihe sofort gehen und kann verschoben werden.",
                "Die Farbe eines Raumes... zeigt die Farbe an, wenn das Fenster sie trägt.",
            ],
            fixed: [
                "⇧⌘B mit dem Bookmarks Button versteckt sagt jetzt \"Bookmarked\" oder \"Bereits ein Bookmark\".",
                "Das kleine Fenster aus dem Adressfeld von jeder App, die sich hinter der App öffnet, in der Sie sich befanden.",
                "Das Dock-Symbol tut nichts, während das Floating-Video oben war, und das erste Fenster fehlt im Fenstermenü.",
                "Eine Seite, die nicht geladen werden kann und die die Seite anzeigt, die sie im Feld verlassen hat: Sie zeigt und kopiert nun die Adresse, die fehlgeschlagen ist.",
                "⌘T, ⌘W, ⌘L und die anderen ⌘ Verknüpfungen mit dem Dvorak – QWERTY ⌘ Layout nach den Dvorak Buchstaben.",
                "⌘Ts und ⌘Ls Feld in der Mitte des Fensters nehmen die Tasten nicht.",
                "Das Feld von ⌘T und ⌘L verliert die Tasten, als es das Öffnen beendet hat, unter macOS 27.",
                "⌘W geht zwischen einem Pin und einer neuen Tab um und schließt einen Pin, der nicht zum Pin davor zurückkehrt.",
                "Der Seitenprozess eines geschlossenen Tabs hat einen Kern gedreht.",
                "Das Popup einer Erweiterung, das ohne die Anmeldungen des Fensters gesendet wird, Erweiterungsseiten im Mackenmodus und die Erweiterungsliste, die beim Öffnen geschlossen wird.",
                "Ein Menü entlang der Seitenkante, das sich unter der gefalteten Seitenleiste öffnet, und ein Tab, der entlang der versteckten Seitenleiste gezogen wird, die Split View öffnet.",
                "Einstellungen › Themen in einem schmalen Fenster, Scrollbalken auf Searchs eigenen Seiten, die Fußtasten der Sidebar und lange Tab-Titel.",
            ]
        ),
        Notes(
            version: "1.0.19", date: "23 November 2026",
            headline: "Deine Fixes und mehr von Arc's Wegen.",
            new: [
                "Set Up Like Arc schaltet auch die neueren Gewohnheiten von Arc ein und wird bei der Begrüßung und nach einem Arc-Import angeboten.",
                "Search › Was ist neu... bringt diese Karte zurück.",
                "Neue Menübefehle sind „Datei › Datei öffnen …“, „Einsetzen und Stil anpassen“, „Link in privatem Tab öffnen“, „Bild in geteilter Ansicht öffnen“ und „Neuer Tab in der Gruppe“.",
                "Ein » am Ende der Lesezeichenleiste für das, was nicht passt, Symbole nur, wenn Sie möchten, und ein Mittelklick oder ⌘-Klick auf einen Ordner öffnet alles.",
                "Touch ID, bevor ein gespeichertes Passwort ausgefüllt wird, in Einstellungen › Passwörter.",
                "Ungelesen zählt auf angehefteten Tabs und der Kamera, dem Mikrofon, dem Standort und der Benachrichtigungsauswahl jeder Website, die in den Einstellungen › Datenschutz aufgeführt sind.",
                "Eigene Tasten für den nächsten und vorherigen Bereich sowie für jedes Profil, in Einstellungen › Tastatur & Maus › Verknüpfungen.",
                "Verstecken Sie zurück, vorwärts, neu laden und die Tasten unter der Seitenleiste, eine nach der anderen, in Einstellungen › Aussehen.",
                "Safari-Erweiterungen, die in Ihren Apps enthalten waren, sind unter Einstellungen › Erweiterungen ausgeschaltet, bis Sie sie einschalten.",
            ],
            better: [
                "uBlock Origin Lite blockiert unerwünschte Inhalte unmittelbar nach dem Start.",
                "Erweiterungen aus dem Chrome Web Store erhalten das Update, das eine neue Installation durchführen würde, und ein fehlgeschlagener Check wird innerhalb einer Stunde erneut versucht.",
                "Gespeicherte Passwörter werden in mehr Anmeldeseiten angeboten und sicherer gefüllt.",
                "Escape im Vollbild des Fensters geht auf die Seite, wie in Safari.",
                "Mit dem Float des Videos, wenn Sie die Apps wechseln, wartet das Video, bis das Fenster außer Sichtweite ist.",
                "Continue Anyway vertraut nur dem Zertifikat, das Sie gesehen haben.",
                "Extension Manager sehen Ihre installierten Extensions (chrome.management).",
            ],
            fixed: [
                "Korrekturen für das Einblendfenster von uBlock Origin, Readwise Highlighter, die Anmeldung bei Raindrop.io, Zotero Connector und die Seitenleiste von Claude.",
                "Ein seitlicher wisch in google sheets oder ein schneller scroll, der eine seite zurückreicht.",
                "Zwei Reihen von Fenstertasten im geteilten Bildschirm und die Vollbildleiste größer als Safari.",
                "Ein Video im Vollbild, das weiß zurückkommt, und YouTube öffnet sich als Download.",
                "Die Tab Liquid Glass ist im Lichtmodus schwer zu sehen, und der weiße Blitz der Seitenplatte.",
                "Ein Beachball in einem Fenster voller Tabs, wenn das Adressfeld die Tastatur nahm.",
                "Enhancer für YouTube-Buttons zeigt vier Mal, und die Erweiterungen Liste schließt sich sofort in der Ecke des Bildschirms.",
                "Picture in picture's return button across spaces, a narrowed sidebar's rows, and a tab's renamed title sticking.",
            ]
        ),
        Notes(
            version: "1.0.18", date: "22 November 2026",
            headline: "Synchronisieren Sie von Anfang an, Nachrichten per E-Mail und Ihre Fixes.",
            new: [
                "Synchronisieren mit iCloud und Handoff sind für eine neue Installation, mit beiden Schaltern auf der ersten Seite des Willkommens.",
                "News per E-Mail und die Search für iPhone Beta: hinterlassen Sie Ihre E-Mail auf dieser Karte, in der Begrüßung oder in Einstellungen › Über.",
                "Eine Sidebar-Taste neben den Tasten des Fensters und eine Sidebar, die sich auf Symbole verengt. Einstellungen › Aussehen › Tabs.",
            ],
            better: [
                "⌘S ist wieder glatt mit mehreren Bereichen und nur den Seitenleistensymbolen.",
                "Mit den Tabs oben zeigt eine offene Gruppe an, wo sie beginnt und endet.",
                "Tasten sagen den Schlüssel, den Sie für sie in Einstellungen eingestellt haben › Shortcuts.",
            ],
            fixed: [
                "Im Vollbild kommt die Menüleiste nicht mehr über die Tabs herunter.",
                "Wählen Sie Text in einem Feld ganz oben auf einer Seite und Umbenennen Sie ihn in einem angehefteten Quadrat.",
                "Bitten Sie darum, ein Passwort zu speichern, das niemand eingegeben hat, und YouTube zeigt eine Vorschau als Video an.",
                "Windows coming back twice, sites at .local names, and tabs showing a lone \u{2026}.",
            ]
        ),
        Notes(
            version: "1.0.17", date: "22 November 2026",
            headline: "Bereiche von Zen, mehr Browser, um von zu kommen, und Ihre Fixes.",
            new: [
                "Von Zen kommend, bringt seine Bereiche, Pins und Ordner mit, und offene Tabs kommen von Firefox und Zen.",
                "Elf weitere Browser kommen und Safari direkt, wenn macOS es erlaubt.",
                "Themen für den leeren Tab, Ihre Home-Lesezeichen als Kacheln und ⌘T finden Sie Ihre offenen Tabs. Einstellungen › Themen und Einstellungen › Tabs.",
                "Ein Split, der als Split gepinnt ist, eine Schaltfläche pro Leerzeichen und Versuchen Sie zuerst HTTPS. Einstellungen › Workspaces & Pins und Einstellungen › Privatsphäre.",
            ],
            better: [
                "⌘S rutscht die Seitenleiste wieder glatt, wie in 1.0.15.",
                "Jeder Raum kann gelöscht werden, der erste ist enthalten, und Profile können in beliebiger Reihenfolge abgelegt werden.",
                "Ein Bookmarks-Ordner von Tausenden öffnet sich auf einmal.",
            ],
            fixed: [
                "Pinned-row-Ordner, die zwischen Macs synchronisieren, und die Historie der ausgebuchten Bereiche.",
                "YouTube-Videos um 0:00 Uhr, der Floating Player von YouTube Music und die beworbenen Posts von Reddit.",
                "Client-Zertifikate für Firmenanmeldungen, Sicherheitsschlüssel mit ausgeschalteten Passkeys und Spiele, die den Zeiger sperren.",
                "Stylus, Monarch Money, Floccus, Similarweb und Brandsearch.",
            ]
        ),
        Notes(
            version: "1.0.16", date: "20 November 2026",
            headline: "Synchronisieren Sie mit Ihrem iPhone, Handoff und zwei Tagen Ihrer Fixes.",
            new: [
                "Synchronisieren mit iCloud: Öffnen Sie Tabs, Pins, Bereiche und Lesezeichen mit Search auf dem iPhone in der öffentlichen Beta. Einstellungen › Allgemein.",
                "Übergabe der Seite vor Ihrem iPhone und iPad. Einstellungen › Allgemein.",
                "Die Adressleiste immer in Sicht, ein Glasfenster und Knöpfe oben. Einstellungen › Aussehen.",
                "Wählen Sie den Raum, in dem ein Link aus einer anderen App geöffnet wird. Einstellungen › Workspaces & Pins.",
            ],
            better: [
                "Das Schalten von Bereichen ist mit vielen Tabs etwa dreimal schneller.",
                "Die Konten unter einem Anmeldefeld antworten ↓, ↑ und Return.",
                "Eine Seitenrolle in Google Sheets scrollt das Blatt, anstatt zurückzugehen.",
            ],
            fixed: [
                "Swish und andere Fenstermanager verschieben das Fenster und ⌃⌘F.",
                "Teams 'Geteilte Tab, PDFs, die nicht mehr zoomen, und Zotero Connector.",
                "⌘S die versteckte Seitenleiste vergessen und Rechtschreibung korrigiert mit Korrektur aus.",
                "Ein Absturz auf macOS 27.2.",
            ]
        ),
        Notes(
            version: "1.0.15", date: "18 November 2026",
            headline: "Raumverläufe, funktionierende Erweiterungen, Codierungsagenten und ein Tag Ihrer Fixes.",
            new: [
                "Ein Gradient oder eine stärkere Farbe für einen Raum. Das Menü des Raumes › Farbe ...",
                "Die gleichen Tabs in jedem Fenster. Einstellungen › Tabs.",
                "⌘1–⌘9 Schaltarbeitsbereiche, wie in Arc. Einstellungen › Workspaces & Pins.",
                "E-Mail-Links in Gmail, Outlook.com, Fastmail oder Proton Mail geöffnet. Einstellungen › Allgemein.",
                "Wählen Sie, wo jede Erweiterung läuft: alle Websites, einige oder auf Klick. Einstellungen › Erweiterungen.",
                "Claude Code oder Codex können in eigenen Tabs durchsuchen, während Sie zuschauen. Einstellungen › Über › Entwickler.",
            ],
            better: [
                "Seiten laden schneller mit Erweiterungen.",
                "Spreizen Sie zwei Finger auf einem Blick, um es als Tab zu öffnen.",
                "Ein Rechtsklick an einer beliebigen Stelle in der Tab-Seitenleiste hat ein Menü.",
            ],
            fixed: [
                "Eagle, Cosmos, Raindrop.io, Sprachreaktor und Voice-over-Übersetzung.",
                "Melden Sie sich bei X mit ausgeschalteten Passkeys und 1Password-Passkeys an.",
                "Claudes Seitenverkleidung hat einmal unterschrieben.",
                "Erweiterungen öffnen ihren willkommens-tab bei jedem start wieder.",
            ]
        ),
        Notes(
            version: "1.0.14", date: "17 November 2026",
            headline: "Live-Ordner, Ihr eigener Stil für eine Website, Raumfarben am Fenster und Ihre Fixes.",
            new: [
                "Live-Ordner: ein Ordner in den angehefteten Zeilen, der sich aus einem Feed füllt. Rechtsklicken Sie auf eine angeheftete Zeile › New Live Folder ...",
                "Ihr eigenes CSS für eine Website, wie Arc's Boosts. Schalten Sie es in Einstellungen ein › Browsing.",
                "Bewahren Sie die Seite als Karte im Vollbild auf. Einstellungen › Aussehen › Fenster.",
                "⌘-Klick auf einen Pin öffnet eine neue Tab, wie in Arc. Einstellungen › Workspaces & Pins.",
            ],
            better: [
                "Ein Raum mit einer Farbe gibt dem Fenster eine schwache Wäsche davon.",
            ],
            fixed: [
                "⌘1–⌘9 Zählen der geschlossenen Tabs einer Gruppe.",
                "Die Löschtaste ⌫ verlässt beim Schreiben nicht mehr die aktuelle Seite.",
                "Erweiterung Popups, die sich öffnen, wie Inoreader.",
            ]
        ),
        Notes(
            version: "1.0.13", date: "17 November 2026",
            headline: "Ordner in gepinnten Zeilen, Split View mit vier Seiten, Synchronisierung zwischen Ihren Macs und Ihren Fixes.",
            new: [
                "Synchronisieren Sie Ihre Bereiche, Pins, Lesezeichen und einige Einstellungen zwischen Ihren Macs durch einen Ordner, den sie gemeinsam verwenden. Einstellungen › Allgemein.",
                "Ordner in gepinnten Reihen, wie in Arc. Einstellungen › Workspaces & Pins.",
                "Erfassen... im Menü Ansicht: ein Bild von einem Teil einer Seite oder alles davon.",
                "Befehle im Adressfeld als Arc's Command Bar.",
                "Archivierte Tabs: Die Tabs Search für 30 Tage von selbst geschlossen.",
                "Eine Farbe für jeden Raum, aus dem Menü des Raums.",
                "Das Adressfeld von jeder App, mit einem eigenen Schlüssel. Einstellungen › Tastatur & Maus.",
            ],
            better: [
                "Split View hält bis zu vier Seiten.",
                "Das Wechseln der Tabs zeigt die Seite früher an.",
                "Eine neue Installation beginnt mit den Tabs an der Seite und Links von anderen Apps in einem kleinen Fenster.",
            ],
            fixed: [
                "⌘T öffnet seine Seite in einer Gruppe, von einem leeren Tab dort links.",
                "Ein Fenster mit ⌘N, auf das die Menüs nicht reagiert haben.",
                "Systemsteuerung für YouTube speichert seine Switches nicht.",
                "Das Floating Video kommt in seinem Tab klein zurück.",
                "Ein Link von einer anderen App, der das Fenster des Browsers neben seinem kleinen aufruft.",
            ]
        ),
        Notes(
            version: "1.0.12", date: "9 November 2026",
            headline: "Ihre Kontaktdaten in Formularen, ein Tab wurde wieder über die Oberseite gezogen und Ihre Fixes.",
            new: [
                "Ihre Karte in Kontakte unter einem Feld für Ihren Namen, E-Mail, Telefon oder Adresse, wie in Safari. Schalten Sie es in Einstellungen › Passwörter.",
                "Öffnen Sie All in New Tabs am Fuße jedes Ordners im Menü Lesezeichen.",
            ],
            better: [
                "Ein Tab, der von seiner Zeile oder Seitenleiste getragen wird, geht mit dem Zeiger.",
                "Seiten mit vielen Frames laden schneller mit Erweiterungen wie 1Password.",
            ],
            fixed: [
                "Eine Tab über die Oberseite, die nicht gezogen werden konnte, das Fenster stattdessen bewegen, mit Tabs geben, wenn auf gedrückt.",
            ]
        ),
        Notes(
            version: "1.0.11", date: "9 November 2026",
            headline: "Senden Sie Links zu einem Space, einen Proxy für den gesamten Browser, ein schnelleres Fenster mit vielen Tabs und Ihre Fixes.",
            new: [
                "Senden Sie Links zu einem Space, wie in Arc: die von Ihnen ausgewählten Sites werden in ihrem Space geöffnet, in Einstellungen › Workspaces & Pins oder im Rechtsklick-Menü einer Tab.",
                "Ein HTTP- oder SOCKS5-Proxy für den gesamten Browser, in Einstellungen › Privatsphäre.",
                "Bring Things Over kann die Tabs Helium, Chrome oder einen anderen Chromium-Browser mit ihren Gruppen öffnen.",
                "Ein ⌥-Klick auf einen Tab öffnet ihn in der geteilten Ansicht neben der aktuellen Seite.",
                "Ersetzen Sie die Seite eines Pins durch diejenige, die er zeigt, aus dem Rechtsklick-Menü des Pins.",
            ],
            better: [
                "Das Eingeben des Adressfelds und das Wischen zwischen den Bereichen bleiben bei vielen geöffneten Tabs schnell.",
                "Ihre Website-Verknüpfungen werden angeboten, wie Sie tippen, wie die eingebauten Websites.",
                "Die Tab-Seitenleiste hat keine Scrollleiste, da die Tabs oben drüber liegen.",
                "Zeigen Sie, wie weit Sie gelesen haben, ist ausgeschaltet, es sei denn, Sie schalten es ein.",
                "Passkeys und gespeicherte Passwörter werden sorgfältiger gehandhabt, und die Websites, die Sie anmelden, bleiben außerhalb des Mac-Protokolls.",
            ],
            fixed: [
                "⌘-Klicken Sie auf das Öffnen eines Links in der gleichen Tab in einigen Geschäften.",
                "Das Floating-Video flackert, wenn es aus der Seite herauskommt.",
                "Schließen eines Fensters direkt nach der Verwendung, indem es die Pins seines Raumes wegnimmt.",
                "Und mehr, von Ihren Nachrichten und Pull Requests.",
            ]
        ),
        Notes(
            version: "1.0.10", date: "8 November 2026",
            headline: "Site-Berechtigungen in der Site-Karte, Claude in Chrome kann in Search handeln, ⇧⌘T bringt Tabs zurück, wie sie waren, und Ihre Korrekturen.",
            new: [
                "In den Website-Informationen lässt sich der Zugriff auf Kamera, Mikrofon, Standort und Mitteilungen jeweils auf „Nachfragen“, „Erlauben“ oder „Blockieren“ stellen.",
                "Bestätigungscodes aus Apples App „Passwörter“ erscheinen unter dem zugehörigen Eingabefeld.",
                "Wählen Sie die Sprachseiten werden übersetzt in, in Einstellungen › Browsing.",
                "Shift-Return sucht mit einer zweiten Engine, wenn Sie eine in Einstellungen › Browsing auswählen.",
                "Kopieren Sie die Adresse im Rechtsklick-Menü eines Downloads.",
                "Nach Auswahl einer Website mit der Tabulatortaste zeigt die Adressleiste frühere Suchanfragen auf dieser Website an. Sie stammen ausschließlich von diesem Mac.",
            ],
            better: [
                "Das Adressfeld sagt, wohin Return geht, und der Schlüssel, der es angehoben hat, legt es weg.",
                "⇧⌘T bringt einen Tab mit seinem Rücken und Vorwärts zurück und bringt Einstellungen, Verlauf und die anderen Seiten von Search zurück.",
                "Das Ausschalten des Blockers für eine Site ist ein Schalter in der Site-Karte.",
                "Mit Tabs zeigen: Letters, ein Tab-Brief ist neben seinem Titel.",
                "⌘S rutscht die Seitenleiste auf einmal, und das Halten eines Lesezeichens stoppt ein Fenster mit vielen Tabs nicht mehr.",
                "Ziehen Sie eine von mehreren ausgewählten Tabs trägt sie alle.",
                "Der Download-Ordner eines Spaces ist ein Downloads-Untermenü im Menü.",
            ],
            fixed: [
                "Aktionen von „Claude in Chrome“ funktionieren wieder. Zuvor scheiterten sie mit der Meldung, dass keine Tabs zum Gruppieren vorhanden seien.",
                "Discord, das Sie abmeldet, wenn Sie die Seitenleiste mit herausgeladen haben.",
                "Ein Video auf einem Fernseher oder zweiten Display, das sich auflöst, wenn Sie in einer anderen App auf diesem Bildschirm arbeiten.",
                "Eine Tab, die an einem anderen oder einem Split View-Paar vorbeigetragen wird, das vom Zeiger wegdriftet.",
                "Video oder Musik eines geschlossenen Tabs, die im Hintergrund abgespielt werden.",
                "GitLab und ähnliche Seiten werden auch bei aktivem uBlock Origin Lite wieder vollständig dargestellt.",
                "Ein Wach-Tab, der gezeigt wird, zoomte hinein und ein Fenster blieb nach dem Vollbild eines Videos stecken.",
                "Und viele mehr, die meisten von Ihren Nachrichten und Pull-Anfragen.",
            ]
        ),
        Notes(
            version: "1.0.9", date: "4 November 2026",
            headline: "Claude in der Seitenverkleidung, Profile in einem Fenster und Ihre Fixes.",
            new: [
                "Profile in einem Fenster, wie in Arc, wenn Sie es in Einstellungen › Workspaces & Pins aktivieren.",
                "Downloads können sich über den Button oder in der Seitenleiste schwimmend öffnen.",
                "Löschen Sie im Rechtsklick-Menü eines Pins.",
            ],
            better: [
                "Claude in Chromes Seitenbereich ist angemeldet, wenn Ihre Tabs sind.",
                "Adressvorschläge passen Wörter überall im Titel einer Seite und vergeben Tippfehler.",
                "⌘R lädt die Seite in einem Blick neu und das Menü eines Links beginnt mit Open Link in New Tab.",
                "Ein Video wird beim Wechseln der Bereiche floaten, wenn das automatische Floating eingeschaltet ist.",
            ],
            fixed: [
                "Kopieren Sie Bildkopien auf einmal, wobei ein großes Bild bis zu einer Minute dauerte.",
                "Google Docs und Sheets sind scharf auf macOS 26.3 und früher.",
                "Eine Pin bleibt nicht mehr mitten im Schleppen stecken und eine Seite bleibt nach einem Zurückschwenken nicht mehr verschoben.",
                "Eine Seite, die immer wieder abstürzt, stoppt das Nachladen und sagt es.",
                "Und viele mehr, die meisten von Ihren Nachrichten und Pull-Anfragen.",
            ]
        ),
        Notes(
            version: "1.0.8", date: "2 November 2026",
            headline: "Ihre Fixes, durch das Dutzend, und ein paar kleine Dinge.",
            new: [
                "Öffnen Sie den Link in Split View im Rechtsklick-Menü eines Links.",
                "Schließen Sie Tabs unten, neben anderen Tabs schließen.",
                "Datei › Seite speichern als... hält eine Seite als ein Webarchiv.",
                "Das Schließen eines Tabs kann Sie zu dem Tab zurückbringen, den Sie zuvor hatten, wenn Sie ihn einschalten.",
            ],
            better: [
                "Lesezeichen im Adressfeld, während Sie nach Name oder Adresse eingeben.",
                "Links, die hinter einer Seite geöffnet werden, gehen danach in der Reihenfolge, in der Sie sie angeklickt haben.",
                "⌘W schließt alle in der Seitenleiste ausgewählten Tabs. Tabs in Gruppen werden dabei ausgeblendet und bleiben in der Gruppe erhalten.",
                "Schließen des letzten Fensters lässt seine Seiten schlafen, wie Safari und Chrome tun.",
            ],
            fixed: [
                "Das Eingeben eines neuen Tabs hört nicht mehr mit einem Piepton nach den ersten Buchstaben auf.",
                "Die Seite unter einem Blick reagiert nicht mehr auf den Zeiger.",
                "1Password beendet Search unter macOS 15 nicht mehr. Die Seitenleisten von Claude und ChatGPT sowie Vimium C funktionieren wieder.",
                "Bild in der Schaltfläche des Bildes führt Sie zurück zum Video, und ein angehaltenes Vollbildvideo macht Klicks.",
                "Und viele mehr, die meisten von Ihren Nachrichten und Pull-Anfragen.",
            ]
        ),
        Notes(
            version: "1.0.7", date: "25 October 2026",
            headline: "Einstellungen als Seite, Profile, Seitenübersetzung, Apple Passwords und YouTube ohne Werbung.",
            new: [
                "Einstellungen, Verlauf, Downloads, Lesezeichen und Passwörter öffnen sich jeweils in einem eigenen Tab. Die Einstellungen sind in Abschnitte gegliedert und mit ⌘F durchsuchbar.",
                "Profile: Jeder behält seine eigenen Bereiche, Anmelder, Historie und Lesezeichen, einen pro Fenster.",
                "Über das Kontextmenü lässt sich eine Seite direkt auf dem Mac übersetzen. Dabei werden keine Daten übertragen.",
                "Ihre Passwörter aus der Apple Passwords App, unter dem Anmeldefeld.",
                "Shield blockiert die YouTube-Anzeigen.",
                "Der aktive Tab zeigt die zugehörige Website an. Unverschlüsselte HTTP-Adressen und leicht verwechselbare Namen bleiben immer sichtbar.",
                "Eine Site in der Seitenleiste, eine Seitenleiste nur mit Symbolen, fragen Sie nach dem Beenden, Tab-Nummern während ⌘ gehalten wird.",
                "Kopieren Sie Clean Link, Fold All Groups, Move Group to Space, ⌃Tab auf einem eigenen Schlüssel, Öffnen Sie 2 Tabs in Split View.",
            ],
            better: [
                "Für die geteilte Ansicht, Tabgruppen und weitere Funktionen entfällt das manuelle Einschalten. Angeheftete Tabs behalten standardmäßig ihre ursprüngliche Website.",
                "Tabs lassen sich zum Anheften in den oberen Bereich und von dort zurück in die Tabliste ziehen. Kleine Griffe markieren die verstellbaren Ränder.",
                "Ein anruf behält seine kamera und seinen ton, wenn sie die tabs wechseln.",
                "Der Lesemodus hält Bilder und Diagramme und folgt hell und dunkel.",
            ],
            fixed: [
                "Gespeicherte Konten werden unter dem Anmeldefeld erneut angezeigt und nur in echten Anmeldefeldern.",
                "Websites erhalten nach Freigabe den Standort. Links zu Dateien in anderen Ordnern lassen sich öffnen.",
                "Die Sperrseiten von Norma und anderen Erweiterungen erscheinen wieder. Filterregeln von Erweiterungen führen nicht mehr zu leeren Seiten.",
                "Und viele mehr, die meisten von Ihren Nachrichten und Pull-Anfragen.",
            ]
        ),
        Notes(
            version: "1.0.6", date: "24 October 2026",
            headline: "Eine Seitenplatte, blockierte Pop-ups, die Sie öffnen können, und einen Monat Ihrer Fixes. Was neu ist, ist ausgeschaltet, bis Sie es einschalten, und die Karte nach dem Update bietet es an.",
            new: [
                "Das Seitenpanel einer Erweiterung, wie in Chrome: Claudes, ChatGPTs oder Siders Panel öffnet sich neben der Seite anstelle von einem Tab.",
                "Blockiert Search ein automatisch geöffnetes Pop-up, erscheint neben dem Tabtitel ein Hinweis mit „Öffnen“ und „Immer erlauben“, wie in Safari.",
                "Vorschläge von Ihrer Suchmaschine, wie Sie tippen, nie aus einem privaten Tab.",
                "Erweiterungen in privaten Tabs, jede mit eigenem Schalter in Einstellungen › Erweiterungen.",
                "Angeheftete Tabs kehren zu ihrer Startseite zurück. Links zu anderen Websites öffnen sich in einer Vorschau. Angeheftete Tabs können über allen Arbeitsbereichen stehen.",
                "Tabs können sich nach einer Weile schließen, und ausgewählte Seiten können wach bleiben.",
                "⇧⌘W schließt das Fenster, die Seitentasten der Maus ändern den Platz und Medienschlüssel erreichen die Seite.",
                "Neue Tabs oben oder unten, ein schwebendes ⌘T, geräumigere Tabs und im dunklen Modus abgedunkelte Lichtseiten.",
                "Wählen Sie mehrere Tabs mit ⌘- oder ⇧-Klick aus, exportieren Sie eine Seite als PDF und öffnen Sie sich mit dem Finder.",
            ],
            better: [
                "Die Seite als Karte kann ausgeschaltet werden, und der Vollbildmodus geht von Kante zu Kante.",
                "Das Verlassen des Vollbildes eines Videos geschieht in einem Zug.",
                "Pins in Bereichen, die Sie nicht im Schlaf sind und geben ihr Gedächtnis zurück.",
                "Ein Lesezeichen öffnet sich in einem eigenen Tab, niemals an der Stelle einer Pin.",
                "Claude in Chrome meldet sich an und meldet sich jedes Mal, wenn Search startet, wieder leise an.",
                "Stylus und Vimium C arbeiten.",
            ],
            fixed: [
                "Ein Pop-up, das von der Seite umgeschrieben wurde, die es geöffnet hat, wird nicht mehr die gespeicherten Passwörter dieser Website angeboten.",
                "Websites, die sie erlauben, ihren standort zu kennen, bekommen es.",
                "Beginnen Sie mit einem neuen Fenster, das Ihre Tab-Gruppen und benannten Tabs speichert.",
                "Ein Gmail-Link öffnet einen Tab, nicht zwei.",
                "Eine Videodatei, die geöffnet wird, während eine Seite abgespielt wird.",
                "Links zwischen Dateien auf Ihrem Mac geöffnet, und Links in AI Chats Antworten auch.",
                "Gespeicherte Konten werden mit Split View auf angezeigt.",
                "Ziehen Sie einen Tab über die Oberseite bewegt den Tab, nicht das Fenster.",
                "Und viele mehr, die meisten von Ihren Nachrichten und Pull-Anfragen.",
            ]
        ),
        Notes(
            version: "1.0.5", date: "14 October 2026",
            headline: "Neu sind die geteilte Ansicht, Zeilen für angeheftete Tabs, Mitteilungen und Bildschirmaufnahmen. Die Funktionen lassen sich nach dem Update über die Hinweiskarte einschalten.",
            new: [
                "Mit den Tabs an der Seite sitzt die Seite als Karte im Fenster, etwas abgesehen von der Seitenleiste.",
                "Split View: zwei Tabs nebeneinander. Ziehen Sie einen Tab an den linken oder rechten Rand einer Seite, wählen Sie in der geteilten Ansicht im Menü öffnen oder drücken Sie ⌥⌘N.",
                "Angeheftete Zeilen, wie in Arc: Ein Pin kann eine Zeile mit seinem Namen unter den Quadraten sein, und Clear schließt die Tabs unten.",
                "Websites können Benachrichtigungen senden und nach Ihrem Standort fragen, wie in Safari, Website für Website.",
                "Loom und andere Aufnahmeprogramme funktionieren wieder. macOS fragt bei jeder Aufnahme, was freigegeben werden soll. Eine Anzeige nennt die aufnehmende App und bietet „Stopp“ an.",
                "Search eine Website direkt aus dem Adressfeld, wie in Arc: geben Sie seinen Namen ein, dann Tab.",
                "Passkeys werden unter dem Anmeldefeld neben Ihren gespeicherten Passwörtern angezeigt.",
                "Anmeldungen, die zuerst nach Ihrem Namen oder nur nach einem Passwort fragen, bieten auch Ihre gespeicherten Konten an.",
                "Die Textersetzungen Ihres Mac funktionieren in Seiten, und Edit › Substitutions schaltet sie, intelligente Anführungszeichen und intelligente Bindestriche ein oder aus.",
                "Find sagt \"3 von 17\", malt jedes Spiel und kann Fall oder ganze Wörter zusammenbringen.",
                "Downloads pausieren und nehmen wieder auf.",
                "„Link in neuem Tab öffnen“ lässt den aktuellen Tab im Vordergrund. Mit gedrückter ⌥-Taste wechselt Search direkt zum neuen Tab.",
                "Search kann mit einem neuen Fenster beginnen: Ihre angehefteten Tabs, Tabgruppen und benannten Tabs und keine der anderen des letzten Mals.",
                "Intel Macs erhalten einen eigenen Download.",
            ],
            better: [
                "Search ist auf Größe ausgelegt, so dass all dies in 6,8 MB passt, und Seiten, die sich ständig ändern, wie ein Chat, der seine Antwort schreibt, bleiben schnell.",
                "Das Popup-Fenster einer Erweiterung öffnet sich wie in Chrome als kleines Fenster: ein Passwortmanager-Tresor, eine Anmeldung.",
                "Esc schließt einen neuen Tab, den Sie nicht verwendet haben, und Wörter, die in einen neuen Tab eingegeben wurden, warten auf Sie.",
                "Tampermonkey installiert Skripte über einen Link und SingleFile speichert Seiten erneut.",
                "Schließen Sie die Gruppe im Menü einer Tab-Gruppe, und ein ⇧⌘T bringt die gesamte Gruppe zurück.",
                "Float Videos hier nicht, in einer Website-Karte.",
                "Bringing Arc over behält seine Form: Angeheftete Seiten als angeheftete Zeilen, seine Ordner als benannte Tab-Gruppen.",
                "Zu viele angeheftete Erweiterungen schieben die Seitenleiste nicht mehr vom Bildschirm.",
                "Leeren Sie den Namen eines Lesezeichens und es ist sein Symbol allein auf der Lesezeichenleiste.",
            ],
            fixed: [
                "Ein Live-Video, auf X und anderswo, springt nicht mehr alle paar Sekunden.",
                "Das symbol einer website folgt der seite github ist im dunkeln, die ungelesene zählung eines chats und jeder port von localhost ist sein eigener.",
                "Pins, die von Arc mitgebracht wurden, tragen ihre Icons sofort.",
                "Die Tabs kommen nach dem Vollbild eines Videos zurück.",
                "Ein Ordner in der Lesezeichenliste öffnet sich ganz.",
                "Die Anmeldung mit einem Passkey funktioniert wieder auf GitHub.",
                "Bitwardens Passkey-Fenster, seine Synchronisierung und sein schmales Popup.",
                "Tasten in Spielen lassen den Mac nicht mehr piepen.",
                "Die Verlauf hält localhost:3000 und localhost:4000 auseinander.",
                "Copy Image funktioniert auf WhatsApp Web Fotos.",
                "Die Anmeldung zu Claudes Erweiterung endet auf claude.ai.",
                "Das Bookmarks-Menü behält seine Lesezeichen, während sich der Titel eines Tabs ständig ändert.",
                "Popovers halten ihre abgerundeten Ecken auf macOS 15.",
                "Sicherheitsverhärtung aus einem dritten sorgfältigen privaten Bericht und vielen kleineren Korrekturen.",
            ]
        ),
        Notes(
            version: "1.0.4", date: "27 September 2026",
            headline: "Search unterstützt jetzt mehrere Fenster. Die meisten neuen Funktionen sind zunächst ausgeschaltet und lassen sich nach dem Update über die Hinweiskarte aktivieren.",
            new: [
                "Several windows. ⌘N opens one with its own tabs; drag a tab out of the row, or use Move to Window in its menu, and it moves with its page as it is. Pinned tabs are the same in every window.",
                "Tab Gruppen und eine Seitenleiste rechts.",
                "⌃Tab zeigt die zuletzt verwendeten Tabs als Vorschaubilder, beginnend mit dem letzten Tab. Ein kurzes Drücken von ⌃Tab wechselt zurück zum vorherigen Tab.",
                "Ihre eigenen Tastenkombinationen, in Einstellungen › Shortcuts.",
                "Downloads zeigen, während sie passieren: ein kleiner Kreis füllt sich neben den anderen Tasten, und der Finder und das Dock zeigen auch den Fortschritt. Der Button kann dort für immer bleiben.",
                "Bringen Sie Dinge von Firefox, Zen, Helium, Comet, Opera, Chromes anderen Kanälen und Arc, seinen Bereichen und Pinned-Tabs oder von einer exportierten Datei mit.",
                "Site-Verknüpfungen: ein eigenes Wort, bevor eine Suche es an diese Website sendet, wie YT Cats an YouTube.",
                "Lesezeichen in der von Ihnen gewählten Reihenfolge, eigene Ordner und eine Karte, um ein Lesezeichen beim Hinzufügen zu benennen.",
                "Videos können auf einen Klick warten, und jede Website kann mit einem Zoom Ihrer Wahl beginnen.",
                "Ein Doppelklick auf eine angeheftete Tab führt sie zurück zu der Seite, an die sie angeheftet wurde.",
                "Halten Sie einen Rückwärts- oder Vorwärts-Swipe, um eine Seite aus der Verlauf auszuwählen.",
            ],
            better: [
                "Scrollen verlangt weit weniger vom Fenster, und eine Tab, die noch geladen wird, hält den Mac nicht mehr beschäftigt.",
                "Wo Links gehen, schauen Sie auf einen Link mit einem Shift-Klick und das Floating-Video in eine Ecke sind jetzt eingeschaltet.",
                "Tab-Manager und andere Erweiterungen sehen jeden Tab, in jedem Fenster.",
                "Fenster › Move & Resize und das Kacheln des Mac funktionieren mit dem Fenster von Search.",
                "⌘K öffnet immer die Liste Ihrer Tabs, unabhängig von der Seite.",
            ],
            fixed: [
                "⌘← und ⌘→ wieder zurück und vorwärts gehen.",
                "Links von Notion und anderen Apps bringen Search nach vorne.",
                "Adressen eines Dev-Servers, wie 0.0.0.0:3000, geöffnet.",
                "Die Tabs, die Sie beim Beenden hatten, sind diejenigen, die zurückkommen.",
                "Das x schließt einen Tab in der mit ⌘S weggefalteten Tab-Leiste.",
                "Korrekturen für 1Password, Bitwarden, NordPass, Passbolt, iCloud-Passwörter und die Claude-Erweiterung.",
                "Und viele kleinere Fixes.",
            ]
        ),
        Notes(
            version: "1.0.3", date: "24 September 2026",
            headline: "Sicherheit und das Mausrad.",
            new: [
                "Das Kopieren eines gespeicherten Passworts fragt nach Touch ID.",
            ],
            better: [
                "Ein Mausrad scrollt wieder reibungslos auf x.com und Seiten wie es.",
                "Die Verlauf beginnt sofort.",
                "Musik spielt weiter, wenn Sie Bereiche wechseln.",
                "Pop-ups brauchen einen Klick.",
            ],
            fixed: [
                "Die Löcher in den Bewertungen dieser Woche gefunden: Eine Erweiterung könnte Dateien außerhalb ihres eigenen Ordners lesen, und eine Seite oder eine Anzeige könnte eine andere App öffnen, ohne zu fragen.",
                "Bitwarden meldet sich bei einem selbst gehosteten Server an und Erweiterungs-Popups hören, was sich ändert, während sie geöffnet sind.",
                "Ein Link von Mail bringt Search nach vorne, und ein Vollbild-Video wird nicht mehr schwarz.",
                "Ihre Erweiterungen können jeweils bei ihrem nächsten Update erneut nach ihren Berechtigungen fragen.",
            ]
        ),
        Notes(
            version: "1.0.2", date: "24 September 2026",
            headline: "Passkeys, Passwortmanager und Google.",
            new: [
                "Die Passkey-Taste einer Website zeigt das eigene Passkey-Blatt des Mac: Touch ID, Ihr iPhone, ein Sicherheitsschlüssel.",
                "Search kann der Standardbrowser des Mac sein.",
                "Jedes Ausschalten, bis Sie es in Einstellungen einschalten: eine Lesezeichenleiste, ein Blick auf einen Link mit einem Shift-Klick, das Video, das Ihnen zu einer anderen App folgt, Seiten bei 120 Hz und wohin ein Link geht.",
                "Stummschalten Sie einen Tab, teilen Sie eine Seite, kopieren Sie einen Link als Markdown, die Rück- und Vorwärtsschaltflächen der Maus und Bereiche in der Leiste oben.",
            ],
            better: [
                "Schneller zu öffnen und neue Tabs in etwa 10 ms.",
                "Seiten sehen nichts von Safari, dass Safari sie nicht zeigt, und ein gespeichertes Passwort wird nur auf der eigenen Website angeboten.",
            ],
            fixed: [
                "Korrekturen für 1Password, Bitwarden und Proton Pass.",
                "Wenn Passkeys nach dem Update immer noch fehlschlagen, starten Sie Ihren Mac einmal neu.",
            ]
        ),
        Notes(
            version: "1.0.1", date: "23 September 2026",
            headline: "Das erste Update, das aus einem Tag Ihrer Antworten und Pull-Anfragen besteht.",
            new: [
                "Jedes Ausschalten, bis Sie es in Einstellungen einschalten: Bereiche, eine Seitenleiste, die sich versteckt, bis der Zeiger den Rand erreicht, und die Suchmaschine Ihrer Wahl.",
                "⌘S faltet die Seitenleiste weg, ein Mittelklick schließt einen Tab, ein Tab kann umbenannt werden und der Web Inspector befindet sich im Menü Ansicht.",
            ],
            better: [],
            fixed: [
                "Search öffnet sich wieder auf macOS 14.",
                "Die Anmeldung bei Google lädt die Seite nicht mehr immer wieder neu, wenn iCloud Passwords installiert ist.",
                "⌘1–⌘9 auf jedem Tastaturlayout, Tab zwischen den Feldern eines Formulars, ziehen Sie Tabs, einen Doppelklick oben entlang, um den Bildschirm zu füllen, und Piepton des Mac beim Tippen.",
            ]
        ),
        Notes(
            version: "1.0", date: "23 September 2026",
            headline: "Die erste Version. Ein Browser für den Mac mit nichts im Weg.",
            new: [
                "Tabs in einer Reihe oder an der Seite, angeheftete Tabs, die ihren Platz behalten, und ein Feld für Adressen und Suchanfragen.",
                "Search blockiert Werbung vor dem Laden und speichert Passwörter und Passkeys im Schlüsselbund.",
                "Elemente auf Webseiten lassen sich ausblenden. Für Artikel gibt es eine Leseansicht und für Videos ein schwebendes Fenster.",
                "Chrome-Erweiterungen aus dem Chrome Web Store, auf macOS 15.4 oder höher.",
                "Tabs, die Sie nicht für eine halbe Stunde Schlaf angesehen haben und geben ihr Gedächtnis zurück.",
                "Es läuft auf dem Motor bereits in macOS und wiegt 2,9 MB.",
            ],
            better: [],
            fixed: []
        ),
    ]
}

/// The card after an update, as simple as it can be (Drice, 28 Nov 2026:
/// it must not list what is new, the details live in Settings › What's
/// New): that Search was updated, one line, and the email box, in plain
/// view, for whoever hasn't left an email yet. Close, and a quiet way to
/// Settings › What's New.
struct WhatsNewCard: View {
    let release: WhatsNew.Release
    let close: () -> Void
    /// Settings › What's New.
    let settings: () -> Void
    /// A link from the card (the privacy page), opened in a tab.
    var open: (URL) -> Void = { NSWorkspace.shared.open($0) }
    /// For pictures: the email block's state, and whether it is offered
    /// whatever this Mac remembers.
    var optInStart: OptInForm.Phase = .idle
    var optInEmail = ""
    var optInForced: Bool? = nil
    /// Where "Don't show this after updates" is kept.
    @ObservedObject var prefs: Preferences = Shared.prefs

    /// The words on the card, short on purpose (WhatsNewTests holds them).
    static let title = "Search ist auf dem neuesten Stand"
    static let stopLabel = "Zeigen Sie dies nicht nach Updates"
    static let lines = ["Kleine Verbesserungen und Fehlerbehebungen.", "Adressen wie umbrel.local lassen sich jetzt öffnen."]

    /// The email block (OptIn.swift), read once as the card opens: offered
    /// on one card only (OptIn.cardOffers), and kept after an email is
    /// given, for its thanks.
    @State private var offering: Bool?
    @ObservedObject private var reach = OptIn.Reach.shared

    /// Left off while the Mac is offline, where a press could only fail.
    private var showsOptIn: Bool { (optInForced ?? offering ?? OptIn.cardOffers()) && (optInForced != nil || reach.online) }

    var body: some View {
        Plate(Self.title, width: 420, close: close) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Self.lines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if showsOptIn {
                    OptInBlock(source: .whatsNew, open: open, start: optInStart, startEmail: optInEmail)
                }
            }
        } foot: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Button("Sehen Sie, was sich geändert hat", action: settings)
                        .buttonStyle(.plain)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.muted)
                        .accessibilityLabel("Sehen Sie, was sich geändert hat, in den Einstellungen")
                    Spacer()
                    Pill("Schließen", filled: true, action: close)
                        .keyboardShortcut(.defaultAction)
                        .accessibilityLabel("Schließen")
                }
                Button { prefs.updateNote.toggle() } label: {
                    HStack(spacing: 6) {
                        Image(systemName: prefs.updateNote ? "square" : "checkmark.square.fill")
                            .font(.system(size: 12))
                        Text(Self.stopLabel)
                            .font(.system(size: 11.5))
                    }
                    .foregroundStyle(Palette.muted)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Self.stopLabel)
                .accessibilityValue(prefs.updateNote ? "off" : "on")
                .accessibilityAddTraits(.isButton)
            }
        }
        .onExitCommand(perform: close)
        .onAppear {
            if offering == nil { offering = OptIn.cardOffers() }
            // Seen once is enough: the next version's card leaves it out.
            if optInForced == nil, showsOptIn { OptIn.markShown() }
        }
    }
}

/// The highlights, one per row: a small symbol, a bold title and one
/// sentence. The card and Settings › What's New draw the same list.
struct HighlightList: View {
    let highlights: [WhatsNew.Highlight]

    var body: some View {
        VStack(alignment: .leading, spacing: 13) {
            ForEach(highlights, id: \.title) { item in
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: item.symbol)
                        .font(.system(size: 14, weight: .regular))
                        .foregroundStyle(Palette.muted)
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Palette.ink)
                        Text(item.text)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(item.title). \(item.text)")
            }
        }
    }
}

/// Every version's notes, newest first: Settings › About › What's New…
struct ReleaseNotesPanel: View {
    let close: () -> Void

    var body: some View {
        Plate("Neuigkeiten", width: 560, close: close) {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    ForEach(WhatsNew.notes, id: \.version) { note in
                        version(note)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            }
            .listHeight(480)
        }
    }

    private func version(_ note: WhatsNew.Notes) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Search \(note.version)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Palette.ink)
                if !note.date.isEmpty {
                    Text(note.date)
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.faint)
                }
            }
            Text(note.headline)
                .font(.system(size: 13))
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            list("Neu", note.new)
            list("Better", note.better)
            list("Fixed", note.fixed)
        }
    }

    @ViewBuilder
    private func list(_ title: String, _ lines: [String]) -> some View {
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 5) {
                Text(title)
                    .font(.system(size: 11.5, weight: .medium))
                    .foregroundStyle(Palette.muted)
                ForEach(lines, id: \.self) { line in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("•").foregroundStyle(Palette.faint)
                        Text(line)
                            .foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .font(.system(size: 12.5))
                }
            }
        }
    }
}
