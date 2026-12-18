import SwiftUI
import WebKit

/// Settings › Extensions: what is installed, and the two ways in — a Chrome
/// Web Store link, or a folder.
struct ExtensionsPage: View {
    @ObservedObject var browser: Browser

    var body: some View {
        if #available(macOS 15.4, *) {
            Installer(browser: browser, extensions: .shared)
        } else {
            Card {
                Line("Chrome-Erweiterungen", "Erweiterungen benötigen WebKit ab macOS 15.4.") { EmptyView() }
            }
        }
    }

    @available(macOS 15.4, *)
    private struct Installer: View {
        @ObservedObject var browser: Browser
        @ObservedObject var extensions: Extensions
        @State private var link = ""

        var body: some View {
            VStack(alignment: .leading, spacing: 18) {
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Text("Aus dem Chrome Web Store hinzufügen")
                                .font(.system(size: 13))
                                .foregroundStyle(Palette.ink)
                            Spacer(minLength: 8)
                            Pill("Store öffnen") {
                                browser.open(Browser.webStore, foreground: true)
                            }
                        }
                        HStack(spacing: 8) {
                            ZStack(alignment: .leading) {
                                if link.isEmpty {
                                    Text("Link oder ID der Erweiterung einfügen")
                                        .foregroundStyle(Palette.muted.opacity(0.8))
                                }
                                TextField("", text: $link)
                                    .textFieldStyle(.plain)
                                    .foregroundStyle(Palette.ink)
                                    .onSubmit(add)
                            }
                            .font(.system(size: 12.5))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Palette.wash, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            if !extensions.busy.isEmpty {
                                Ring(size: 12)
                            } else {
                                Pill("Hinzufügen", filled: true, action: add)
                                    .disabled(Crx.id(in: link) == nil)
                            }
                        }
                        Text("Oder öffne die Erweiterung im Store und wähle „Zu Search hinzufügen“.")
                            .font(.system(size: 11.5))
                            .foregroundStyle(Palette.muted)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                }

                Card {
                    Line("Aus einem anderen Browser", "Erweiterungen aus Chrome, Arc, Brave und anderen Browsern werden neu aus dem Store installiert. Du bestätigst jede einzeln.") {
                        Pill("Importieren …") {
                            browser.bringingExtensions = true
                            browser.lead(to: InternalPage(.importing))
                        }
                    }
                }

                if extensions.installed.isEmpty {
                    Card { Nothing("Noch keine Erweiterungen installiert.") }
                } else {
                    Card {
                        ForEach(Array(extensions.installed.enumerated()), id: \.element.id) { index, item in
                            if index > 0 { Rule() }
                            Row(item: item, extensions: extensions)
                        }
                    }
                    Text("Erweiterungen bleiben in privaten Tabs deaktiviert, bis du sie im Menü „…“ zulässt. Zugelassene Erweiterungen können private Tabs erkennen und besuchte Seiten speichern.")
                        .font(.system(size: 11.5))
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Recorders()

                Card {
                    Line("Entpackte Erweiterung laden", "Wähle einen Ordner mit manifest.json. Mit „Neu laden“ übernimmst du spätere Änderungen aus dem Ordner.") {
                        Pill("Auswählen …") { extensions.installFolder() }
                    }
                }

                FromSafariApps(extensions: extensions)
            }
        }

        private func add() {
            guard Crx.id(in: link) != nil else { return }
            extensions.install(from: link)
            link = ""
        }
    }

    /// Safari web extensions inside the apps on this Mac (SafariApps), off
    /// unless you turn it on: only then are the Applications folders looked
    /// through.
    @available(macOS 15.4, *)
    private struct FromSafariApps: View {
        @ObservedObject var extensions: Extensions
        @State private var on = SafariApps.on
        @State private var found: [SafariApps.Found] = []

        var body: some View {
            Card {
                VStack(spacing: 0) {
                    Line("Aus Safari-Apps", "Safari-Erweiterungen aus installierten Apps lassen sich entpackt laden. Nur JavaScript wird ausgeführt. Funktionen, die den nativen Teil benötigen, sind nicht verfügbar.") {
                        Switch(on: $on)
                    }
                    if on {
                        if found.isEmpty {
                            Rule()
                            Nothing("Keine Safari-Erweiterungen gefunden.")
                        }
                        ForEach(found, id: \.id) { item in
                            Rule()
                            Line(item.name, "In \(item.app)") {
                                if extensions.installed.contains(where: { $0.id == item.id }) {
                                    Text("Hinzugefügt").font(.system(size: 12)).foregroundStyle(Palette.muted)
                                } else if let twin = SafariApps.twin(of: item.name, id: item.id, among: extensions.installed) {
                                    // The same extension, added another way: adding it again ran it twice.
                                    Text(twin.fromStore ? "Aus dem Chrome Web Store hinzugefügt" : "Bereits hinzugefügt")
                                        .font(.system(size: 12)).foregroundStyle(Palette.muted)
                                } else {
                                    Pill("Hinzufügen") { SafariApps.add(item, to: extensions) }
                                }
                            }
                        }
                    }
                }
            }
            .onAppear { if on { look() } }
            .onChange(of: on) { _, now in
                Store.settings.set(now, forKey: SafariApps.key)
                if now { look() } else { found = [] }
            }
        }

        private func look() {
            Task.detached(priority: .userInitiated) {
                let all = SafariApps.scan()
                await MainActor.run { found = all }
            }
        }
    }

    /// The extensions you let record your screen, each one to take back.
    @available(macOS 15.4, *)
    private struct Recorders: View {
        @ObservedObject private var capture = ExtensionCapture.shared

        var body: some View {
            let ids = ExtensionCapture.allowedIDs
            if !ids.isEmpty {
                Card {
                    VStack(spacing: 0) {
                        ForEach(Array(ids.enumerated()), id: \.element) { index, id in
                            if index > 0 { Rule() }
                            Line(Browser.extensionName(id), "Bildschirmaufnahme möglich. macOS fragt bei jeder Freigabe nach.") {
                                Pill("Entfernen") { ExtensionCapture.forget(id) }
                            }
                        }
                    }
                }
            }
        }
    }

    @available(macOS 15.4, *)
    private struct Row: View {
        let item: Installed
        @ObservedObject var extensions: Extensions
        @State private var hovering = false

        var body: some View {
            let context = extensions.contexts[item.id]
            let sites = context.map(Extensions.asksForSites) == true
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    Group {
                        if let icon = context?.webExtension.icon(for: CGSize(width: 32, height: 32)) {
                            Image(nsImage: icon).resizable().interpolation(.high)
                        } else {
                            Image(systemName: "puzzlepiece.extension").foregroundStyle(Palette.muted)
                        }
                    }
                    .frame(width: 22, height: 22)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.name)
                            .font(.system(size: 13))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        Text(detail(context))
                            .font(.system(size: 11.5))
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1)
                            .help(item.source ?? "")
                        // Switched on and not running: said as such, with
                        // WebKit's reason, not a row like any other (#1208).
                        if item.enabled, context == nil, let reason = extensions.notStarted[item.id] {
                            Text("Start fehlgeschlagen – \(reason)")
                                .font(.system(size: 11.5))
                                .foregroundStyle(Palette.unsafe)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                        }
                        // Running, but without what it is for (#1208).
                        if let limit = context.flatMap({ Extensions.cantDo($0.webExtension.manifest) }) {
                            Text(limit)
                                .font(.system(size: 11.5))
                                .foregroundStyle(Palette.unsafe)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .textSelection(.enabled)
                        }
                    }
                    Spacer(minLength: 8)
                    if sites {
                        RunsOn(item: item, extensions: extensions)
                    }
                    // Five pills don't fit beside the name in a settings page's
                    // width, and wrapped a letter at a time when they tried. One
                    // menu holds them all, there without hovering to find it.
                    Menu { actions(context) } label: {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(hovering ? Palette.ink : Palette.muted)
                            .frame(width: 26, height: 26)
                            .contentShape(Rectangle())
                    }
                    .menuStyle(.borderlessButton)
                    .menuIndicator(.hidden)
                    .fixedSize()
                    .accessibilityLabel("Weitere Optionen für \(item.name)")
                    .help("Weitere Optionen für \(item.name)")
                    Switch(on: Binding(get: { item.enabled }, set: { extensions.setEnabled(item.id, $0) }))
                }
                if sites, extensions.siteAccess(item.id).restricted {
                    SiteList(item: item, extensions: extensions)
                        .padding(.leading, 34)
                        .padding(.top, 8)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(hovering ? Palette.hover : .clear)
            .onHover { hovering = $0 }
            .contextMenu { actions(context) }
        }

        @ViewBuilder
        private func actions(_ context: WKWebExtensionContext?) -> some View {
            Button(item.pinned == true ? "Lösen" : "An Symbolleiste anheften") {
                extensions.setPinned(item.id, !(item.pinned ?? false))
            }
            if context?.overrideNewTabPageURL != nil {
                let on = extensions.newTabPageID == item.id
                Button(on ? "Nicht in neuen Tabs anzeigen" : "In neuen Tabs anzeigen") {
                    extensions.setNewTabPage(on ? nil : item.id)
                }
            }
            if context?.optionsPageURL != nil {
                Button("Optionen") { extensions.openOptions(item.id) }
            }
            if item.source != nil || !item.fromStore {
                Button("Neu laden") { extensions.reload(item.id) }
            }
            if item.fromStore, item.heldUpdate != nil {
                Button("Update prüfen …") { extensions.reviewUpdate(item.id) }
            }
            if let context {
                Divider()
                if (context.webExtension.manifest["incognito"] as? String) == "not_allowed" {
                    Text("Private Tabs nicht unterstützt")
                } else {
                    Toggle("In privaten Tabs erlauben", isOn: Binding(
                        get: { context.hasAccessToPrivateData },
                        set: { extensions.setPrivate(item.id, $0) }
                    ))
                    .accessibilityLabel("\(item.name) in privaten Tabs erlauben")
                    .help("Öffne bisherige private Tabs erneut. Beim Deaktivieren laufen bereits gestartete Skripte bis zum Neuladen der Seite weiter.")
                }
            }
            Divider()
            Button("Entfernen", role: .destructive) { extensions.remove(item.id) }
        }

        /// Where it was loaded from, by the folder's name — the whole path
        /// is in the tooltip.
        private var folder: String {
            item.source.map { "Aus „\(URL(fileURLWithPath: $0).lastPathComponent)“" } ?? "Aus einem Ordner"
        }

        private func detail(_ context: WKWebExtensionContext?) -> String {
            var parts = ["Version \(item.version)", item.fromStore ? "Chrome Web Store" : folder]
            if let held = item.heldUpdate { parts.append("Update \(held) wartet auf Freigabe") }
            if item.enabled, context == nil, extensions.notStarted[item.id] == nil { parts.append("Start fehlgeschlagen") }
            if extensions.newTabPageID == item.id {
                parts.append("in neuen Tabs sichtbar")
            }
            if context?.hasAccessToPrivateData == true { parts.append("in privaten Tabs erlaubt") }
            if let errors = context.map(Extensions.errors(of:)), !errors.isEmpty { parts.append("\(errors.count) warning\(errors.count == 1 ? "" : "s")") }
            return parts.joined(separator: " · ")
        }
    }
}

