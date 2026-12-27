import SwiftUI

struct CheckingView: View {
    enum Item { case pay, buck, transactions }
    @Binding var path: [Route]
    @State private var selection: Item = .pay

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Checking Account")
            CheckingCard(pill: "Limit $100K").padding(.top, u(56))
            Spacer(minLength: 0)
            SheetPanel {
                Selectable(id: .pay, selection: $selection, radius: 20, gap: Color(hex: 0xF3D9CF)) { path.append(.pay) } label: {
                    ActionLabel(title: "Pay Someone", kind: .primary)
                }
                Selectable(id: .buck, selection: $selection, radius: 20) { path.append(.buckYourself) } label: {
                    ActionLabel(title: "Buck Yourself")
                }
                Selectable(id: .transactions, selection: $selection, radius: 20) { path.append(.transactions) } label: {
                    ActionLabel(title: "View Transactions")
                }
            }
        }
        .background(PageBackground())
    }
}

struct SavingsView: View {
    enum Item { case buck, transactions }
    @Binding var path: [Route]
    @State private var selection: Item = .buck

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Family Savings")
            // Taller than the mascot so coins can fall in from the top.
            Mascot(scene: .coinRain)
                .frame(width: u(352), height: u(437))
                .offset(x: u(8))
                .frame(width: u(900), height: u(470), alignment: .top)
            goalCard
            Spacer(minLength: 0)
            SheetPanel {
                Selectable(id: .buck, selection: $selection, radius: 20, gap: Color(hex: 0xF3D9CF)) { path.append(.buckYourself) } label: {
                    ActionLabel(title: "Buck Yourself", kind: .primary)
                }
                Selectable(id: .transactions, selection: $selection, radius: 20) { path.append(.transactions) } label: {
                    ActionLabel(title: "View Transactions")
                }
            }
        }
        .background {
            LinearGradient(colors: [Color(hex: 0xEFD9C8), Color(hex: 0xF0D9CA), Color(hex: 0xEFDDCA)], startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
        }
    }

    private var goalCard: some View {
        ZStack(alignment: .topLeading) {
            Text(DemoData.savings).style(.money, .purple).at(0, 23, 812, 80)
            Text("Decently Bucked").style(.body, Color(hex: 0x86509F))
                .frame(width: u(435), height: u(84))
                .background(Capsule().strokeBorder(LinearGradient.badgeLine, lineWidth: u(3.5)))
                .at(0, 116, 812, 84)
            HStack(spacing: u(51)) {
                CheckBadge(); CheckBadge(); LockBadge(); LockBadge()
            }
            .at(0, 240, 812, 66)
            Text("Available goal reached!").style(.body, Color(hex: 0x86735F)).at(0, 332, 812, 80)
        }
        .frame(width: u(812), height: u(437), alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: u(38), style: .continuous).fill(Color(hex: 0xF3E7CC)))
    }
}

struct TransactionsView: View {
    @State private var selection = 0

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Transactions")
            ScrollPage(thumbLength: 50, onScroll: follow) {
                LazyVStack(spacing: u(34)) {
                    Text("All").style(.body, .inkSoft)
                        .frame(width: u(812), height: u(56), alignment: .leading)
                        .padding(.bottom, -u(1))
                    ForEach(DemoData.transactions) { transaction in
                        Selectable(id: transaction.id, selection: $selection) {} label: { row(transaction) }
                    }
                }
                .padding(.top, u(60))
                .padding(.bottom, u(45))
            }
        }
        .background(PageBackground())
    }

    private func follow(_ y: CGFloat) {
        let index = min(DemoData.transactions.count - 1, max(0, Int((y - 149) / 277)))
        if index != selection { selection = index }
    }

    private func row(_ transaction: DemoData.Transaction) -> some View {
        ZStack(alignment: .topLeading) {
            Group {
                if let photo = transaction.photo { ProfilePhoto(name: photo, size: 68) } else { TollBadge() }
            }
            .at(34, 35, 68, 68)
            Text(transaction.name).style(.body, .inkSoft).line(125, midY: 70)
            Rectangle().fill(Color.hairline).at(33, 129, 733, 3)
            HStack(alignment: .firstTextBaseline, spacing: u(6)) {
                Text(transaction.amount > 0 ? "+" : "-").font(.system(size: u(54), weight: .semibold)).baselineOffset(u(3))
                Text(transaction.digits).style(.money, transaction.amount > 0 ? .purple : .ink)
            }
            .foregroundStyle(transaction.amount > 0 ? Color.purple : .ink)
            .line(transaction.amount > 0 ? 39 : 36, midY: 183)
        }
        .frame(width: u(798), height: u(243), alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: u(16), style: .continuous).fill(Color(hex: 0xF1E4C9)))
        .accessibilityElement(children: .combine)
    }
}

