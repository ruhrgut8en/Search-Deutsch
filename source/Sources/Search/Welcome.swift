import SwiftUI

/// The first time. Four short pages over the window, in the app's own
/// language: what this is, what to bring over, how to hold it, and whether
/// links from other apps should come here — and a fifth, until an email has
/// been given once, offering the iPhone beta and news by email (OptIn.swift).
/// Nothing is asked twice, and every page can be skipped.
///
/// The first page also holds Sync with iCloud and Handoff, on for a new
/// install (SyncDefault.swift): there, before Skip or Continue, so nobody
/// leaves without having seen them. They take effect when the welcome is
/// left, however it is; nothing goes anywhere while it is up.
struct WelcomePanel: View {
    @ObservedObject var browser: Browser
    @ObservedObject var prefs: Preferences

    @State private var page = 0
    // Sync with iCloud and Handoff, as they will be once the welcome is
    // left (SyncDefault.starts).
    @State private var syncs = SyncDefault.startsNow().sync
    @State private var handsOff = SyncDefault.startsNow().handoff
    @State private var forward = true

    // Bringing things over. Nil until one is picked, which means the first:
    // finding them looks through each browser's folders, and as an initial
    // value that ran every time the panel was made, the first window's
    // included, for a page that isn't showing yet.
    @State private var source: ImportSource?
    @State private var wantsPasswords = true
    @State private var wantsHistory = true
    @State private var wantsBookmarks = true
    @State private var bringing = false
    @State private var brought: String?

    // The default browser.
    @State private var isDefault = Links.isDefault
    @State private var asked = false

    private var importsPasswords: Bool { (source ?? ImportSource.installed().first)?.importsPasswords ?? false }

    /// Read once: the email page stays to the end once it is there, for
    /// its thanks.
    @State private var offersEmail = OptIn.offered()
    /// For pictures: the page to open at, and the email page's state.
    var startPage = 0
    var optInStart: OptInForm.Phase = .idle
    var optInEmail = ""
    @State private var began = false

    /// Set Up Like Arc from the welcome: what it turned on, for its line
    /// and Undo. Nothing changes unless it is pressed.
    @State private var arcSaid: String?
    @ObservedObject private var likeArc = LikeArc.shared

    private var pages: Int { offersEmail ? 5 : 4 }

