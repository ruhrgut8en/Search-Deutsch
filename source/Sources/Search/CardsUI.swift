import AppKit
import SwiftUI

// What you see of saved cards and addresses (Cards.swift): the question
// after a form with a card went out, and the list in Settings › Passwords,
// under Fill in your contact details, with Add, Edit and Remove. A number
// is never shown in the list, only its last four digits; Edit shows it
// once the Mac's owner has said yes.

/// "Save Visa •••• 1234 in Search?" at the foot of the window.
struct CardSaveOffer: View {
    @ObservedObject var browser: Browser
    let offer: Browser.CardOffer

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { question; actions }.fixedSize()
            VStack(alignment: .leading, spacing: 12) {
                question
                ViewThatFits(in: .horizontal) {
                    actions.fixedSize()
                    VStack(alignment: .leading, spacing: 10) { buttons }
                }
            }
        }
        .font(.system(size: 12))
        .buttonStyle(.plain)
        .padding(.leading, 16)
        .padding(.trailing, 12)
        .padding(.vertical, 9)
        .background(Palette.ground, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Palette.hairline, lineWidth: 1))
        .shadow(color: .black.opacity(0.12), radius: 20, y: 6)
    }

    private var question: some View {
        Text(CardKeeper.macHasPassword
             ? "\(offer.title) · \(offer.secret.expiry.short) in Search speichern? Der Sicherheitscode wird nie gespeichert."
             : "\(CardKeeper.needsPassword). Danach kann Search \(offer.title) sichern.")
            .font(.system(size: 12.5))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View { HStack(spacing: 12) { buttons } }

    @ViewBuilder
    private var buttons: some View {
        Button("Sichern") { browser.keepCardOffer() }
            .foregroundStyle(Palette.ground)
            .padding(.horizontal, 11)
            .padding(.vertical, 5)
            .background(Palette.ink, in: Capsule())
        Button("Später") { browser.dropCardOffer() }
            .foregroundStyle(Palette.muted)
        Button("Hier nie") { browser.neverCardOffer() }
            .foregroundStyle(Palette.muted)
    }
}