struct PaySomeoneView: View {
    @Binding var path: [Route]
    @State private var selection = 0

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Pay Someone")
            HStack(spacing: u(18)) {
                SuggestedIcon()
                Text("Suggested").style(.body, .inkSoft)
            }
            .frame(width: u(808), height: u(66), alignment: .leading)
            .padding(.top, u(41))
            .padding(.bottom, u(27))
            Selectable(id: 0, selection: $selection, radius: 20) { path.append(.confirmPayment) } label: {
                ZStack(alignment: .topLeading) {
                    ProfilePhoto(name: "avatarLorena", size: 126).at(18, 16, 126, 126)
                    Text("Lorena").style(.body, .inkSoft).line(165, midY: 80)
                    Rectangle().fill(Color.hairline).at(33, 161, 733, 3)
                    Text("$5,000").style(.money, .ink).line(36, midY: 234)
                    Text("Lorena Caminos").style(.body, Color(hex: 0x86735F)).line(36, midY: 325)
                }
                .frame(width: u(798), height: u(390), alignment: .topLeading)
                .background(RoundedRectangle(cornerRadius: u(20), style: .continuous).fill(Color(hex: 0xF2E6CB)))
            }
            Spacer(minLength: 0)
        }
        .background(PageBackground())
    }
}

struct AmountView: View {
    enum Mode { case buckYourself, payLorena }
    enum Item { case confirm, cancel }
    @Binding var path: [Route]
    var mode: Mode
    @State private var selection: Item = .confirm
    @State private var shake: CGFloat = 0

    private var isBuck: Bool { mode == .buckYourself }

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Amount")
            Text(isBuck ? "$100" : "$5,000").style(.moneyHuge, .purple)
                .offset(x: -u(9))
                .frame(width: u(817), height: u(214))
                .background(panel)
                .padding(.top, u(43))
            transferCard.padding(.top, u(16))
            Spacer(minLength: 0)
            SheetPanel {
                Selectable(id: .confirm, selection: $selection, radius: 20, gap: isBuck ? .cream : Color(hex: 0xF3D9CF), action: confirm) {
                    ActionLabel(title: isBuck ? "Buck Yourself" : "Pay Someone", kind: isBuck ? .locked : .primary)
                }
                .offset(x: shake)
                .accessibilityHint(isBuck ? "Locked until your next goal is available" : "")
                Selectable(id: .cancel, selection: $selection, radius: 20) { path.removeLast() } label: {
                    ActionLabel(title: "Cancel")
                }
            }
        }
        .background(PageBackground())
    }

    private var panel: some View {
        RoundedRectangle(cornerRadius: u(16), style: .continuous).fill(Color(hex: 0xF3E7CC))
    }

    private func confirm() {
        guard isBuck else { path.append(.message(.paid)); return }
        // The current goal is already full, so the button is locked, as in the screenshot.
        shake = u(10)
        withAnimation(.spring(response: 0.18, dampingFraction: 0.2)) { shake = 0 }
    }

    private var transferCard: some View {
        ZStack(alignment: .topLeading) {
            CardThumb().at(33, 33, 103, 66)
            Text("Checking Account").style(.body, .inkSoft).line(157, midY: 65)
            Text(isBuck ? "$71,537" : "$66,637").style(.bodyBold, .ink).line(157, midY: 132)
            Rectangle().fill(Color.hairline).at(33, 178, 684, 3)
            Circle().strokeBorder(Color(hex: 0xE0CFB4), lineWidth: u(3)).at(717, 145, 68, 68)
            Chevron(direction: .down, color: Color(hex: 0xD6C3A8), size: 28, line: 4).at(717, 146, 68, 68)
            if isBuck {
                RoundedRectangle(cornerRadius: u(7)).strokeBorder(LinearGradient.badgeLine, lineWidth: u(4)).at(34, 213, 101, 62)
                PiggyIcon(style: AnyShapeStyle(LinearGradient.badgeLine), width: 49).at(34, 213, 101, 62)
                Text("Family Savings").style(.body, .inkSoft).line(157, midY: 245)
                Text("$100,100").style(.bodyBold, .ink).line(157, midY: 311)
                CheckBadge(diameter: 53).at(58, 348, 53, 53)
                Text("Goal $100K").style(.body, Color(hex: 0x86509F)).line(157, midY: 375)
                ProgressLine(width: 732).at(0, 424, 817, 16)
            } else {
                ProfilePhoto(name: "avatarLorena", size: 84).at(43, 214, 84, 84)
                Text("Lorena").style(.body, .inkSoft).line(157, midY: 230)
                Text("Lorena Caminos").style(.body, .inkMuted).line(157, midY: 290)
            }
        }
        .frame(width: u(817), height: u(isBuck ? 475 : 340), alignment: .topLeading)
        .background(panel)
    }
}