/// An extension's "Runs on": every site it asked for (the default), the
/// ones you name, or only where you click its button.
@available(macOS 15.4, *)
private struct RunsOn: View {
    let item: Installed
    @ObservedObject var extensions: Extensions

    var body: some View {
        let access = extensions.siteAccess(item.id)
        Menu {
            Picker("Websitezugriff", selection: Binding(
                get: { access.mode },
                set: { extensions.setSiteAccess(item.id, SiteAccess(mode: $0, hosts: access.hosts)) }
            )) {
                Text("Alle angeforderten Websites").tag(SiteAccess.Mode.all)
                Text("Nur ausgewählte Websites").tag(SiteAccess.Mode.some)
                Text("Nur nach Klick").tag(SiteAccess.Mode.click)
            }
            .pickerStyle(.inline)
            .labelsHidden()
        } label: {
            HStack(spacing: 3) {
                Text(access.mode.title)
                    .font(.system(size: 11.5))
                Image(systemName: "chevron.up.chevron.down")
                    .font(.system(size: 8, weight: .semibold))
            }
            .foregroundStyle(access.restricted ? Palette.ink : Palette.muted)
            .padding(.horizontal, 8)
            .frame(height: 22)
            .background(Palette.wash, in: Capsule())
            .contentShape(Capsule())
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel("Websitezugriff für \(item.name)")
        .accessibilityValue(access.mode.title)
        .help("Auf welchen Websites \(item.name) ausgeführt wird. Einschränken spart Speicher.")
    }
}

/// Under an extension held to fewer sites: the sites you named, one to add,
/// and a word on what that means.
@available(macOS 15.4, *)
private struct SiteList: View {
    let item: Installed
    @ObservedObject var extensions: Extensions
    @State private var typed = ""

