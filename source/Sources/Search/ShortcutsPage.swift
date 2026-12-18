import AppKit
import SwiftUI

/// Settings › Keyboard & Mouse › Shortcuts: every menu command with its key, a card to a menu,
/// narrowed by name or key. Click a key and press the new one; right-click
/// to clear it or put the default back.
struct ShortcutsPage: View {
    @ObservedObject var browser: Browser
    @ObservedObject var store: ShortcutStore
    @ObservedObject var prefs: Preferences

    @State private var hunt = ""
    @FocusState private var hunting: Bool

    /// By name, or by key as the menus write it: "tab" and "⌘T" both find New Tab.
    private func shown(_ command: Command) -> Bool {
        if command.section == .spaces, !prefs.usesSpaces { return false }
        if command.section == .profiles, !Profiles.shared.several { return false }
        if Command.ai.contains(command.id), !browser.prefs.ai { return false }
        if Command.dusk.contains(command.id), !browser.prefs.darkensPages { return false }
        if Command.archive.contains(command.id), prefs.tabLife == .never { return false }
        if Command.capture.contains(command.id), !prefs.capturesPages { return false }
        if Command.styles.contains(command.id), !prefs.sitesStyles { return false }
        return command.found(by: hunt, key: store.key(for: command.id))
    }

    /// The keys that pick a tab by its place: not a menu command, and not
    /// yours to move one by one, but listed so they can be found, with the
    /// switch that hands ⌘1–⌘9 to the spaces.
    private var numbersShown: Bool {
        let words = hunt.trimmingCharacters(in: .whitespaces)
        guard !words.isEmpty else { return true }
        let key = words.replacingOccurrences(of: " ", with: "")
        return "Tab 1 bis 9".localizedCaseInsensitiveContains(words) || "numbers".localizedCaseInsensitiveContains(words)
            || KeyCombo.tabNumbers.localizedCaseInsensitiveContains(key)
            || (1...9).contains { KeyCombo.tabNumber($0).display.localizedCaseInsensitiveContains(key) }
    }

    private var numbersNote: String {
        if prefs.usesSpaces && prefs.spacesOnCommand {
            return "Die neunte Taste wählt den letzten Tab. Mit ⌘1 bis ⌘9 wechselst du den Bereich. Siehe Einstellungen › Bereiche & Pins."
        }
        return prefs.usesSpaces
            ? "Die neunte Taste wählt den letzten Tab. Die Belegung für Bereiche findest du unter Einstellungen › Bereiche & Pins."
            : "Die neunte Taste wählt den letzten Tab. Bei aktivierten Bereichen kannst du mit diesen Tasten auch zwischen Bereichen wechseln."
    }

