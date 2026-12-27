import SwiftUI
import UIKit

// MARK: - Selection outline

extension EnvironmentValues {
    /// True inside the currently selected item, which swaps its thin border for the outline.
    @Entry var isItemSelected = false
}

/// The dark outline that marks the selected item, as in the screenshots.
struct SelectionOutline: ViewModifier {
    var isOn: Bool
    var radius: CGFloat
    var fill: Color

    func body(content: Content) -> some View {
        content.background {
            if isOn {
                RoundedRectangle(cornerRadius: u(radius + 7), style: .continuous)
                    .fill(fill)
                    .strokeBorder(Color.focusLine, lineWidth: u(5.5))
                    .padding(-u(9))
            }
        }
    }
}

/// A tappable item that takes the selection outline when pressed.
struct Selectable<ID: Hashable, Label: View>: View {
    let id: ID
    @Binding var selection: ID
    var radius: CGFloat = 16
    var gap: Color = .cream
    var action: () -> Void
    @ViewBuilder var label: Label

    var body: some View {
        Button {
            selection = id
            UISelectionFeedbackGenerator().selectionChanged()
            action()
        } label: {
            label
                .environment(\.isItemSelected, selection == id)
                .contentShape(Rectangle())
                .modifier(SelectionOutline(isOn: selection == id, radius: radius, fill: gap))
        }
        .buttonStyle(PressStyle())
    }
}

struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Headers

struct HeaderBar<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ZStack(alignment: .topLeading) { content }
            .frame(width: u(900), height: u(130), alignment: .topLeading)
            .background(alignment: .bottom) {
                LinearGradient(colors: [Color(hex: 0xF2E6CA), Color(hex: 0xF0E3C8)], startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea(edges: .top)
            }
            .overlay(alignment: .bottom) { Rectangle().fill(Color(hex: 0xE6D1BB)).frame(height: u(3)) }
            .zIndex(1)
    }
}

struct TitleHeader: View {
    var title: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        HeaderBar {
            Text(title).style(.title, .purple)
                .accessibilityAddTraits(.isHeader)
                .at(0, 26, 870, 80)
            Button { dismiss() } label: {
                Chevron(direction: .back, color: .purple).at(44, 42, 26, 46)
                    .frame(width: u(130), height: u(130), alignment: .topLeading)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel("Back")
        }
    }
}

struct HomeHeader: View {
    var body: some View {
        HeaderBar {
            LogoMark().fill(Color.purple).at(33, 31, 60, 68)
                .accessibilityLabel("Buck Me")
            avatar("avatarJason", 82).at(716, 24, 82, 82)
            avatar("avatarLucia", 78)
                .background { Circle().fill(Color(hex: 0xF5DDCB)).padding(-u(4)) }
                .at(783, 26, 78, 78)
        }
    }
    private func avatar(_ name: String, _ size: CGFloat) -> some View {
        Image(name).resizable().interpolation(.high).frame(width: u(size), height: u(size)).clipShape(Circle())
            .accessibilityHidden(true)
    }
}

// MARK: - Bottom sheet