/// Settings › Passwords, under Fill in your contact details, while Cards and
/// addresses saved in Search is on.
struct SavedCardsSettings: View {
    @ObservedObject var browser: Browser
    @State private var cards: [SavedCard] = []
    @State private var places: [SavedAddress] = []

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(cards) { card in
                Rule()
                SettingRow(icon: "creditcard", title: card.title, detail: card.detail) {
                    HStack(spacing: 8) {
                        Pill("Bearbeiten …") { edit(card) }
                        Pill("Entfernen") { remove(card) }
                    }
                }
            }
            ForEach(places) { place in
                Rule()
                SettingRow(icon: "house", title: place.name.isEmpty ? place.oneLine : place.name,
                           detail: place.name.isEmpty ? "Gespeicherte Adresse" : place.oneLine) {
                    HStack(spacing: 8) {
                        Pill("Bearbeiten …") { edit(place) }
                        Pill("Entfernen") { remove(place) }
                    }
                }
            }
            Rule()
            SettingRow(icon: "plus.circle", title: "Karte oder Adresse hinzufügen",
                       detail: "Nur im Schlüsselbund dieses Mac gespeichert. Der Sicherheitscode wird nie gespeichert",
                       more: "Kartennummer, Name und Ablaufdatum bleiben im lokalen Schlüsselbund dieses Mac. Sie werden nicht synchronisiert. Vor dem Ausfüllen bestätigst du mit Touch ID oder deinem Mac-Passwort. Das gilt eine Minute für die jeweilige Website. Search füllt nur Kartenfelder der Seite, derselben Website oder eines eingebetteten bekannten Zahlungsdienstes wie Stripe aus. In privaten Tabs sowie für Agenten und Skripte ist die Funktion gesperrt. Nach einer Zahlung speichert Search die eingegebene Karte nur mit deiner Zustimmung.") {
                HStack(spacing: 8) {
                    Pill("Karte hinzufügen …") { addCard() }
                    Pill("Adresse hinzufügen …") { addAddress() }
                }
            }
            if !CardKeeper.never.isEmpty {
                Rule()
                SettingRow(icon: "hand.raised.slash", title: "Websites, auf denen Search das Speichern von Karten nie anbietet",
                           detail: "\(CardKeeper.never.count) Websites") {
                    Pill("Vergessen") {
                        CardKeeper.never = []
                        reload()
                    }
                }
            }
        }
        .onAppear(perform: reload)
        .onChange(of: browser.cardsChanged) { _, _ in reload() }
    }

    private func reload() {
        cards = CardKeeper.shelf.cards()
        places = CardKeeper.shelf.addresses()
    }

    private func addCard() {
        guard CardKeeper.macHasPassword else { browser.announce(CardKeeper.needsPassword); return }
        CardEditor.card(title: "Karte hinzufügen", confirm: "Hinzufügen", initial: nil) { secret, nickname in
            guard CardKeeper.shelf.keep(secret, nickname: nickname, replacing: nil) != nil else {
                browser.announce("Der Schlüsselbund lehnte es ab")
                return
            }
            browser.cardsChanged &+= 1
        }
    }

    /// The number is shown only once the Mac's owner has said yes.
    private func edit(_ card: SavedCard) {
        CardProof.ask("settings", reason: "\(card.title) anzeigen") { context in
            guard let context, let secret = CardKeeper.shelf.secret(of: card.id, context: context) else { return }
            CardEditor.card(title: "\(card.title) bearbeiten", confirm: "Sichern", initial: (secret, card.nickname)) { changed, nickname in
                guard CardKeeper.shelf.keep(changed, nickname: nickname, replacing: card.id) != nil else {
                    browser.announce("Der Schlüsselbund lehnte es ab")
                    return
                }
                browser.cardsChanged &+= 1
            }
        }
    }

    private func remove(_ card: SavedCard) {
        Ask.sure("\(card.title) entfernen?", detail: "Die Karte wird aus dem Schlüsselbund dieses Mac entfernt.", confirm: "Entfernen") {
            CardKeeper.shelf.remove(card: card.id)
            browser.cardsChanged &+= 1
        }
    }

    private func addAddress() {
        CardEditor.address(title: "Adresse hinzufügen", confirm: "Hinzufügen", initial: SavedAddress()) { place in
            guard CardKeeper.shelf.keep(place) else { browser.announce("Der Schlüsselbund lehnte es ab"); return }
            browser.cardsChanged &+= 1
        }
    }

    private func edit(_ place: SavedAddress) {
        CardEditor.address(title: "Adresse bearbeiten", confirm: "Sichern", initial: place) { changed in
            guard CardKeeper.shelf.keep(changed) else { browser.announce("Der Schlüsselbund lehnte es ab"); return }
            browser.cardsChanged &+= 1
        }
    }

    private func remove(_ place: SavedAddress) {
        Ask.sure("Diese Adresse entfernen?", detail: place.oneLine, confirm: "Entfernen") {
            CardKeeper.shelf.remove(address: place.id)
            browser.cardsChanged &+= 1
        }
    }
}