    func singleKeys(matching query: String) -> [ModernKeys.Binding] {
        guard prefs.singleKeyNavigation else { return [] }
        let available = ModernKeys.availableKeys(in: browser)
        let words = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return ModernKeys.bindings.filter { binding in
            guard binding.keys.contains(where: { available.contains($0.lowercased()) }) else { return false }
            return words.isEmpty || binding.title.localizedCaseInsensitiveContains(words)
                || binding.keys.contains { $0.localizedCaseInsensitiveContains(words) }
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Hunt(text: $hunt, prompt: "Befehle oder Tasten suchen", focus: $hunting)
            let singleKeys = singleKeys(matching: hunt)
            if !singleKeys.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Caption("Zusätzliche Einzeltastenbefehle")
                    let tabKey = store.key(for: "file.newTab")?.display ?? "nicht belegt"
                    let windowKey = store.key(for: "file.newWindow")?.display ?? "nicht belegt"
                    Text("Drücke die Leertaste oder /, um in einem neuen Tab zu suchen. Neuer Tab (\(tabKey)) und Neues Fenster (\(windowKey)) sind Menübefehle.")
                        .font(.callout)
                        .foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                    Card {
                        ForEach(Array(singleKeys.enumerated()), id: \.element.keys) { index, binding in
                            if index > 0 { Rule() }
                            Line(binding.title) {
                                FixedKey(text: binding.keys.joined(separator: " oder "))
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            }
            let found = Command.all.filter(shown)
            let numbers = numbersShown
            if found.isEmpty, !numbers, singleKeys.isEmpty { Nothing("Kein Befehl für diesen Namen oder diese Taste") }
            ForEach(Command.Section.allCases, id: \.self) { section in
                let commands = found.filter { $0.section == section }
                let numbered = section == .tabs && numbers
                if !commands.isEmpty || numbered {
                VStack(alignment: .leading, spacing: 6) {
                    Caption(section.rawValue)
                    Card {
                        ForEach(Array(commands.enumerated()), id: \.element.id) { index, command in
                            if index > 0 { Rule() }
                            Line(command.title) {
                                KeyBox(browser: browser, store: store, id: command.id)
                            }
                            .contextMenu {
                                Button("Kurzbefehl entfernen") { store.clear(command.id) }
                                    .disabled(store.key(for: command.id) == nil)
                                Button("Auf Standard zurücksetzen") { store.reset(command.id) }
                                    .disabled(!store.isChanged(command.id))
                            }
                        }
                        if numbered {
                            if !commands.isEmpty { Rule() }
                            Line("Tab 1 bis 9", numbersNote) {
                                FixedKey(text: KeyCombo.tabNumbers)
                                    .help("Unter „Einstellungen › Bereiche und angeheftete Tabs“ festlegen")
                            }
                        }
                    }
                }
                }
            }
            if #available(macOS 15.4, *) { extensionCommands }
            if store.anyChanged || prefs.peekClick != .shift, hunt.isEmpty {
                Pill("Alle auf Standard zurücksetzen") {
                    store.resetAll()
                    prefs.peekClick = .shift
                }
            }
        }
    }
}

extension ShortcutsPage {
    /// The commands extensions bring, with the keys their manifests ask for
    /// unless you gave them others (#189).
    @available(macOS 15.4, *)
    @ViewBuilder private var extensionCommands: some View {
        let words = hunt.trimmingCharacters(in: .whitespaces)
        let commands = store.extensionCommands().filter { item in
            words.isEmpty || item.command.title.localizedCaseInsensitiveContains(words)
                || item.extensionName.localizedCaseInsensitiveContains(words)
                || (store.key(for: item.id)?.display ?? "").localizedCaseInsensitiveContains(words.replacingOccurrences(of: " ", with: ""))
        }
        if !commands.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Caption("Erweiterungen")
                Card {
                    ForEach(Array(commands.enumerated()), id: \.element.id) { index, item in
                        if index > 0 { Rule() }
                        Line(item.command.title, item.extensionName) {
                            KeyBox(browser: browser, store: store, id: item.id)
                        }
                        .contextMenu {
                            Button("Kurzbefehl entfernen") { store.clear(item.id) }
                                .disabled(store.key(for: item.id) == nil)
                            Button("Auf Standard zurücksetzen") { store.reset(item.id) }
                                .disabled(!store.isChanged(item.id))
                        }
                    }
                }
            }
        }
    }
}

/// Keys that are listed but not moved here, drawn as a KeyBox at rest.
private struct FixedKey: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.system(size: 12))
            .foregroundStyle(Palette.muted)
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(minWidth: 64, minHeight: 24)
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 1)
            )
    }
}

/// The key a command is on. Click it and press another: that key moves
/// here, from whichever command had it. Esc stops without changing it,
/// ⌫ takes it off.
private struct KeyBox: View {
    let browser: Browser
    @ObservedObject var store: ShortcutStore
    /// A menu command's id, or an extension command's ("ext:…").
    let id: String

    @State private var listening = false
    @State private var monitor: Any?
    @State private var note: String?
    @State private var hovering = false
    /// A key another command has, pressed once: pressed again, it moves here.
    @State private var taking: KeyCombo?

