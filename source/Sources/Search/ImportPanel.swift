import SwiftUI

/// Bringing things over from another browser, all in one place: which
/// browser, which of its profiles, and what of it. Opened from Settings ›
/// Passwords and from Bring in… in Bookmarks and Passwords; the Welcome has
/// the short version of it. From Settings › Extensions it opens on the
/// extensions alone.
///
/// What each browser holds is counted as the sheet opens, off the main
/// thread and from its files alone — no key is asked for and nothing is
/// decrypted, so nothing prompts until Bring them in is pressed. Then macOS
/// asks once for that browser's key, if it keeps one.
struct ImportPanel: View {
    @ObservedObject var browser: Browser

    @State private var sources: [ImportSource] = []
    @State private var unreadable: [Chromium.Unavailable] = []
    @State private var folderError: String?
    @State private var looking = true
    @State private var pick: ImportSource?
    /// Each browser's profiles, and the one used most recently.
    @State private var profiles: [String: [ImportSource.Profile]] = [:]
    @State private var usual: [String: String] = [:]
    /// The profile chosen for a browser, where it isn't the usual one:
    /// a folder's name, or "" for all of them.
    @State private var chosen: [String: String] = [:]
    @State private var previews: [String: ImportSource.Preview] = [:]

    @State private var wantsPasswords = true
    @State private var wantsBookmarks = true
    @State private var wantsHistory = true
    @State private var wantsExtensions = false
    /// A browser's open tabs and tab groups (see takeSession).
    /// Off unless asked for.
    @State private var wantsTabs = false
    /// What came from this browser before goes, and its bookmarks come
    /// fresh. Off unless asked for; passwords are never taken out.
    @State private var replaceBookmarks = false
    /// Arc's or Zen's spaces, their pinned tabs, and Arc's favourites or
    /// Zen's Essentials (see takeArc).
    @State private var wantsArc = true
    /// How many spaces and pinned things Arc or Zen has, by browser and profile.
    @State private var arcCounts: [String: (spaces: Int, pinned: Int)] = [:]
    /// Opened for the extensions: the first browser counted with some is
    /// picked, until you pick one yourself.
    @State private var forExtensions = false
    @State private var bringing = false
    @State private var brought: [Said]?
    /// Whether that import left any bookmarks behind, which is what the
    /// offer to show the bar is for.
    @State private var marksLanded = false
    /// The steps for exporting from Safari, shown when asked.
    @State private var safariSteps = false
    /// Arc's spaces and pins came over in this import: Set Up Like Arc is
    /// offered under what came, unless it already is (LikeArc).
    @State private var arcLanded = false
    /// What Set Up Like Arc turned on from here, for its line and Undo.
    @State private var arcSaid: String?
    @ObservedObject private var likeArc = LikeArc.shared

    struct Said: Hashable {
        let ok: Bool
        let text: String
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Im anderen Browser ändert sich nichts. Passwörter gehen in Ihren Schlüsselbund.")
                .font(.system(size: 12.5))
                .foregroundStyle(Palette.muted)

            if looking {
                HStack(spacing: 8) {
                    Ring(size: 10)
                    Text("Auf diesem Mac schauen...").font(.system(size: 12)).foregroundStyle(Palette.muted)
                }
            } else if sources.isEmpty {
                Card { Nothing(unreadable.isEmpty ? "Kein anderer Browser auf diesem Mac gefunden." : "Wählen Sie den Datenordner eines Browsers unten, damit Search ihn lesen kann.") }
            } else {
                Caption("Auf diesem Mac")
                Card {
                    ForEach(Array(sources.enumerated()), id: \.element.id) { index, source in
                        if index > 0 { Rule() }
                        Row(name: source.name, detail: detail(of: source), can: source.canBringLine, chosen: pick == source) {
                            guard !bringing else { return }
                            pick = source
                            replaceBookmarks = false
                            forExtensions = false
                            brought = nil
                        }
                    }
                }
            }

            notes

