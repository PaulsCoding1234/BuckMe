import SwiftUI

/// Full-screen text page with a single "Got It" button.
struct MessageView: View {
    var message: Message
    @Binding var path: [Route]
    @State private var selection = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(message.title).style(.bodyBold, .ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, u(38))
                .padding(.bottom, u(83))
            VStack(alignment: .leading, spacing: u(66)) {
                ForEach(message.paragraphs, id: \.self) { paragraph in
                    Text(paragraph).style(.body, .inkSoft)
                        .lineSpacing(u(5))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 0)
            Selectable(id: 0, selection: $selection, radius: 20, gap: Color(hex: 0xF3D9CF)) {
                // Confirming a payment returns to the main menu; answers go back one step.
                if message == .paid { path.removeAll() } else { path.removeLast() }
            } label: {
                ActionLabel(title: "Got It", kind: .primary)
            }
            .offset(x: u(6))
            .padding(.bottom, u(24))
        }
        .frame(width: u(812), alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(LinearGradient(colors: [Color(hex: 0xF2E6CB), Color(hex: 0xF5E9D0)], startPoint: .top, endPoint: .bottom).ignoresSafeArea())
    }
}

/// Not in the screenshots: built from the description, using the same cards and rows.
struct PerksView: View {
    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Perks")
            ScrollPage {
                VStack(spacing: u(36)) {
                    heading("Your Card")
                    card(.silver, "BuckMe", unlocked: true)
                    heading("Upgrades")
                    card(.gold, "BuckMe Gold", unlocked: false)
                    card(.black, "BuckMe Black", unlocked: false)
                    heading("Partner Discounts")
                    perk("RydeMe rides")
                    perk("Garage purchases")
                    heading("Account Bonuses")
                    perk("Higher account limits")
                    perk("Interest bonuses")
                }
                .padding(.top, u(56))
                .padding(.bottom, u(45))
            }
        }
        .background(PageBackground())
    }

    private func heading(_ title: String) -> some View {
        Text(title).style(.body, .inkSoft).frame(width: u(812), height: u(44), alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private func card(_ finish: CardFinish, _ title: String, unlocked: Bool) -> some View {
        ZStack(alignment: .topLeading) {
            CardArt(finish: finish)
            PillRow(title: title, text: Color(hex: 0xEFDFC4), line: Color(hex: 0xEFDFC4).opacity(0.45)) {
                if unlocked { CardIcon(color: Color(hex: 0xF0E0C5)) }
                else { LockIcon(style: AnyShapeStyle(Color(hex: 0xF0E0C5)), width: 34, line: 12) }
            }
            .offset(x: u(31), y: u(299))
        }
        .frame(width: u(794), height: u(412), alignment: .topLeading)
        .clipShape(RoundedRectangle(cornerRadius: u(42), style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityValue(unlocked ? "Unlocked" : "Locked")
    }

    private func perk(_ title: String) -> some View {
        RowPanel(height: 102) {
            Text(title).style(.body, .inkSoft).line(36, midY: 51)
            LockIcon(style: AnyShapeStyle(LinearGradient.badgeLine), width: 34, line: 11).at(720, 0, 40, 102)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue("Locked")
    }
}

/// Not in the screenshots: a short looping animation standing in for the video.
struct VideoView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var selection = 0
    @State private var playing = true
    @State private var elapsed: Double = 0
    private let length: Double = 12
    private let captions = ["Meet Family Savings.", "Buck Yourself to lock money away.", "Reach goals. Unlock upgrades."]

    var body: some View {
        VStack(spacing: 0) {
            TitleHeader(title: "Family Savings Video")
            Button { playing.toggle() } label: { player }
                .buttonStyle(.plain)
                .accessibilityLabel(playing ? "Pause video" : "Play video")
                .padding(.top, u(56))
            Spacer(minLength: 0)
            SheetPanel {
                Selectable(id: 0, selection: $selection, radius: 20, gap: Color(hex: 0xF3D9CF)) { dismiss() } label: {
                    ActionLabel(title: "Got It", kind: .primary)
                }
            }
        }
        .background(PageBackground())
        .task(id: playing) {
            while playing, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                elapsed = (elapsed + 0.05).truncatingRemainder(dividingBy: length)
            }
        }
    }

    private var player: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: 0x6C259E), Color(hex: 0x8D3BB4)], startPoint: .top, endPoint: .bottom)
            LogoPattern(color: Color(hex: 0xB464C8).opacity(0.22))
            Ellipse().fill(Color.panelPink).frame(width: u(520), height: u(520)).offset(y: -u(60))
            Mascot(scene: elapsed < length / 2 ? .coinRain : .coinStack, paused: !playing)
                .frame(width: u(380), height: u(380)).offset(y: -u(70))
            Text(captions[min(captions.count - 1, Int(elapsed / length * Double(captions.count)))])
                .style(.bodyBold, .creamText).offset(y: u(270))
            Capsule().fill(Color.creamText.opacity(0.3)).frame(width: u(700), height: u(8))
                .overlay(alignment: .leading) { Capsule().fill(Color.creamText).frame(width: u(700) * elapsed / length) }
                .offset(y: u(345))
            if !playing {
                Circle().fill(Color.black.opacity(0.45)).frame(width: u(150), height: u(150))
                Image(systemName: "play.fill").font(.system(size: u(62))).foregroundStyle(Color.creamText).offset(x: u(5))
            }
        }
        .frame(width: u(798), height: u(780))
        .clipShape(RoundedRectangle(cornerRadius: u(42), style: .continuous))
        .contentShape(Rectangle())
    }
}
