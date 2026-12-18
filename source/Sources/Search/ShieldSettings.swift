import SwiftUI

struct ShieldSettings: View {
    @ObservedObject private var shield = Shield.shared
    @ObservedObject private var custom = CustomFilters.shared
    @State private var site = ""
    @State private var listURL = ""
    @State private var draft = ""

    private var newSite: String? {
        Shield.normalizedHost(site).flatMap { shield.paused.contains($0) ? nil : $0 }
    }

    private var newList: URL? {
        CustomFilters.subscriptionURL(listURL).flatMap { custom.lists.contains($0.absoluteString) ? nil : $0 }
    }

    var body: some View {
        Rule()
        Line("Websites ohne Schutz", "Enthält Subdomains. Offene Seiten ändern sich beim erneuten Laden.") {
            HStack(spacing: 8) {
                TextField("Website", text: $site, prompt: Text(verbatim: "example.com"))
                    .frame(maxWidth: 145)
                    .onSubmit(addSite)
                Pill("Hinzufügen", action: addSite)
                    .fixedSize(horizontal: true, vertical: false)
                    .disabled(newSite == nil)
            }
        }
        ForEach(shield.paused.sorted(), id: \.self) { host in
            Rule()
            Line(host) {
                Pill("Entfernen") { shield.pause(host, false) }
                    .accessibilityLabel("\(host) aus den Ausnahmen des Werbeblockers entfernen")
            }
        }
        Rule()
        Line("Eigene Filter verwenden", "Fügen Sie Regeln und Filterlisten in uBlock Origin oder Adblock Plus Syntax hinzu.") {
            Switch(on: Binding(get: { custom.enabled }, set: custom.setEnabled))
                .accessibilityLabel("Eigene Filter verwenden")
        }
        if custom.enabled {
            customSettings
        }
    }

    private var customSettings: some View {
        Group {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Meine Filter").font(.system(size: 13)).foregroundStyle(Palette.ink)
                    Spacer()
                    Pill("Sichern") { custom.save(draft) }.disabled(draft == custom.myFilters)
                }
                TextEditor(text: $draft)
                    .font(.system(size: 12, design: .monospaced))
                    .frame(height: 100)
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Palette.hairline))
                    .accessibilityLabel("Meine Filter")
                Text("Geben Sie einen Filter pro Zeile ein. Ausnahmen gelten nur für benutzerdefinierte Filter. Verwenden Sie Sites, für die es deaktiviert ist, um alle Shield-Blockierungen für eine Site auszuschalten.")
                    .font(.system(size: 11.5))
                    .foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 11)
            .onAppear { draft = custom.myFilters }
            .onChange(of: custom.myFilters) { old, new in
                if draft == old { draft = new }
            }
            Rule()
            Line("Filterabonnements", "Gib die HTTPS-Adresse einer Filterliste ein.") {
                HStack(spacing: 8) {
                    TextField("URL der Filterliste", text: $listURL, prompt: Text(verbatim: "https://example.com/filters.txt"))
                        .frame(maxWidth: 160)
                        .onSubmit(addList)
                    Pill("Hinzufügen", action: addList)
                        .fixedSize(horizontal: true, vertical: false)
                        .disabled(newList == nil)
                }
            }
            ForEach(custom.lists, id: \.self) { list in
                Rule()
                Line(list, listStatus(list)) {
                    Pill("Entfernen") { custom.remove(list) }
                        .accessibilityLabel("Abonnement \(list) entfernen")
                }
            }
            Rule()
            Line("\(custom.ruleCount) Regeln, \(custom.skippedCount) übersprungen",
                 custom.trouble ?? (custom.refreshing ? "Updating subscriptions…"
                    : (custom.compiling ? "Filter werden vorbereitet. Das kann einige Minuten dauern …" : nil))) {
                Pill("Jetzt aktualisieren") { custom.updateNow() }
                    .disabled(custom.lists.isEmpty || custom.refreshing)
            }
        }
    }

    private func addSite() {
        guard let host = newSite else { return }
        shield.pause(host, true)
        site = ""
    }

    private func addList() {
        guard let url = newList else { return }
        custom.add(url)
        listURL = ""
    }

    private func listStatus(_ list: String) -> String? {
        let date = custom.lastUpdated[list]?.formatted(date: .abbreviated, time: .shortened)
        if let trouble = custom.listTrouble[list] {
            if let date { return "\(trouble). Last updated \(date)" }
            return trouble
        }
        return date.map { "Zuletzt aktualisiert \($0)" }
    }
}
