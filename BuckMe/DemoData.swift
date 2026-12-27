import Foundation

/// Everything the app displays is fixed sample content. Nothing here talks to a
/// bank, a network or any storage.
enum DemoData {
    static let checking = "$71,637"
    static let savings = "$100,000"

    struct Transaction: Identifiable {
        let id: Int
        let name: String
        let amount: Int
        var photo: String? {
            switch name {
            case "Randy": "avatarRandy"
            case "Yasmani": "avatarYasmani"
            case "Lorena": "avatarLorena"
            default: nil
            }
        }
        var digits: String { "$" + abs(amount).formatted(.number.locale(Locale(identifier: "en_US"))) }
    }

    // The first five match the screenshot; the rest continue the list off screen.
    static let transactions: [Transaction] = [
        ("Randy", 14_565), ("Toll Charge", -5), ("Randy", 7_490), ("Yasmani", 10_800), ("Randy", 1_900),
        ("Toll Charge", -5), ("RydeMe", -48), ("Yasmani", 6_250), ("Lorena", -5_000), ("Randy", 3_120),
        ("Toll Charge", -5), ("Garage", -12_400), ("Randy", 9_875), ("RydeMe", -36), ("Yasmani", 4_400),
        ("Toll Charge", -5), ("Randy", 2_650), ("Lorena", -5_000), ("Yasmani", 8_300), ("Randy", 5_015),
    ].enumerated().map { Transaction(id: $0.offset, name: $0.element.0, amount: $0.element.1) }
}

/// Full-screen text pages (FAQ answers and confirmations).
struct Message: Hashable {
    var title: String
    var paragraphs: [String]

    static let limits = Message(title: "How do limits work?", paragraphs: [
        "If you hit your balance limit, any incoming payments will remain pending until there is space in your account for the full deposit.",
        "You can withdraw cash at an ATM or transfer funds to your Family Savings account to free up space.",
    ])
    static let upgrade = Message(title: "When will my account upgrade?", paragraphs: [
        "Your account upgrades when you reach your next Family Savings goal.",
        "Each upgrade raises your account limit, adds an interest bonus and unlocks new partner discounts.",
    ])
    static let savings = Message(title: "How does Family Savings work?", paragraphs: [
        "Family Savings is a shared vault for you and your partner. Tap Buck Yourself to move money in from Checking.",
        "Once money is in, it is locked away for good and cannot be withdrawn or spent.",
    ])
    static let atm = Message(title: "Destination Set", paragraphs: [
        "The nearest ATM has been set as your destination.",
        "Deposit cash there to add it to your Checking Account.",
    ])
    static let paid = Message(title: "Payment Sent", paragraphs: [
        "$5,000 is on its way to Lorena Caminos.",
    ])
}