struct SheetPanel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(spacing: u(32)) {
            Capsule().fill(Color(hex: 0xDBC4AC)).frame(width: u(308), height: u(8))
                .padding(.bottom, u(8))
            content
        }
        .padding(.top, u(24))
        .padding(.bottom, u(24))
        .frame(width: u(900))
        .background {
            UnevenRoundedRectangle(topLeadingRadius: u(42), topTrailingRadius: u(42), style: .continuous)
                .fill(LinearGradient(colors: [Color(hex: 0xF4E8CD), Color(hex: 0xF9EED5)], startPoint: .top, endPoint: .bottom))
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

struct ActionLabel: View {
    enum Kind { case primary, secondary, locked }
    var title: String
    var kind: Kind = .secondary
    @Environment(\.isItemSelected) private var isSelected

    var body: some View {
        HStack(spacing: u(22)) {
            if kind == .locked { LockIcon(style: AnyShapeStyle(Color.inkMuted), width: 34, line: 12) }
            Text(title).style(.bodyBold, kind == .primary ? Color(hex: 0xFBE6DE) : kind == .locked ? .inkMuted : .ink)
        }
        .frame(width: u(800), height: u(106))
        .background {
            let shape = RoundedRectangle(cornerRadius: u(20), style: .continuous)
            if kind == .primary {
                shape.fill(Color.purpleButton)
            } else {
                shape.fill(Color(hex: 0xF5E9CE)).strokeBorder(Color(hex: 0xEADBC0), lineWidth: isSelected ? 0 : u(3))
            }
        }
    }
}

// MARK: - Rows and pills

struct PillRow<Icon: View>: View {
    var title: String
    var text: Color = .inkSoft
    var line: Color = .pillLine
    @ViewBuilder var icon: Icon

    var body: some View {
        ZStack(alignment: .topLeading) {
            Capsule().strokeBorder(line, lineWidth: u(3.5)).at(0, 0, 732, 83)
            icon.at(32, 0, 56, 83)
            Text(title).style(.body, text).line(106, midY: 41)
        }
        .frame(width: u(732), height: u(83), alignment: .topLeading)
    }
}

struct RowPanel<Content: View>: View {
    var height: CGFloat
    var radius: CGFloat = 16
    @ViewBuilder var content: Content
    @Environment(\.isItemSelected) private var isSelected
    var body: some View {
        ZStack(alignment: .topLeading) { content }
            .frame(width: u(798), height: u(height), alignment: .topLeading)
            .background {
                RoundedRectangle(cornerRadius: u(radius), style: .continuous)
                    .fill(Color.cream)
                    .strokeBorder(Color(hex: 0xEBD5BE), lineWidth: isSelected ? 0 : u(2.5))
            }
    }
}

struct LinkRow: View {
    var title: String
    var lines: CGFloat = 1
    var body: some View {
        RowPanel(height: lines == 1 ? 102 : 127) {
            Text(title).style(.body, .inkSoft)
                .lineSpacing(u(4.5))
                .at(36, 0, 660, lines == 1 ? 102 : 127, .leading)
                .accessibilityLabel(title.replacingOccurrences(of: "\n", with: " "))
            Chevron().at(729, 0, 26, lines == 1 ? 102 : 127)
        }
    }
}

struct ProgressLine: View {
    var width: CGFloat
    var body: some View {
        Capsule().fill(Color.purple).frame(width: u(width), height: u(16))
            .accessibilityLabel("Goal progress").accessibilityValue("100 percent")
    }
}

struct ProfilePhoto: View {
    var name: String
    var size: CGFloat
    var body: some View {
        Image(name).resizable().interpolation(.high)
            .frame(width: u(size), height: u(size)).clipShape(Circle())
            .accessibilityHidden(true)
    }
}

// MARK: - Scroll view with the app's own scroll bar

struct ScrollPage<Content: View>: View {
    /// Fixed thumb length for long lists; nil sizes it to the content.
    var thumbLength: CGFloat?
    /// Reports the design-unit position the selection should follow while the user scrolls.
    var onScroll: (CGFloat) -> Void = { _ in }
    @ViewBuilder var content: Content

    private struct Metrics: Equatable { var offset: CGFloat = 0, content: CGFloat = 1, viewport: CGFloat = 1 }
    @State private var metrics = Metrics()
    @State private var userScrolling = false

    var body: some View {
        ScrollView {
            content.frame(width: u(900))
        }
        .scrollIndicators(.hidden)
        .onScrollPhaseChange { _, phase in userScrolling = phase == .interacting || phase == .decelerating }
        .onScrollGeometryChange(for: Metrics.self) { g in
            Metrics(offset: g.contentOffset.y + g.contentInsets.top,
                    content: g.contentSize.height + g.contentInsets.top + g.contentInsets.bottom,
                    viewport: g.containerSize.height)
        } action: { _, new in
            metrics = new
            guard userScrolling, new.content > new.viewport else { return }
            let progress = min(1, max(0, new.offset / (new.content - new.viewport)))
            onScroll((new.offset + progress * new.viewport) / Design.scale)
        }
        .overlay(alignment: .topTrailing) { scrollBar }
    }

    @ViewBuilder private var scrollBar: some View {
        if metrics.content > metrics.viewport + 1 {
            GeometryReader { geo in
                let track = geo.size.height - u(57) - u(44)
                let length = thumbLength.map { u($0) } ?? track * metrics.viewport / metrics.content
                let progress = min(1, max(0, metrics.offset / (metrics.content - metrics.viewport)))
                Capsule().fill(Color.scrollThumb)
                    .frame(width: u(11), height: length)
                    .offset(x: u(875), y: u(57) + (track - length) * progress)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

// MARK: - Swipe back with the custom header

extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }
    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