/// The forms behind Add and Edit: an alert with a few boxes, asked again
/// with what was wrong until it is right or cancelled. Never in a test run,
/// which has no screen to put it on (bench `cards` adds them there).
@MainActor
enum CardEditor {
    private static func box(_ placeholder: String, _ value: String, width: CGFloat = 300) -> NSTextField {
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: width, height: 24))
        field.placeholderString = placeholder
        field.stringValue = value
        return field
    }

    private static func stack(_ rows: [(String, NSView)]) -> NSView {
        let grid = NSGridView(views: rows.map { label, view in
            let name = NSTextField(labelWithString: label)
            name.alignment = .right
            return [name, view]
        })
        grid.rowSpacing = 6
        grid.columnSpacing = 8
        grid.frame = NSRect(x: 0, y: 0, width: 420, height: CGFloat(rows.count) * 30)
        return grid
    }

    static func card(title: String, confirm: String, initial: (CardSecret, String)?, problem: String? = nil,
                     typed: [String]? = nil, then: @escaping (CardSecret, String) -> Void) {
        guard !Store.testing else { return }
        let number = box("1234 5678 9012 3456", typed?[0] ?? initial?.0.number ?? "")
        let expiry = box("MM/JJ", typed?[1] ?? initial?.0.expiry.short ?? "", width: 90)
        let holder = box("Wie auf der Karte", typed?[2] ?? initial?.0.holder ?? "")
        let nickname = box("Optional, z. B. Arbeit", typed?[3] ?? initial?.1 ?? "")
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = problem ?? "Die Karte wird nur im Schlüsselbund dieses Mac gespeichert. Den Sicherheitscode auf der Rückseite musst du jedes Mal neu eingeben."
        alert.accessoryView = stack([("Kartennummer", number), ("Gültig bis", expiry), ("Name auf der Karte", holder), ("Kurzname", nickname)])
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: "Abbrechen")
        alert.window.initialFirstResponder = number
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        let values = [number.stringValue, expiry.stringValue, holder.stringValue, nickname.stringValue]
        func again(_ why: String) {
            card(title: title, confirm: confirm, initial: initial, problem: why, typed: values, then: then)
        }
        guard let digits = CardNumber.clean(values[0]), CardNumber.valid(digits) else {
            again("Die Kartennummer scheint ungültig zu sein. Prüfe die Ziffern.")
            return
        }
        guard let when = CardExpiry.parse(values[1]) else {
            again("Gib das Ablaufdatum wie auf der Karte ein, zum Beispiel 08/29.")
            return
        }
        let name = values[2].trimmingCharacters(in: .whitespacesAndNewlines)
        then(CardSecret(number: digits, holder: String(name.prefix(80)), expiry: when),
             String(values[3].trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)))
    }

    static func address(title: String, confirm: String, initial: SavedAddress, then: @escaping (SavedAddress) -> Void) {
        guard !Store.testing else { return }
        let lines = initial.street.components(separatedBy: .newlines)
        let name = box("Vollständiger Name", initial.name)
        let company = box("Optional", initial.organization)
        let line1 = box("Straße und Hausnummer", lines.first ?? "")
        let line2 = box("Wohnung, Etage (optional)", lines.dropFirst().joined(separator: ", "))
        let city = box("Ort", initial.city)
        let region = box("Bundesland oder Region (optional)", initial.region)
        let zip = box("Postleitzahl", initial.postalCode, width: 120)
        let country = box("DE, AT, CH …", initial.country, width: 70)
        let email = box("Optional", initial.email)
        let phone = box("Optional", initial.phone)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = "Die Adresse bleibt im Schlüsselbund dieses Mac. Search bietet sie unter Adressfeldern zusammen mit deiner Kontaktkarte an."
        alert.accessoryView = stack([("Name", name), ("Firma", company), ("Adresse", line1), ("", line2), ("Ort", city),
                                     ("Region", region), ("Postleitzahl", zip), ("Land", country), ("E-Mail", email), ("Telefon", phone)])
        alert.addButton(withTitle: confirm)
        alert.addButton(withTitle: "Abbrechen")
        alert.window.initialFirstResponder = name
        guard alert.runModal() == .alertFirstButtonReturn else { return }
        func clean(_ field: NSTextField) -> String { String(field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines).prefix(200)) }
        var place = initial
        place.name = clean(name)
        place.organization = clean(company)
        place.street = [clean(line1), clean(line2)].filter { !$0.isEmpty }.joined(separator: "\n")
        place.city = clean(city)
        place.region = clean(region)
        place.postalCode = clean(zip)
        place.country = String(clean(country).uppercased().prefix(2))
        place.countryName = SavedAddress.countryName(place.country)
        place.email = clean(email)
        place.phone = clean(phone)
        guard !place.isEmpty else { return }
        then(place)
    }
}