    var body: some View {
        Button(action: listen) {
            Text(label)
                .font(.system(size: 12, weight: store.isChanged(id) ? .semibold : .regular))
                .foregroundStyle(listening || store.key(for: id) != nil ? Palette.ink : Palette.muted)
                .lineLimit(1)
                .padding(.horizontal, 10)
                .frame(minWidth: 64, minHeight: 24)
                .background(listening ? Palette.hover : (hovering ? Palette.hover : Palette.ground),
                            in: RoundedRectangle(cornerRadius: 7, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(listening ? Palette.ink.opacity(0.4) : Palette.hairline, lineWidth: 1)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // What the Shortcuts group's line under its title used to say.
        .help("Klicken und neuen Kurzbefehl drücken")
        .onHover { hovering = $0 }
        .onDisappear(perform: stop)
    }

    private var label: String {
        if let taking, let other = store.owner(of: taking, except: id) {
            return "Von \(other.title) belegt. Zum Übernehmen erneut drücken"
        }
        if let note { return note }
        if listening { return "Geben Sie eine Abkürzung ein" }
        return store.key(for: id)?.display ?? "None"
    }

    private func listen() {
        guard !listening else { return stop() }
        listening = true
        note = nil
        taking = nil
        store.recording = true
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            take(event)
            return nil
        }
    }

    private func take(_ event: NSEvent) {
        let flags = event.modifierFlags.intersection([.command, .option, .control, .shift])
        if event.keyCode == 53, flags.isEmpty { return stop() }
        if [51, 117].contains(event.keyCode), flags.isEmpty {
            store.clear(id)
            return stop()
        }
        guard let combo = KeyCombo(event: event) else { return }
        guard combo.isUsable else { return say("Drücke zusätzlich ⌘, ⌥ oder ⌃") }
        // ⌘1–⌘9 (or ⌃1–⌃9) pick tabs: the whole set moves, with its switch.
        guard !combo.isTabNumber else {
            return say(browser.prefs.usesSpaces ? "Wählt einen Tab aus. Siehe „Bereiche und angeheftete Tabs“" : "Wählt einen Tab aus")
        }
        guard !KeyCombo.isReserved(combo) else { return say("Kann nicht geändert werden") }
        // The switcher stays up while its key's ⌃, ⌥ or ⌘ is held, and
        // takes the tab picked when it is let go of: a key needs one.
        guard id != Command.recentTabs || combo.control || combo.option || combo.command
        else { return say("Halte zusätzlich ⌃, ⌥ oder ⌘ gedrückt") }
        // An extension's command takes a key as its manifest would: one
        // that types a character, not an arrow or a function key.
        guard !id.hasPrefix("ext:") || combo.key.count == 1 else { return say("Nicht für Erweiterungen verfügbar") }
        guard !id.hasPrefix("ext:") || !KeyCombo.isBrowserOnly(combo) else { return say("Nicht für Erweiterungen verfügbar") }
        if store.owner(of: combo, except: id) != nil, taking != combo {
            taking = combo
            return
        }
        let other = store.owner(of: combo, except: id)
        store.assign(combo, to: id)
        stop()
        if let other { browser.announce("\(combo.display) von \(other.title) verschoben") }
        // A key macOS keeps for itself, as Spotlight's ⌘Space, reaches
        // Search only while macOS lets go of it (#1956): said, not refused.
        if HotKey.usedByMacOS(code: event.keyCode, modifiers: HotKey.modifiers(of: combo)) {
            browser.announce("macOS verwendet ebenfalls \(combo.display). Unter Systemeinstellungen › Tastatur › Tastaturkurzbefehle kannst du das ändern.")
        } else if combo == KeyCombo("space") {
            browser.announce("⌘Leertaste steht zur Verfügung, solange Spotlight diese Kombination nicht verwendet.")
        }
    }

    /// Why that key won't do, for a moment, still listening.
    private func say(_ text: String) {
        note = text
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { if note == text { note = nil } }
    }

    private func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        listening = false
        note = nil
        taking = nil
        store.recording = false
    }
}