    var body: some View {
        ZStack {
            Palette.ground.ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 0)
                ZStack {
                    switch page {
                    case 0: welcome
                    case 1: bring
                    case 2: hold
                    case 3: links
                    default: early
                    }
                }
                .frame(maxWidth: 520)
                .id(page)
                .transition(.asymmetric(
                    insertion: .offset(x: forward ? 40 : -40).combined(with: .opacity),
                    removal: .offset(x: forward ? -40 : 40).combined(with: .opacity)
                ))
                Spacer(minLength: 0)
                foot
            }
            .padding(40)
        }
        .animation(Motion.glide, value: page)
        .transition(.opacity)
        .onAppear {
            guard !began else { return }
            began = true
            page = min(startPage, pages - 1)
        }
    }

    // MARK: - the pages

    private var welcome: some View {
        VStack(spacing: 22) {
            Plate(size: 72)
            VStack(spacing: 10) {
                Text("Search Deutsch")
                    .font(.system(size: 34, weight: .medium))
                    .foregroundStyle(Palette.ink)
                Text("Ein schlanker Browser mit der WebKit-Engine deines Mac. So bleibt mehr Platz für die Webseite.")
                    .font(.system(size: 14.5))
                    .foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.center)
                    .lineSpacing(3)
                    .frame(maxWidth: 400)
            }
            devices
                .padding(.top, 10)
        }
    }

    /// Sync with iCloud and Handoff, in sight before anything starts.
    private var devices: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 14) {
                Choice("Mit iCloud synchronisieren", "In dieser lokalen Fassung ist die iCloud-Synchronisierung nicht verfügbar.", on: $syncs, plain: true)
                Rule(inset: 0)
                Choice("Handoff", "Zeigt die aktuelle Seite auf deinem iPhone und iPad an.", on: $handsOff, plain: true)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(Palette.wash, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            Text("Du kannst diese Optionen auch unter Einstellungen › Allgemein prüfen.")
                .font(.system(size: 11.5))
                .foregroundStyle(Palette.muted)
                .padding(.horizontal, 4)
        }
        .frame(maxWidth: 440)
    }

    private var bring: some View {
        VStack(alignment: .leading, spacing: 22) {
            heading("Daten importieren", "Passwörter werden im Schlüsselbund gespeichert. Lesezeichen findest du im Menü und der Verlauf ergänzt Adressen. Dein bisheriger Browser bleibt unverändert.")

            let sources = ImportSource.installed()
            let unreadable = Chromium.unreadable()
            if sources.isEmpty {
                if unreadable.isEmpty {
                    Text("Auf diesem Mac wurde kein anderer Browser gefunden.")
                        .font(.system(size: 13))
                        .foregroundStyle(Palette.faint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                VStack(alignment: .leading, spacing: 14) {
                    if sources.count > 1 {
                        Segmented(
                            options: sources.map { ($0, $0.name) },
                            selection: Binding(get: { source ?? sources[0] }, set: { source = $0 })
                        )
                    } else {
                        Text("Aus \(sources[0].name)")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                    }
                    // What can come from it at all; spaces and open tabs
                    // are in the full sheet (File › Bring Things Over…).
                    Text("Aus \((source ?? sources[0]).name) verfügbar – \((source ?? sources[0]).canBringLine.lowercased())")
                        .font(.system(size: 12))
                        .foregroundStyle(Palette.faint)
                    if importsPasswords {
                        Choice("Passwörter", "macOS fragt einmal nach dem Schlüsselbundzugriff", on: $wantsPasswords)
                    } else {
                        Text((source ?? sources[0]).passwordsInPasswordsApp
                             ? "\((source ?? sources[0]).name) speichert Passwörter in der App „Passwörter“. Exportiere sie dort und importiere anschließend die Datei."
                             : "Passwörter aus \((source ?? sources[0]).name) werden noch nicht unterstützt.")
                            .font(.system(size: 13)).foregroundStyle(Palette.muted)
                    }
                    Choice("Lesezeichen", "Einschließlich Ordnern über die Lesezeichentaste erreichbar", on: $wantsBookmarks)
                    Choice("Verlauf", "Die letzten Seiten zur Adressvervollständigung", on: $wantsHistory)
                }

                HStack(spacing: 12) {
                    Big(bringing ? "Import läuft …" : "Importieren", filled: true) { bringAll() }
                        .disabled(bringing || brought != nil || !((importsPasswords && wantsPasswords) || wantsHistory || wantsBookmarks))
                    if bringing { Ring(size: 10) }
                    if let brought {
                        Text(brought)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.muted)
                            .transition(.opacity)
                    }
                }
                .animation(Motion.settle, value: brought)
            }

            if !unreadable.isEmpty {
                Text(unreadable.map(\.message).joined(separator: "\n"))
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.faint)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Safari, a browser on another Mac, one Search can't read: what
            // it exported, bookmarks, passwords or Safari's own ZIP.
            Pill("Aus einer exportierten Datei …") { browser.importFile() }
        }
    }

    private var hold: some View {
        VStack(alignment: .leading, spacing: 22) {
            heading("Wo sollen die Tabs stehen?", "Du kannst die Tabs seitlich oder oben anzeigen. Mit ⇧⌘S wechselst du jederzeit die Ansicht.")
            HStack(spacing: 12) {
                Way(title: "Seitenleiste", sidebar: true, glyph: prefs.glyph, chosen: prefs.sidebar) {
                    withAnimation(Motion.glide) { prefs.sidebar = true }
                }
                Way(title: "Tableiste", sidebar: false, glyph: prefs.glyph, chosen: !prefs.sidebar) {
                    withAnimation(Motion.glide) { prefs.sidebar = false }
                }
            }
            HStack(spacing: 12) {
                Text("Tabdarstellung")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)
                Segmented(options: Glyph.allCases.map { ($0, $0.title) }, selection: $prefs.glyph)
            }
            arcCard
        }
    }

    /// Coming from Arc? One button for Arc's way (LikeArc), optional like
    /// everything here: Continue goes on without it.
    private var arcCard: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 3) {
                Text("Umstieg von Arc")
                    .font(.system(size: 13.5))
                    .foregroundStyle(Palette.ink)
                Text(arcSaid ?? "Tabs links, Bereiche, angeheftete Zeilen und Funktionen aus Arc wie die Vorschau, schwebende Videos und Schließen nach 12 Stunden.")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            if arcSaid != nil, likeArc.undoable(prefs) {
                Big("Rückgängig") {
                    withAnimation(Motion.glide) { likeArc.undo(prefs) }
                    arcSaid = nil
                }
            } else if prefs.looksLikeArc {
                Text(arcSaid == nil ? "Wie Arc einrichten" : "")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.faint)
            } else {
                Big("Wie Arc einrichten") {
                    arcSaid = LikeArc.said(withAnimation(Motion.glide) { likeArc.setUp(prefs) })
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Palette.hairline, lineWidth: 1))
        .animation(Motion.settle, value: arcSaid)
    }

    private var links: some View {
        VStack(alignment: .leading, spacing: 22) {
            heading("Links aus anderen Apps", "macOS öffnet Links aus Mail, Slack oder PDF-Dateien im Standardbrowser. Dafür kannst du Search Deutsch auswählen.")
            HStack(spacing: 12) {
                if isDefault {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .medium))
                        Text("Search ist dein Standardbrowser")
                    }
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.ink)
                } else {
                    Big("Als Standardbrowser festlegen", filled: true) {
                        asked = true
                        Links.becomeDefault { _ in isDefault = Links.isDefault }
                    }
                    if asked, !isDefault {
                        Text("macOS fragt noch einmal nach")
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.faint)
                    }
                }
            }
            .animation(Motion.settle, value: isDefault)

            VStack(alignment: .leading, spacing: 8) {
                Text("Tipps für den Einstieg")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Palette.faint)
                    .textCase(.uppercase)
                    .tracking(0.6)
                    .padding(.top, 6)
                Key("⌘T", "Neuen Tab öffnen und eine Adresse oder einen Suchbegriff eingeben.")
                Key("⌘K", "Alle offenen Tabs nach Namen durchsuchen.")
                Key("⌘,", "Einstellungen öffnen und mit ⌘F durchsuchen.")
                Key("⌃1", "Bereiche trennen Tabs und Anmeldungen. Aktiviere sie unter Einstellungen › Bereiche und Pins.")
                Key("⌥⌘N", "Teile die Ansicht mit ⌥-Klick auf einen Tab oder ziehe einen Tab auf die Seite. Mit ⌃⌘← und ⌃⌘→ wechselst du die Seite. ⌥⌘N hebt die Teilung auf.")
                Key("⌘O", "Links aus anderen Apps öffnen sich in einem kleinen Fenster. Mit ⌘O übernimmst du sie als Tab.")
                Key("⌘L", "Suchvorschläge beim Tippen kannst du unter Einstellungen › Surfen einschalten.")
                Key("⌘", "Zeigt beim Gedrückthalten Tabnummern für ⌘1–9 an. Die Option findest du unter Einstellungen › Tabs.")
                Key("⌘,", "Unter Einstellungen › Designs kannst du ein Hintergrundbild für neue Tabs wählen.")
                Key("⌘1", "Durch erneutes Drücken zum vorherigen Tab zurückkehren.")
                Key("⇧⌘P", "Video im Fenster oder als Bild im Bild anzeigen. Du findest die Auswahl unter Einstellungen › Surfen.")
                Key("⌃-click", "Webseiten im Seitenpanel öffnen. Klicke mit der rechten Maustaste auf einen Tab und wähle „Im Seitenpanel öffnen“.")
                Key("⌘Q", "Die Rückfrage vor dem Beenden lässt sich unter Einstellungen › Allgemein aktivieren.")
                Key("⌘,", "Apple-Passwörter über Einstellungen › Passwörter beim Anmelden anbieten.")
                if PageTranslator.available {
                    Key("⌃-click", "Seite lokal auf diesem Mac übersetzen. Wähle im Kontextmenü „Seite übersetzen“.")
                }
                if AI.shipped {
                    Key("⌘,", "Zusammenfassungen und Fragen zur Seite mit KI.")
                }
            }
        }
    }

    /// Light, and skippable like every page: Start browsing goes on
    /// without it (OptIn.swift).
    private var early: some View {
        OptInWelcomePage(start: optInStart, startEmail: optInEmail) { url in
            finish()
            _ = browser.open(url, foreground: true)
        }
    }

    // MARK: - the bottom edge

    private var foot: some View {
        HStack(spacing: 14) {
            HStack(spacing: 6) {
                ForEach(0..<pages, id: \.self) { i in
                    Circle()
                        .fill(i == page ? Palette.ink : Palette.faint.opacity(0.6))
                        .frame(width: 6, height: 6)
                }
            }
            Spacer()
            if page > 0 {
                Button("Zurück") { forward = false; page -= 1 }
                    .buttonStyle(.plain)
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)
            }
            if page < pages - 1 {
                Button("Überspringen") { finish() }
                    .buttonStyle(.plain)
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.muted)
            }
            Big(page < pages - 1 ? "Weiter" : "Surfen starten", filled: true) {
                if page < pages - 1 { forward = true; page += 1 } else { finish() }
            }
            .keyboardShortcut(.defaultAction)
        }
        .frame(maxWidth: 520)
    }

    // MARK: - doing

    private func bringAll() {
        guard let source = source ?? ImportSource.installed().first else { return }
        // The profile used most recently, without asking: the sheet in
        // Settings › Passwords is where another is chosen.
        let profile = source.usual
        bringing = true
        var lines: [String] = []
        let group = DispatchGroup()
        if wantsPasswords && source.importsPasswords {
            group.enter()
            DispatchQueue.global(qos: .userInitiated).async {
                let outcome = Result { try source.read(profile: profile) }
                DispatchQueue.main.async {
                    switch outcome {
                    case .success(let found):
                        let kept = browser.keep(found)
                        ImportRecords.note(source.name, passwords: kept)
                        lines.append("\(kept) Passwörter" + (found.undecrypted > 0 ? " (\(found.undecrypted) konnten nicht entschlüsselt werden)" : ""))
                    case .failure(Chromium.Trouble.noPassphrase):
                        lines.append("Kein Zugriff auf Passwörter. Erlaube den Zugriff und versuche es erneut.")
                    case .failure(Mozilla.Trouble.primaryPassword):
                        lines.append("Passwörter aus \(source.name) sind durch ein Hauptpasswort geschützt. Exportiere sie dort und importiere die CSV-Datei.")
                    case .failure:
                        lines.append("Keine lesbaren Passwörter gefunden.")
                    }
                    group.leave()
                }
            }
        }
        if wantsBookmarks {
            lines.append("\(browser.takeBookmarks(from: source, profile: profile).added) Lesezeichen")
        }
        if wantsHistory {
            group.enter()
            browser.takePlaces(from: source, profile: profile) { count in
                lines.append("\(count) Seiten im Verlauf")
                group.leave()
            }
        }
        group.notify(queue: .main) {
            bringing = false
            brought = lines.joined(separator: " · ")
            browser.relist()
        }
    }

    private func finish() {
        SyncDefault.welcomeLeft(sync: syncs, handoff: handsOff, prefs: prefs, icloud: ICloudSync.shared)
        prefs.welcomed = true
        withAnimation(Motion.settle) { browser.welcoming = false }
    }

    private func heading(_ title: String, _ line: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Palette.ink)
            Text(line)
                .font(.system(size: 14))
                .foregroundStyle(Palette.muted)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - pieces

    /// The mark alone, at whatever height the page wants — no plate behind
    /// it, the same as everywhere else it's drawn.
    private struct Plate: View {
        let size: CGFloat
        var body: some View {
            Logomark()
                .fill(Palette.ink, style: FillStyle(eoFill: true))
                .aspectRatio(Logomark.canvas.width / Logomark.canvas.height, contentMode: .fit)
                .frame(height: size * 0.56)
        }
    }

    private struct Big: View {
        let title: String
        var filled = false
        let act: () -> Void
        @State private var hovering = false

        init(_ title: String, filled: Bool = false, act: @escaping () -> Void) {
            self.title = title
            self.filled = filled
            self.act = act
        }

        var body: some View {
            Button(action: act) {
                Text(title)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(filled ? Palette.ground : Palette.ink)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(filled ? Palette.ink : (hovering ? Palette.hover : Palette.wash), in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
        }
    }

    private struct Choice: View {
        let title: String
        let detail: String
        @Binding var on: Bool
        /// The line under in the darker grey, for one that must be read.
        var plain = false

        init(_ title: String, _ detail: String, on: Binding<Bool>, plain: Bool = false) {
            self.title = title
            self.detail = detail
            _on = on
            self.plain = plain
        }

        var body: some View {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(size: 13.5)).foregroundStyle(Palette.ink)
                    Text(detail).font(.system(size: 11.5)).foregroundStyle(plain ? Palette.muted : Palette.faint)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer()
                Switch(on: $on)
            }
        }
    }

    /// One of the two ways, as a small drawing of the window.
    private struct Way: View {
        let title: String
        let sidebar: Bool
        let glyph: Glyph
        let chosen: Bool
        let pick: () -> Void
        @State private var hovering = false

        var body: some View {
            Button(action: pick) {
                VStack(alignment: .leading, spacing: 10) {
                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Palette.ground)
                        if sidebar {
                            HStack(spacing: 0) {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 3) { ForEach(0..<3, id: \.self) { _ in Circle().fill(Palette.faint).frame(width: 5, height: 5) } }
                                        .padding(.bottom, 4)
                                    ForEach(0..<4, id: \.self) { i in
                                        HStack(spacing: 3) {
                                            Wear(glyph: glyph, tab: i)
                                            RoundedRectangle(cornerRadius: 3).fill(i == 0 ? Palette.wash : Palette.hover).frame(height: 8)
                                        }
                                    }
                                }
                                .padding(8)
                                .frame(width: 62)
                                Rectangle().fill(Palette.hairline).frame(width: 1)
                                Spacer()
                            }
                        } else {
                            HStack(spacing: 3) {
                                HStack(spacing: 3) { ForEach(0..<3, id: \.self) { _ in Circle().fill(Palette.faint).frame(width: 5, height: 5) } }
                                    .padding(.trailing, 6)
                                ForEach(0..<4, id: \.self) { i in
                                    HStack(spacing: 3) {
                                        Wear(glyph: glyph, tab: i)
                                        RoundedRectangle(cornerRadius: 3).fill(i == 0 ? Palette.wash : Palette.hover).frame(width: 24, height: 8)
                                    }
                                    .padding(.trailing, 3)
                                }
                            }
                            .padding(8)
                        }
                    }
                    .frame(height: 110)
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Palette.hairline, lineWidth: 1))
                    Text(title)
                        .font(.system(size: 13, weight: chosen ? .medium : .regular))
                        .foregroundStyle(chosen ? Palette.ink : Palette.muted)
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(chosen ? Palette.wash : (hovering ? Palette.hover : .clear))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(chosen ? Palette.ink.opacity(0.35) : Palette.hairline, lineWidth: 1)
                )
                .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)
            .onHover { hovering = $0 }
            .animation(Motion.quick, value: hovering)
            .animation(Motion.settle, value: chosen)
        }
    }

    /// What a tab wears in the two small pictures, as Tabs wear has it: a
    /// letter in a faint square, as Mark draws one, or a patch of colour
    /// where a site's own icon would be. Seen before it is chosen: letters
    /// were taken for icons that hadn't loaded (#1271).
    private struct Wear: View {
        let glyph: Glyph
        let tab: Int

        private static let letters = ["G", "M", "Y", "W"]
        private static let tints: [NSColor] = [.systemRed, .systemBlue, .systemGreen, .systemOrange]

        var body: some View {
            RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                .fill(glyph == .icons ? Color(nsColor: Wear.tints[tab]).opacity(0.7) : Palette.ink.opacity(0.06))
                .frame(width: 10, height: 10)
                .overlay {
                    if glyph == .letters {
                        Text(Wear.letters[tab])
                            .font(.system(size: 6.5, weight: .medium))
                            .foregroundStyle(Palette.muted)
                    }
                }
                .animation(Motion.quick, value: glyph)
        }
    }

    private struct Key: View {
        let keys: String
        let what: String
        init(_ keys: String, _ what: String) { self.keys = keys; self.what = what }
        var body: some View {
            HStack(spacing: 10) {
                Text(keys)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Palette.ink)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 3)
                    .background(Palette.wash, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .frame(minWidth: 44)
                Text(what).font(.system(size: 13)).foregroundStyle(Palette.muted)
            }
        }
    }
}
