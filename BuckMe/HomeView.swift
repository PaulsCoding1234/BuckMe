import SwiftUI

struct HomeView: View {
    enum Item: CaseIterable { case checking, savings, perks, atm, limits, upgrade, savingsFAQ, video }

    @Binding var path: [Route]
    @State private var selection: Item = .checking

    /// Vertical centre of each item, in design units from the top of the page.
    private static let centers: [(Item, CGFloat)] = [
        (.checking, 262), (.savings, 893), (.perks, 1368), (.atm, 1628),
        (.limits, 1972), (.upgrade, 2123), (.savingsFAQ, 2287), (.video, 2437),
    ]

    var body: some View {
        VStack(spacing: 0) {
            HomeHeader()
            ScrollPage(onScroll: follow) {
                VStack(spacing: u(36)) {
                    item(.checking, radius: 42, gap: Color(hex: 0xF3DCD2), to: .checking) { CheckingCard(pill: "Checking Account") }
                    item(.savings, radius: 45, to: .savings) { savingsCard }
                    item(.perks, to: .perks) { perksRow }
                    item(.atm, radius: 45, to: .message(.atm)) { atmCard }
                    Text("FAQs").style(.body, .inkSoft)
                        .frame(width: u(812), height: u(44), alignment: .leading)
                    item(.limits, to: .message(.limits)) { LinkRow(title: "How do limits work?") }
                    item(.upgrade, to: .message(.upgrade)) { LinkRow(title: "When will my account\nupgrade?", lines: 2) }
                    item(.savingsFAQ, to: .message(.savings)) { LinkRow(title: "How does the Family Savings\naccount work?", lines: 2) }
                    item(.video, to: .video) { LinkRow(title: "Family Savings Video") }
                }
                .padding(.top, u(56))
                .padding(.bottom, u(45))
            }
        }
        .background(PageBackground())
    }

    private func follow(_ y: CGFloat) {
        let nearest = Self.centers.min { abs($0.1 - y) < abs($1.1 - y) }!.0
        if nearest != selection { selection = nearest }
    }

    private func item(_ id: Item, radius: CGFloat = 16, gap: Color = .cream, to route: Route,
                      @ViewBuilder label: () -> some View) -> some View {
        Selectable(id: id, selection: $selection, radius: radius, gap: gap) { path.append(route) } label: { label() }
    }

    private var savingsCard: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: u(38), style: .continuous).fill(Color.panelPink).at(16, 16, 766, 404)
            Mascot(scene: .coinStack).at(261, 95, 290, 290)
            Text(DemoData.savings).style(.money, .purple).at(0, 442, 796, 80)
            ProgressLine(width: 541).at(0, 542, 796, 24)
            Text("Goal $100K").style(.body, .inkMuted).at(0, 571, 796, 80)
            PillRow(title: "Family Savings") { PiggyIcon(style: AnyShapeStyle(Color.inkSoft)) }.offset(x: u(33), y: u(661))
        }
        .frame(width: u(798), height: u(776), alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: u(45), style: .continuous).fill(Color(hex: 0xF1E5C9)))
    }

    private var perksRow: some View {
        RowPanel(height: 103) {
            CardThumb().at(15, 18, 103, 66)
            Text("Perks").style(.body, .inkSoft).line(139, midY: 51)
            Chevron().at(726, 0, 26, 103)
        }
    }

    private var atmCard: some View {
        ZStack(alignment: .topLeading) {
            ATMIcon().at(62, 49, 133, 162)
            Text("ATM Finder").style(.finder, .ink).at(300, 147, 453, 80, .trailing)
            PillRow(title: "Set Destination") { CashIcon() }.offset(x: u(34), y: u(236))
        }
        .frame(width: u(798), height: u(352), alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: u(45), style: .continuous).fill(Color(hex: 0xF3E7CC)))
    }
}

/// The metallic checking card, shared by the home and Checking Account screens.
struct CheckingCard: View {
    var pill: String
    var body: some View {
        ZStack(alignment: .topLeading) {
            CardArt()
            Text(DemoData.checking).style(.cardMoney, .creamText).at(242, 161, 504, 120, .trailing)
            PillRow(title: pill, text: Color(hex: 0xEFDFC4), line: Color(hex: 0x8F7E6C)) {
                CardIcon(color: Color(hex: 0xF0E0C5))
            }
            .offset(x: u(31), y: u(299))
        }
        .frame(width: u(794), height: u(412), alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: u(42), style: .continuous))
    }
}