    var body: some View {
        let access = extensions.siteAccess(item.id)
        VStack(alignment: .leading, spacing: 6) {
            if access.mode == .some {
                ForEach(access.hosts, id: \.self) { host in
                    HStack(spacing: 6) {
                        Text(host)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1)
                        Spacer(minLength: 6)
                        Button {
                            extensions.setSiteAccess(item.id, access.removing(host))
                        } label: {
                            Image(systemName: "xmark")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundStyle(Palette.muted)
                                .frame(width: 18, height: 18)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("\(host) entfernen")
                        .help("\(host) entfernen")
                    }
                }
                HStack(spacing: 8) {
                    ZStack(alignment: .leading) {
                        if typed.isEmpty {
                            Text("Website hinzufügen, z. B. example.com")
                                .foregroundStyle(Palette.muted.opacity(0.8))
                        }
                        TextField("", text: $typed)
                            .textFieldStyle(.plain)
                            .foregroundStyle(Palette.ink)
                            .onSubmit(add)
                            .accessibilityLabel("Website für \(item.name) hinzufügen")
                    }
                    .font(.system(size: 12))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                    .background(Palette.wash, in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                    Pill("Hinzufügen", action: add)
                        .disabled(SiteAccess.host(from: typed) == nil)
                }
            }
            Text(note(access))
                .font(.system(size: 11))
                .foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func add() {
        guard let host = SiteAccess.host(from: typed) else { return }
        extensions.setSiteAccess(item.id, extensions.siteAccess(item.id).adding(host))
        typed = ""
    }

    private func note(_ access: SiteAccess) -> String {
        var out = access.mode == .some
            ? "Subdomains sind eingeschlossen. Auf anderen Seiten gilt die Freigabe nach einem Klick auf das Symbol bis zum Verlassen der Website."
            : "Klicke zum Aktivieren auf das Symbol. Die Freigabe gilt bis zum Verlassen der Website in diesem Tab."
        if SiteAccess.needsEverySite(name: item.name, said: Extensions.settings(for: item.id)) {
            out += " \(item.name) benötigt zum Ausfüllen von Anmeldungen eventuell Zugriff auf alle Websites."
        }
        return out
    }
}

/// On an extension's page in the Chrome Web Store, the offer to add it —
/// where the store's own button only says "Switch to Chrome".
struct StoreOffer: View {
    @ObservedObject var browser: Browser

    var body: some View {
        if #available(macOS 15.4, *), let tab = browser.active {
            Watch(tab: tab, extensions: .shared)
        }
    }

    @available(macOS 15.4, *)
    private struct Watch: View {
        @ObservedObject var tab: Tab
        @ObservedObject var extensions: Extensions

        var body: some View {
            // Only where the page's own "Add to Search" isn't in place — a
            // store that has changed its markup still gets a way in.
            if let url = tab.address, let id = Crx.storeID(of: url),
               tab.storePlaced != id, !extensions.installed.contains(where: { $0.id == id }) {
                HStack(spacing: 12) {
                    Image(systemName: "puzzlepiece.extension")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Palette.muted)
                    Text(extensions.busy.contains(id) ? "Wird hinzugefügt …" : "Zu Search hinzufügen")
                        .font(.system(size: 12.5))
                        .foregroundStyle(Palette.ink)
                    if extensions.busy.contains(id) {
                        Ring(size: 10)
                    } else {
                        Button("Hinzufügen") { extensions.install(from: id) }
                            .buttonStyle(.plain)
                            .font(.system(size: 12))
                            .foregroundStyle(Palette.ground)
                            .padding(.horizontal, 11)
                            .padding(.vertical, 5)
                            .background(Palette.ink, in: Capsule())
                    }
                }
                .padding(.leading, 16)
                .padding(.trailing, 10)
                .padding(.vertical, 9)
                .background(Palette.ground, in: Capsule())
                .overlay(Capsule().strokeBorder(Palette.hairline, lineWidth: 1))
                .shadow(color: .black.opacity(0.12), radius: 20, y: 6)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    static func isStorePage(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "https", url.user == nil, url.password == nil else { return false }
        let host = url.host()?.lowercased() ?? ""
        return host == "chromewebstore.google.com"
            || (host == "chrome.google.com" && url.path.hasPrefix("/webstore"))
    }
}

/// Settings › Browsing › Searching › Home page: what a new tab opens to, while an
/// extension offers a page for it. Search's own page with the address field
/// ready, or the page of an extension that asked to take its place, and
/// the way back from one that did. With nothing offered there is nothing to
/// pick, so the line isn't there at all, and neither is its hairline.
struct HomePageLine: View {
    var body: some View {
        if #available(macOS 15.4, *) {
            Chooser(extensions: .shared)
        }
    }

    @available(macOS 15.4, *)
    private struct Chooser: View {
        @ObservedObject var extensions: Extensions

        var body: some View {
            let askers = extensions.newTabAskers
            let current = extensions.newTabPageID
            if !askers.isEmpty {
                Rule()
                SettingRow(icon: "house", title: "Startseite", detail: detail(askers, current)) {
                    Picker("", selection: Binding(
                        get: { current ?? "" },
                        set: { extensions.setNewTabPage($0.isEmpty ? nil : $0) }
                    )) {
                        Text("Standardseite von Search").tag("")
                        Divider()
                        ForEach(askers) { Text($0.name).tag($0.id) }
                    }
                    .labelsHidden()
                    .pickerStyle(.menu)
                    .fixedSize()
                }
            }
        }

        private func detail(_ askers: [Installed], _ current: String?) -> String {
            if let current, let name = askers.first(where: { $0.id == current })?.name {
                return "Neue Tabs zeigen wie festgelegt die Seite von \(name)."
            }
            return askers.count == 1
                ? "Neue Tabs sind leer. \(askers[0].name) möchte eine eigene Seite anzeigen."
                : "Neue Tabs sind leer. \(askers.count) Erweiterungen möchten eine eigene Seite anzeigen."
        }
    }
}