            if let source = pick {
                options(for: source)
            }
        }
    }

    var body: some View {
        Plate("Daten importieren", width: 580, close: { browser.bringingIn = nil }) {
            // As tall as it needs to be, and scrolling past what the window
            // can hold: many browsers, or a small window.
            ViewThatFits(in: .vertical) {
                content
                ScrollView { content }
                    .scrollBounceBehavior(.basedOnSize)
            }
        } foot: {
            VStack(alignment: .leading, spacing: 10) {
                if let brought {
                    VStack(alignment: .leading, spacing: 5) {
                        ForEach(brought, id: \.self) { said in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Image(systemName: said.ok ? "checkmark" : "exclamationmark.circle")
                                    .font(.system(size: 10.5, weight: .semibold))
                                    .foregroundStyle(said.ok ? Palette.ink : Palette.muted)
                                    .frame(width: 12)
                                Text(said.text)
                                    .font(.system(size: 12.5))
                                    .foregroundStyle(said.ok ? Palette.ink : Palette.muted)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .transition(.opacity)
                }
                if brought != nil, arcLanded, arcSaid != nil || !browser.prefs.looksLikeArc {
                    arcOffer
                        .transition(.opacity)
                }
                HStack(spacing: 8) {
                    if brought != nil {
                        Pill("Lesezeichen anzeigen") { browser.lead(to: InternalPage(.bookmarks)) }
                        // The bar is off until it is asked for, and nobody asks
                        // for a row that has nothing in it. Bookmarks having just
                        // arrived is the one moment it is worth offering; the
                        // bar comes in above this page, where it is seen.
                        if marksLanded, !browser.prefs.bookmarksBar {
                            Pill("Lesezeichenleiste anzeigen") {
                                withAnimation(Motion.glide) { browser.prefs.bookmarksBar = true }
                            }
                        }
                        Pill("Passwörter anzeigen") { browser.lead(to: InternalPage(.passwords)) }
                    } else if let source = pick {
                        Pill(bringing ? "Import läuft …" : "Importieren", filled: true) { bring(from: source) }
                            .disabled(bringing || !(wantsPasswords || wantsBookmarks || wantsHistory || (wantsExtensions && !fresh(source).isEmpty)
                                                     || (wantsArc && arcCounts[key(source, profile(of: source))] != nil)
                                                     || (wantsTabs && bringsTabs(source))))
                        if bringing { Ring(size: 10) }
                    }
                    Spacer(minLength: 8)
                    Pill("Datei …") { browser.importFile() }
                        .disabled(bringing)
                    // A bookmarks file in place of the bookmarks here, not
                    // added to them (Browser.importFile).
                    Pill("Lesezeichen ersetzen …") { browser.importFile(replacing: true) }
                        .disabled(bringing)
                }
            }
        }
        .animation(Motion.settle, value: brought)
        .animation(Motion.settle, value: pick)
        .onAppear {
            if browser.bringingExtensions {
                browser.bringingExtensions = false
                forExtensions = true
                wantsExtensions = true
                wantsPasswords = false
                wantsBookmarks = false
                wantsHistory = false
            }
            look()
        }
        .onChange(of: previews) { _, _ in
            guard forExtensions, let pick, fresh(pick).isEmpty,
                  let other = sources.first(where: { !fresh($0).isEmpty }) else { return }
            self.pick = other
        }
        // Asked for again at another browser while still open.
        .onChange(of: browser.bringingIn) { _, name in
            guard !bringing, let found = sources.first(where: { $0.name == name }) else { return }
            pick = found
            brought = nil
        }
    }

    /// What Arc's side of the import will do, which depends on whether pinned
    /// rows are on: with them on, the pages Arc keeps loose become rows under
    /// the pins and the ones it filed stay tabs in a group of that folder's
    /// name, so that neither the keeping nor the folder is lost.
    private func arcDetail(_ arc: (spaces: Int, pinned: Int), _ source: ImportSource) -> String {
        let spaces = arc.spaces == 1 ? "1 space" : "\(arc.spaces) spaces"
        let favourites = source.name == "Zen" ? "Essentials" : "favourites"
        // Counted only once its key is handed over, on Bring them in.
        let head = source.sidebarAsksKey
            ? "Seine Bereiche, angeheftete Tabs und Ordner, lesen Sie mit dem Schlüssel von \(source.name), wenn Sie sie einbringen - jeder hier einen Platz, der \(favourites) als Pins"
            : "\(spaces), \(arc.pinned) pinned — each a space here, the \(favourites) as pins"
        if browser.prefs.listsPins && browser.prefs.pinFolders {
            return head + ", its pinned pages as rows under them, in its folders as folders of rows"
        }
        return browser.prefs.listsPins
            ? head + ", its pinned pages as rows under them, and the ones it filed in a folder as tabs in a group of that name"
            : head + ", its pinned tabs asleep in it"
    }

    /// Whether Arc's own spaces are coming over: they hold its tabs, which
    /// its session file holds again, so its open tabs then stay behind.
    /// Zen's open tabs leave its pins out, so both can come.
    private func takesArc(_ source: ImportSource) -> Bool {
        wantsArc && source.sessionRepeatsSpaces && arcCounts[key(source, profile(of: source))] != nil
    }

    /// Whether the open tabs switch, on, would bring anything.
    private func bringsTabs(_ source: ImportSource) -> Bool {
        (previews[key(source, profile(of: source))]?.session.tabs ?? 0) > 0 && !takesArc(source)
    }

    /// What the open tabs side of the import will do.
    private func tabsDetail(_ preview: ImportSource.Preview?, _ source: ImportSource) -> String {
        guard let session = preview?.session, session.tabs > 0 else { return "Keine geöffnet in \(source.name)" }
        if takesArc(source) { return "They come with Arc's spaces; turn those off to bring its open tabs instead" }
        func count(_ n: Int, _ one: String) -> String { n == 1 ? "1 \(one)" : "\(n.formatted()) \(one)s" }
        let tabs = session.found > session.tabs
            ? "Die ersten \(session.tabs.formatted()) von \(session.found.formatted()) Tabs" : count(session.tabs, "tab")
        let groups = session.groups.isEmpty ? "" : " in \(count(session.groups.count, "group"))"
        if case .mozilla(let mozilla) = source, mozilla.keepsSpaces {
            return "\(tabs)\(groups) — asleep, each in the space of its Zen space's name or else this one; its pinned tabs come with its spaces"
        }
        return "\(tabs)\(groups) — asleep at the end of this space, pinned tabs as pins"
    }

    /// Safari, and browsers on this Mac with nothing where their data should
    /// be: said by name rather than left out.
    @ViewBuilder
    private var notes: some View {
        if ImportSource.safari || !unreadable.isEmpty || folderError != nil {
            VStack(alignment: .leading, spacing: 4) {
                if ImportSource.safari {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("Safari - macOS bewahrt seine Dateien von anderen Apps auf, so dass es aus einer Datei stammt, die es exportiert.")
                        Spacer(minLength: 4)
                        Pill(safariSteps ? "Ausblenden" : "How") { withAnimation(Motion.settle) { safariSteps.toggle() } }
                    }
                    if safariSteps {
                        Text("Wählen Sie in Safari Datei › Daten in Datei exportieren ..., behalten Sie Lesezeichen, Historie und Passwörter und speichern Sie. Dann drücken Sie Datei ... unten und wählen Sie den ZIP, den es gemacht hat.")
                            .foregroundStyle(Palette.muted)
                            .transition(.opacity)
                    }
                }
                ForEach(unreadable.indices, id: \.self) { index in
                    let missing = unreadable[index]
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(missing.message)
                        Spacer(minLength: 4)
                        Pill("Ordner wählen …") { chooseFolder(for: missing.source) }
                    }
                }
                if let folderError {
                    Text(folderError)
                        .font(.system(size: 11.5))
                        .foregroundStyle(Palette.muted)
                }
            }
            .font(.system(size: 11.5))
            .foregroundStyle(Palette.faint)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 2)
        }
    }

    /// macOS protects another app's data. Choosing its folder in the system
    /// panel grants this browser access without asking for Full Disk Access.
    private func chooseFolder(for source: Chromium.Source) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.directoryURL = source.root.deletingLastPathComponent()
        panel.message = "Wählen Sie den Browserdatenordner von \(source.name)"
        panel.prompt = "Ordner verwenden"
        panel.begin { answer in
            guard answer == .OK, let folder = panel.url else { return }
            looking = true
            DispatchQueue.global(qos: .userInitiated).async {
                var selected = source
                selected.rootOverride = folder.resolvingSymlinksInPath()
                let found = !selected.profiles.isEmpty
                DispatchQueue.main.async {
                    guard found else {
                        looking = false
                        folderError = "Kein Browserprofil wurde in \(folder.path.replacingOccurrences(of: NSHomeDirectory(), with: "~")) gefunden. Wählen Sie den Ordner, der Default oder Profil 1 enthält."
                        return
                    }
                    Chromium.useForSession(folder, for: source)
                    folderError = nil
                    previews = [:]
                    profiles = [:]
                    usual = [:]
                    look()
                }
            }
        }
    }

    private func options(for source: ImportSource) -> some View {
        let preview = previews[key(source, profile(of: source))]
        let extensions = fresh(source)
        return Card {
            if case .chromium(let chromium) = source,
               let root = Chromium.chosenRoot(for: chromium.name), !Store.testing {
                Text("Aus \(root.path.replacingOccurrences(of: NSHomeDirectory(), with: "~"))")
                    .font(.system(size: 12))
                    .foregroundStyle(Palette.muted)
                    .textSelection(.enabled)
                Rule()
            }
            if let record = ImportRecords.of(source.name) {
                Line("Vorher gebracht", broughtBefore(record)) { EmptyView() }
                Rule()
            }
            if let choices = profiles[source.id], choices.count > 1 {
                Line("Profil") {
                    Picker("", selection: Binding(
                        get: { chosen[source.id] ?? usual[source.id] ?? "" },
                        set: { value in
                            chosen[source.id] = value
                            brought = nil
                            count(source)
                        }
                    )) {
                        ForEach(choices) { profile in
                            Text(profile.id == usual[source.id] ? "Most recent: \(profile.name)" : profile.name).tag(profile.id)
                        }
                        Divider()
                        Text("Alle Profile").tag("")
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }
                Rule()
            }
            // A kind the browser has none of is said so, and can't be picked.
            Line("Passwörter", !source.importsPasswords ? (!source.passwordsInPasswordsApp ? "Nicht unterstützt für \(source.name)"
                                                          : "\(source.name) keeps them in the Passwords app: export them from there and bring in the CSV file") : preview?.passwords == 0 ? "Keine in \(source.name)" : source.asksForKey
                 ? "macOS asks once for \(source.name)'s keychain key"
                 : "Lesen Sie aus den eigenen Dateien von \(source.name), es sei denn, es hat ein primäres Passwort") {
                option($wantsPasswords, none: !source.importsPasswords || preview?.passwords == 0)
            }
            Rule()
            Line("Lesezeichen", preview?.bookmarks == 0 ? "Keine in \(source.name)" : "In einem \"\(source.name)\" -Ordner oder oben, wenn Sie noch keinen haben") {
                option($wantsBookmarks, none: preview?.bookmarks == 0)
            }
            // Brought before: only what is new comes, unless what came from
            // it last time is to go first. An import from before this was
            // kept has nothing recorded, and nothing is guessed at.
            if wantsBookmarks, preview?.bookmarks != 0, let record = ImportRecords.of(source.name) {
                Rule()
                let recorded = !record.bookmarkIDs.isEmpty
                Line("Ersetzen Sie, was von \(source.name) vorher kam",
                     recorded ? "Its bookmarks from \(record.date.formatted(.dateTime.day().month())) go, and these come fresh; passwords only ever add"
                              : "Nichts aufgezeichnet von \(source.name) noch - nur was neu ist, kommt") {
                    option($replaceBookmarks, none: !recorded)
                }
            }
            Rule()
            Line("Verlauf", preview?.places == 0 ? "Keine in \(source.name)" : "Die letzten \((preview.map { $0.places } ?? 3000).formatted())-Platzierungen") {
                option($wantsHistory, none: preview?.places == 0)
            }
            // Its open tabs and tab groups, asleep at the end of this space.
            if source.readsOpenTabs {
                Rule()
                Line("Offene Tabs & Tab Gruppen", tabsDetail(preview, source)) {
                    option($wantsTabs, none: !bringsTabs(source))
                }
            }
            // Arc's own, or Zen's: its spaces, what is pinned in them, its
            // favourites or Essentials.
            if let arc = arcCounts[key(source, profile(of: source))], arc.spaces + arc.pinned > 0 {
                Rule()
                Line("Bereiche und angeheftete Laschen", arcDetail(arc, source)) {
                    Switch(on: $wantsArc)
                }
                // Pinned pages only keep their shape as pinned rows, and
                // those are off until asked for. This is the moment someone
                // would ask, so the sheet offers the switch here, once, rather
                // than bringing them in as tabs and leaving the setting to be
                // found afterwards.
                if wantsArc, arc.pinned > 0, !browser.prefs.listsPins {
                    Rule()
                    Line("Halten Sie sie als gepinnte Reihen",
                         "As in \(source.name): each pinned page a row with its name, under your pins. Turned on, it stays in Settings › Spaces & Pins › Pinned rows"
                         + (browser.prefs.sidebar ? "" : "; rows show with the tabs down the side")) {
                        Pill("Angeheftete Reihen einschalten") {
                            withAnimation(Motion.glide) { browser.prefs.listsPins = true }
                        }
                    }
                }
                // Its folders, as folders of rows rather than tab groups:
                // offered here, the moment they would be wanted, as the rows are.
                if wantsArc, arc.pinned > 0, browser.prefs.listsPins, !browser.prefs.pinFolders {
                    Rule()
                    Line("Behalten Sie ihre Ordner als Ordner",
                         "As in \(source.name): each folder of pinned pages a folder of rows, nested as it was, rather than a tab group. Turned on, it stays in Settings › Spaces & Pins › Folders in pinned rows") {
                        Pill("Ordner einschalten") {
                            withAnimation(Motion.glide) { browser.prefs.pinFolders = true }
                        }
                    }
                }
            }
            if !extensions.isEmpty {
                Rule()
                Line("Erweiterungen", "\(extensions.count) gefunden - frisch aus dem Chrome Web Store installiert, sagen Sie zu jedem Ja") {
                    Switch(on: $wantsExtensions)
                }
            }
        }
    }

    // MARK: - counting

    private func key(_ source: ImportSource, _ profile: String?) -> String {
        "\(source.id)/\(profile ?? "")"
    }

    /// The profile to read: the one chosen, or the one used most recently;
    /// nil for all of them.
    private func profile(of source: ImportSource) -> String? {
        let id = chosen[source.id] ?? usual[source.id] ?? ""
        return id.isEmpty ? nil : id
    }

    private func detail(of source: ImportSource) -> String {
        guard let preview = previews[key(source, profile(of: source))] else { return "Counting…" }
        func count(_ n: Int, _ one: String) -> String { n == 1 ? "1 \(one)" : "\(n.formatted()) \(one)s" }
        var parts: [String] = []
        if let choices = profiles[source.id], choices.count > 1 { parts.append("\(choices.count) profiles") }
        // What it has; a kind it has none of isn't worth a word.
        for (n, one) in [(preview.bookmarks, "bookmark"), (preview.places, "place"), (preview.passwords, "password")] where n > 0 {
            parts.append(count(n, one))
        }
        if preview.session.found > 0 { parts.append(count(preview.session.found, "open tab")) }
        if let arc = arcCounts[key(source, profile(of: source))], arc.spaces > 0, !source.sidebarAsksKey {
            parts.append(count(arc.spaces, "space"))
        }
        if let record = ImportRecords.of(source.name) {
            parts.append("brought \(record.date.formatted(.dateTime.day().month()))")
        }
        return parts.isEmpty ? "Nichts zu bringen" : parts.joined(separator: " · ")
    }

    /// What was brought from it before, in a line: "312 bookmarks, 1,204
    /// places and 58 passwords, 27 Sep".
    private func broughtBefore(_ record: ImportRecord) -> String {
        func count(_ n: Int, _ one: String) -> String { n == 1 ? "1 \(one)" : "\(n.formatted()) \(one)s" }
        let parts = [(record.bookmarks, "bookmark"), (record.places, "place"), (record.passwords, "password"),
                     (record.spaces ?? 0, "space"), (record.pinned ?? 0, "pinned tab")]
            .filter { $0.0 > 0 }.map { count($0.0, $0.1) }
        let what = parts.isEmpty ? "Nothing new" : ListFormatter.localizedString(byJoining: parts)
        return "\(what), \(record.date.formatted(.dateTime.day().month()))"
    }

    /// A kind's switch; off and out of reach when there is none of it.
    @ViewBuilder
    private func option(_ on: Binding<Bool>, none: Bool) -> some View {
        if none {
            Switch(on: .constant(false)).disabled(true).opacity(0.4)
        } else {
            Switch(on: on)
        }
    }

    /// The store extensions it has that aren't here already.
    private func fresh(_ source: ImportSource) -> [String] {
        guard #available(macOS 15.4, *), let preview = previews[key(source, profile(of: source))] else { return [] }
        let have = Set(Extensions.shared.installed.map(\.id))
        return preview.extensions.filter { !have.contains($0) }
    }

    /// Every browser on this Mac, its profiles and what each holds, found
    /// off the main thread.
    private func look() {
        let wanted = browser.bringingIn ?? ""
        DispatchQueue.global(qos: .userInitiated).async {
            let found = ImportSource.installed()
            let missing = Chromium.unreadable()
            let lists = found.map { ($0.id, $0.profiles, $0.usual) }
            DispatchQueue.main.async {
                sources = found
                unreadable = missing
                for (id, list, most) in lists {
                    profiles[id] = list
                    usual[id] = most
                }
                pick = found.first { $0.name == wanted } ?? found.first
                looking = false
                found.forEach(count)
            }
        }
    }

    /// What a browser holds in the profile chosen for it, unless counted
    /// already.
    private func count(_ source: ImportSource) {
        let profile = profile(of: source)
        let key = key(source, profile)
        guard previews[key] == nil else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            let preview = source.preview(profile: profile)
            let arc = source.arcCounts(profile: profile)
            DispatchQueue.main.async {
                if let arc { arcCounts[key] = arc }
                previews[key] = preview
            }
        }
    }

    // MARK: - bringing

    private func bring(from source: ImportSource) {
        // This import's own answer, not the one before it in the same sheet.
        marksLanded = false
        arcLanded = false
        arcSaid = nil
        let profile = profile(of: source)
        let extensions = wantsExtensions ? fresh(source) : []
        // A kind it has none of isn't read at all: no keychain question for
        // a browser with no passwords.
        let preview = previews[key(source, profile)]
        let passwords = wantsPasswords && source.importsPasswords && preview?.passwords != 0
        let marks = wantsBookmarks && preview?.bookmarks != 0
        let places = wantsHistory && preview?.places != 0
        bringing = true
        var said: [Int: Said] = [:]
        let group = DispatchGroup()
        if passwords {
            group.enter()
            // The one moment macOS asks for the key, if the browser keeps one.
            DispatchQueue.global(qos: .userInitiated).async {
                let outcome = Result { try source.read(profile: profile) }
                DispatchQueue.main.async {
                    switch outcome {
                    case .success(let found):
                        let kept = browser.keep(found)
                        ImportRecords.note(source.name, passwords: kept)
                        let skipped = found.skipped > 0 ? " (\(found.skipped.formatted()) skipped: no address)" : ""
                        // Ones that didn't decrypt: said, so an import that
                        // brought nothing says why rather than "0 passwords".
                        let locked = found.undecrypted > 0
                            ? " — \(found.undecrypted.formatted()) couldn't be decrypted with \(source.name)'s key" : ""
                        said[0] = Said(ok: kept > 0 || found.undecrypted == 0,
                                       text: (kept == 1 ? "1 password" : "\(kept.formatted()) passwords") + skipped + locked)
                    case .failure(Chromium.Trouble.noPassphrase):
                        said[0] = Said(ok: false, text: "macOS hat den Schlüssel von \(source.name) nicht übergeben - erlauben Sie es und versuchen Sie es erneut")
                    case .failure(Mozilla.Trouble.primaryPassword):
                        said[0] = Said(ok: false, text: "\(source.name) has a primary password: export your passwords from it and bring in the CSV file")
                    case .failure:
                        said[0] = Said(ok: false, text: "Keine Passwörter lesbar in \(source.name)")
                    }
                    group.leave()
                }
            }
        }
        if marks {
            let (added, already, kept) = browser.takeBookmarks(from: source, profile: profile, replacing: replaceBookmarks)
            marksLanded = added + already > 0
            said[1] = kept
                ? Said(ok: false, text: "Couldn't read all of \(source.name)'s bookmarks: what came from it before was kept, \(added.formatted()) new")
                : Said(ok: true, text: added == 0 && already == 0 ? "Keine Lesezeichen in \(source.name)"
                           : already == 0 ? "\(added.formatted()) bookmarks"
                           : "\(added.formatted()) neue Bookmarks, \(already.formatted()) schon hier")
        }
        if places {
            group.enter()
            browser.takePlaces(from: source, profile: profile) { count in
                said[2] = Said(ok: true, text: "\(count.formatted())-Orte")
                group.leave()
            }
        }
        if #available(macOS 15.4, *), !extensions.isEmpty {
            // Each from the store, fresh and checked, one question at a time.
            Task { for id in extensions { await Extensions.shared.install(id: id) } }
            said[3] = Said(ok: true, text: extensions.count == 1 ? "1 extension to confirm" : "\(extensions.count)-Erweiterungen zur Bestätigung")
        }
        func land(_ sidebar: ArcSidebar) {
            let (spaces, pins, tabs) = browser.takeArc(sidebar, from: source, profile: profile)
            ImportRecords.note(source.name, spaces: spaces, pinned: pins + tabs)
            arcLanded = source.sessionRepeatsSpaces
            func count(_ n: Int, _ one: String) -> String { n == 1 ? "1 \(one)" : "\(n.formatted()) \(one)s" }
            said[4] = Said(ok: true, text: spaces + pins + tabs == 0 ? "\(source.name)'s spaces and pins were all here already"
                           : "\(count(spaces, "new space")), \(count(pins, "pin")), \(count(tabs, "pinned tab"))")
        }
        if wantsArc, arcCounts[key(source, profile)] != nil {
            if source.sidebarAsksKey {
                // Dia's spaces are behind its key: read off the main thread,
                // where macOS asks for it (once, with the passwords).
                group.enter()
                DispatchQueue.global(qos: .userInitiated).async {
                    let sidebar = source.arcSidebar(profile: profile)
                    DispatchQueue.main.async {
                        if let sidebar { land(sidebar) } else {
                            said[4] = Said(ok: false, text: "Die Bereiche von \(source.name) konnten nicht gelesen werden - macOS kann seinen Schlüssel übergeben und es erneut versuchen")
                        }
                        group.leave()
                    }
                }
            } else if let sidebar = source.arcSidebar(profile: profile) {
                land(sidebar)
            }
        }
        // From what was read when the sheet counted, not read again here.
        if wantsTabs, bringsTabs(source), let session = preview?.session {
            let got = browser.takeSession(session, from: source, profile: profile)
            func count(_ n: Int, _ one: String) -> String { n == 1 ? "1 \(one)" : "\(n.formatted()) \(one)s" }
            var parts = [count(got.tabs, "open tab")]
            if got.groups > 0 { parts.append(count(got.groups, "new group")) }
            if got.pins > 0 { parts.append(count(got.pins, "pin")) }
            said[5] = Said(ok: true, text: got.tabs + got.pins == 0 ? "\(source.name)'s open tabs were all here already"
                           : parts.joined(separator: ", "))
        }
        group.notify(queue: .main) {
            bringing = false
            brought = said.keys.sorted().compactMap { said[$0] }
        }
    }

    /// Set Up Like Arc, right after Arc's spaces came: one button, and once
    /// pressed, what it turned on with Undo.
    private var arcOffer: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(arcSaid ?? "Tabs auf der linken Seite, gepinnte Reihen und Arcs Gewohnheiten auch?")
                .font(.system(size: 12.5))
                .foregroundStyle(arcSaid == nil ? Palette.muted : Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 8)
            if arcSaid != nil, likeArc.undoable(browser.prefs) {
                Pill("Rückgängig") {
                    withAnimation(Motion.glide) { likeArc.undo(browser.prefs) }
                    arcSaid = nil
                }
            } else if arcSaid == nil {
                Pill("Wie Arc einrichten", filled: true) {
                    arcSaid = LikeArc.said(withAnimation(Motion.glide) { likeArc.setUp(browser.prefs) })
                }
            }
        }
    }

    /// One browser to choose, and what it holds.
    private struct Row: View {
        let name: String
        let detail: String
        /// What can come from it at all (ImportSource.canBringLine).
        let can: String
        let chosen: Bool
        let pick: () -> Void
        @State private var hovering = false

        var body: some View {
            HStack(spacing: 12) {
                Circle()
                    .strokeBorder(chosen ? Palette.ink : Palette.faint, lineWidth: chosen ? 4.5 : 1.2)
                    .frame(width: 14, height: 14)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(.system(size: 13)).foregroundStyle(Palette.ink)
                    Text(detail).font(.system(size: 11.5)).foregroundStyle(Palette.muted).monospacedDigit()
                    Text(can).font(.system(size: 11)).foregroundStyle(Palette.faint)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(hovering ? Palette.hover : .clear)
            .contentShape(Rectangle())
            .onTapGesture(perform: pick)
            .onHover { hovering = $0 }
            .animation(Motion.quick, value: hovering)
        }
    }
}
