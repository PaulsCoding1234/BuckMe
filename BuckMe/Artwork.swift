import SwiftUI

// MARK: - Brand marks (traced from the splash screenshot)

/// The speeding "b" logo.
struct LogoMark: Shape {
    static let aspect: CGFloat = 1194.0 / 1300.0

    static let source: Path = {
        var p = Path()
        func leftCap(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
            p.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: .degrees(90), endAngle: .degrees(270), clockwise: false)
        }
        func rightCap(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) {
            p.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: .degrees(90), endAngle: .degrees(-90), clockwise: true)
        }
        func to(_ x: CGFloat, _ y: CGFloat) { p.addLine(to: CGPoint(x: x, y: y)) }
        func curve(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat, _ x: CGFloat, _ y: CGFloat) {
            p.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: a, y: b), control2: CGPoint(x: c, y: d))
        }
        p.move(to: CGPoint(x: 172, y: 65))
        to(490, 65); curve(550, 65, 587, 108, 577, 165)
        to(530, 433)
        curve(625, 375, 730, 345, 845, 345)
        curve(1080, 345, 1258, 535, 1258, 775)
        curve(1258, 1100, 985, 1365, 675, 1365)
        to(288, 1365); leftCap(288, 1320, 45)
        to(375, 1275); curve(300, 1215, 248, 1130, 230, 1032)
        to(285, 1032); rightCap(285, 990.5, 41.5)
        to(107, 949); leftCap(107, 905.5, 43.5)
        to(185, 862); curve(215, 862, 235, 848, 239, 818)
        to(273, 618)
        to(390, 618); rightCap(390, 577.5, 40.5)
        to(197, 537); leftCap(197, 493, 44)
        to(260, 449); curve(290, 449, 309, 433, 313, 405)
        to(340, 237)
        to(372, 237); rightCap(372, 195.5, 41.5)
        to(172, 154); leftCap(172, 109.5, 44.5)
        p.closeSubpath()

        p.move(to: CGPoint(x: 1018, y: 742))
        curve(990, 640, 905, 570, 790, 570)
        curve(600, 570, 450, 725, 450, 905)
        curve(450, 1045, 550, 1142, 690, 1142)
        curve(830, 1142, 955, 1040, 1010, 912)
        to(1084, 912); rightCap(1084, 870.5, 41.5)
        to(922, 829); leftCap(922, 785.5, 43.5)
        p.closeSubpath()
        return p.applying(CGAffineTransform(translationX: -64, y: -65))
    }()

    func path(in rect: CGRect) -> Path {
        let s = min(rect.width / 1194, rect.height / 1300)
        return Self.source.applying(CGAffineTransform(scaleX: s, y: s)
            .concatenating(CGAffineTransform(translationX: rect.midX - 597 * s, y: rect.midY - 650 * s)))
    }
}

/// The rounded "buckme" wordmark.
struct Wordmark: View {
    var color: Color
    var width: CGFloat
    var weight: CGFloat = 42

    private static let strokes: Path = {
        var p = Path()
        func seg(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) {
            p.move(to: CGPoint(x: a, y: b)); p.addLine(to: CGPoint(x: c, y: d))
        }
        func arc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ from: Double, _ to: Double, _ cw: Bool) {
            let a = from * .pi / 180
            p.move(to: CGPoint(x: x + r * cos(a), y: y + r * sin(a)))
            p.addArc(center: CGPoint(x: x, y: y), radius: r, startAngle: .degrees(from), endAngle: .degrees(to), clockwise: cw)
        }
        seg(53, 48, 53, 172); arc(125, 172, 72, 0, 360, false)                     // b
        seg(261, 98, 261, 174); arc(330, 174, 69, 180, 0, true); seg(399, 98, 399, 247) // u
        arc(537, 173, 73, -45, 45, true)                                           // c
        seg(652, 62, 652, 248); seg(764, 102, 660, 216); seg(706, 166, 773, 249)    // k
        seg(836, 104, 836, 248); arc(908, 176, 72, 180, 360, false); seg(980, 176, 980, 248) // m
        arc(1052, 176, 72, 180, 360, false); seg(1124, 176, 1124, 248)
        seg(1198, 178, 1334, 178); arc(1262, 178, 72, 0, 66, true)                 // e
        return p.applying(CGAffineTransform(translationX: -32, y: -27))
    }()

    var body: some View {
        let s = width / 1323
        Self.strokes.applying(CGAffineTransform(scaleX: s, y: s))
            .stroke(color, style: StrokeStyle(lineWidth: weight * s, lineCap: .round, lineJoin: .round))
            .frame(width: width, height: 243 * s, alignment: .topLeading)
            .accessibilityLabel("buckme")
    }
}

/// Tilted grid of faint logos behind the splash, pages and cards.
struct LogoPattern: View {
    var color: Color
    var origin = CGPoint(x: 57, y: 107)

    var body: some View {
        Canvas { context, size in
            let glyph = LogoMark().path(in: CGRect(x: -u(20), y: -u(24), width: u(40), height: u(48)))
                .applying(CGAffineTransform(rotationAngle: -0.2))
            var all = Path()
            for row in -4...40 {
                for col in -12...20 {
                    let x = u(origin.x + CGFloat(col) * 79 + CGFloat(row) * 23)
                    let y = u(origin.y - CGFloat(col) * 21 + CGFloat(row) * 83)
                    guard x > -u(40), y > -u(40), x < size.width + u(40), y < size.height + u(40) else { continue }
                    all.addPath(glyph, transform: CGAffineTransform(translationX: x, y: y))
                }
            }
            context.fill(all, with: .color(color))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Pale pink page background.
struct PageBackground: View {
    var body: some View {
        ZStack {
            MeshGradient(width: 3, height: 3,
                         points: [[0, 0], [0.5, 0], [1, 0], [0, 0.5], [0.55, 0.45], [1, 0.5], [0, 1], [0.5, 1], [1, 1]],
                         colors: [Color(hex: 0xEEDDD2), Color(hex: 0xF0D8CF), Color(hex: 0xEFD9D2),
                                  Color(hex: 0xEFDBCF), Color(hex: 0xF1D4CA), Color(hex: 0xF1D7CD),
                                  Color(hex: 0xEEE0D0), Color(hex: 0xEFDDCF), Color(hex: 0xEFDFD0)])
            LogoPattern(color: Color(hex: 0xF5E6D6).opacity(0.32))
        }
        .ignoresSafeArea()
    }
}

// MARK: - Bank card

struct CardFinish {
    var light: Color, mid: Color, dark: Color, shade: Color
    static let silver = CardFinish(light: Color(hex: 0xBCA58C), mid: Color(hex: 0x85715F), dark: Color(hex: 0x5B4B3E), shade: Color(hex: 0x382B26))
    static let gold = CardFinish(light: Color(hex: 0xF0CE82), mid: Color(hex: 0xC4953F), dark: Color(hex: 0x8D6424), shade: Color(hex: 0x4A3012))
    static let black = CardFinish(light: Color(hex: 0x6B605C), mid: Color(hex: 0x3A3233), dark: Color(hex: 0x1F191B), shade: Color(hex: 0x120D0F))
}

/// The metallic card artwork, laid out at 794 x 412 units and scaled to `width`.
struct CardArt: View {
    var finish: CardFinish = .silver
    var width: CGFloat = 794
    /// Thumbnails leave out the wordmark and the dark fade behind the pill.
    var isThumbnail = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            LinearGradient(stops: [.init(color: finish.light.mix(with: finish.mid, by: 0.15), location: 0),
                                   .init(color: finish.mid.mix(with: finish.light, by: 0.3), location: 0.42),
                                   .init(color: finish.mid, location: 0.75),
                                   .init(color: finish.mid.mix(with: finish.dark, by: 0.4), location: 1)],
                           startPoint: UnitPoint(x: 0, y: 0.35), endPoint: UnitPoint(x: 1, y: 0.55))
            LogoPattern(color: finish.light.opacity(0.2), origin: CGPoint(x: 20, y: 78))
            Color.clear.overlay(alignment: .topLeading) { bigLogo }
            if isThumbnail {
                LinearGradient(colors: [finish.shade.opacity(0), finish.shade.opacity(0.5)], startPoint: .center, endPoint: .bottomTrailing)
            } else {
                LinearGradient(stops: [.init(color: finish.shade.opacity(0), location: 0.46),
                                       .init(color: finish.shade.opacity(0.60), location: 0.68),
                                       .init(color: finish.shade.opacity(0.94), location: 0.84),
                                       .init(color: finish.shade, location: 1)],
                               startPoint: .top, endPoint: .bottom)
            }
            if !isThumbnail {
                Wordmark(color: Color(hex: 0xEBD9BE).opacity(0.92), width: u(212), weight: 34)
                    .offset(x: u(30), y: u(49))
            }
        }
        .frame(width: u(794), height: u(412), alignment: .topLeading)
        .clipped()
        .scaleEffect(width / 794, anchor: .topLeading)
        .frame(width: u(width), height: u(412 * width / 794), alignment: .topLeading)
        .clipped()
    }

    /// Oversized tilted logo with a diagonal metallic highlight.
    private var bigLogo: some View {
        LogoMark()
            .fill(LinearGradient(stops: [.init(color: finish.dark, location: 0.10),
                                         .init(color: finish.dark.mix(with: finish.mid, by: 0.5), location: 0.28),
                                         .init(color: finish.light, location: 0.45),
                                         .init(color: finish.light.mix(with: finish.mid, by: 0.55), location: 0.60),
                                         .init(color: finish.dark, location: 0.78),
                                         .init(color: finish.dark.mix(with: finish.mid, by: 0.75), location: 1)],
                                 startPoint: UnitPoint(x: 0.019, y: 0.622), endPoint: UnitPoint(x: 0.981, y: 0.378)))
            .rotationEffect(.degrees(-14.5))
            .at(13, -41, 501, 546)
    }
}

/// Small card picture used on the Perks and Amount rows.
struct CardThumb: View {
    var finish: CardFinish = .silver
    var body: some View {
        CardArt(finish: finish, width: 136, isThumbnail: true)
            .offset(x: -u(17), y: -u(4))
            .frame(width: u(103), height: u(66), alignment: .topLeading)
            .clipShape(RoundedRectangle(cornerRadius: u(9)))
            .accessibilityHidden(true)
    }
}

// MARK: - Icons

/// Draws a path authored in a fixed coordinate box, scaled to the given frame.
private struct Glyph: View {
    var box: CGSize
    var line: CGFloat
    var style: AnyShapeStyle
    var build: (inout Path) -> Void

    var body: some View {
        GeometryReader { geo in
            let s = geo.size.width / box.width
            var p = Path()
            let _ = build(&p)
            p.applying(CGAffineTransform(scaleX: s, y: s))
                .stroke(style, style: StrokeStyle(lineWidth: line * s, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

private func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

struct PiggyIcon: View {
    var style: AnyShapeStyle
    var width: CGFloat = 51
    var body: some View {
        Glyph(box: CGSize(width: 480, height: 360), line: 42, style: style) { p in
            p.move(to: pt(120, 60)); p.addLine(to: pt(300, 60))
            p.addQuadCurve(to: pt(358, 22), control: pt(335, 52))
            p.addQuadCurve(to: pt(400, 95), control: pt(368, 72))
            p.addLine(to: pt(448, 122))
            p.addQuadCurve(to: pt(452, 190), control: pt(466, 150))
            p.addLine(to: pt(412, 228))
            p.addLine(to: pt(382, 318))
            p.addQuadCurve(to: pt(318, 332), control: pt(372, 338))
            p.addLine(to: pt(288, 296)); p.addLine(to: pt(142, 296))
            p.addLine(to: pt(118, 334))
            p.addQuadCurve(to: pt(66, 318), control: pt(74, 338))
            p.addQuadCurve(to: pt(22, 140), control: pt(24, 230))
            p.addQuadCurve(to: pt(120, 60), control: pt(28, 62))
            p.closeSubpath()
            p.move(to: pt(148, 138)); p.addLine(to: pt(222, 138))
            p.move(to: pt(322, 142)); p.addLine(to: pt(324, 144))
        }
        .frame(width: u(width), height: u(width * 0.75))
    }
}

struct CardIcon: View {
    var color: Color
    var body: some View {
        Glyph(box: CGSize(width: 112, height: 80), line: 9, style: AnyShapeStyle(color)) { p in
            p.addRoundedRect(in: CGRect(x: 5, y: 5, width: 102, height: 70), cornerSize: CGSize(width: 13, height: 13))
            p.move(to: pt(25, 39)); p.addLine(to: pt(89, 39))
            p.move(to: pt(25, 56)); p.addLine(to: pt(40, 56))
        }
        .frame(width: u(56), height: u(40))
    }
}

struct CashIcon: View {
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: u(4)).strokeBorder(Color.inkSoft, lineWidth: u(5))
            Text("$").font(.system(size: u(28), weight: .heavy)).foregroundStyle(Color.inkSoft)
        }
        .frame(width: u(54), height: u(39))
        .accessibilityHidden(true)
    }
}

struct ATMIcon: View {
    var body: some View {
        ZStack {
            Glyph(box: CGSize(width: 500, height: 610), line: 13, style: AnyShapeStyle(Color(hex: 0x8D57A6))) { p in
                p.move(to: pt(205, 452)); p.addLines([pt(205, 452), pt(10, 452), pt(10, 10), pt(332, 10), pt(332, 172)])
                p.move(to: pt(90, 66)); p.addLine(to: pt(90, 402))
                p.addEllipse(in: CGRect(x: 191, y: 67, width: 86, height: 86))
            }
            Glyph(box: CGSize(width: 500, height: 610), line: 13, style: AnyShapeStyle(Color.inkSoft)) { p in
                p.move(to: pt(328, 424)); p.addLine(to: pt(336, 236))
                p.addQuadCurve(to: pt(352, 230), control: pt(338, 218))
                p.addLine(to: pt(478, 322))
                p.addQuadCurve(to: pt(488, 346), control: pt(492, 332))
                p.addLine(to: pt(460, 512)); p.addLine(to: pt(470, 562))
                p.addQuadCurve(to: pt(440, 594), control: pt(470, 594))
                p.addLine(to: pt(335, 594))
                p.addQuadCurve(to: pt(280, 552), control: pt(295, 590))
                p.addLine(to: pt(192, 330))
                p.addQuadCurve(to: pt(222, 288), control: pt(184, 292))
                p.addQuadCurve(to: pt(282, 330), control: pt(262, 288))
                p.closeSubpath()
            }
        }
        .frame(width: u(133), height: u(162))
    }
}

struct Chevron: View {
    enum Direction { case back, forward, down }
    var direction: Direction = .forward
    var color: Color = Color(hex: 0x74469C)
    var size: CGFloat = 46
    var line: CGFloat = 4.5
    var body: some View {
        Path { p in
            p.move(to: .zero)
            p.addLine(to: pt(u(size * 0.56), u(size / 2)))
            p.addLine(to: pt(0, u(size)))
        }
        .stroke(color, style: StrokeStyle(lineWidth: u(line), lineCap: .round, lineJoin: .round))
        .frame(width: u(size * 0.56), height: u(size))
        .rotationEffect(.degrees(direction == .back ? 180 : direction == .down ? 90 : 0))
        .accessibilityHidden(true)
    }
}

struct LockIcon: View {
    var style: AnyShapeStyle
    var width: CGFloat = 28
    var line: CGFloat = 8
    var body: some View {
        Glyph(box: CGSize(width: 90, height: 118), line: line, style: style) { p in
            p.addRoundedRect(in: CGRect(x: 5, y: 48, width: 80, height: 65), cornerSize: CGSize(width: 5, height: 5))
            p.move(to: pt(22, 48)); p.addLine(to: pt(22, 28))
            p.addArc(center: pt(45, 28), radius: 23, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            p.addLine(to: pt(68, 48))
        }
        .frame(width: u(width), height: u(width * 118 / 90))
    }
}

struct CheckBadge: View {
    var diameter: CGFloat = 65
    var body: some View {
        ZStack {
            Circle().fill(LinearGradient.badge)
            Glyph(box: CGSize(width: 100, height: 100), line: 9, style: AnyShapeStyle(Color(hex: 0xFBE3DC))) { p in
                p.addLines([pt(26, 54), pt(42, 69), pt(74, 34)])
            }
        }
        .frame(width: u(diameter), height: u(diameter))
        .accessibilityLabel("Reached")
    }
}

struct LockBadge: View {
    var body: some View {
        ZStack {
            Circle().strokeBorder(LinearGradient.badgeLine, lineWidth: u(4))
            LockIcon(style: AnyShapeStyle(LinearGradient.badgeLine), line: 11).offset(y: -u(1))
        }
        .frame(width: u(66), height: u(66))
        .accessibilityLabel("Locked")
    }
}

struct TollBadge: View {
    var body: some View {
        Canvas { context, size in
            var c = context
            c.fill(Path(ellipseIn: CGRect(origin: .zero, size: size)), with: .color(Color(hex: 0xDDBCC3)))
            c.scaleBy(x: size.width / 100, y: size.height / 100)
            let ink = GraphicsContext.Shading.color(Color(hex: 0x6F39A2))
            var handle = Path()
            handle.addArc(center: pt(50, 33), radius: 9, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
            c.stroke(handle, with: ink, lineWidth: 5)
            var flap = Path()
            flap.move(to: pt(31, 44))
            flap.addQuadCurve(to: pt(69, 44), control: pt(50, 20))
            flap.addLine(to: pt(58, 53)); flap.addLine(to: pt(42, 53))
            flap.closeSubpath()
            c.fill(flap, with: ink)
            var pouch = Path()
            pouch.addLines([pt(25, 73), pt(28, 49), pt(38, 57), pt(44, 57), pt(50, 63), pt(56, 57), pt(62, 57), pt(72, 49), pt(75, 73)])
            pouch.closeSubpath()
            c.fill(pouch, with: ink)
        }
        .frame(width: u(68), height: u(68))
        .accessibilityHidden(true)
    }
}

/// Colourful flower next to "Suggested".
struct SuggestedIcon: View {
    var body: some View {
        ZStack {
            Circle().fill(AngularGradient(colors: [Color(hex: 0xD84B66), Color(hex: 0xE5709F), Color(hex: 0xE58BC6),
                                                   Color(hex: 0xC59ADB), Color(hex: 0x8AA5D0), Color(hex: 0x4F8F90),
                                                   Color(hex: 0x71807E), Color(hex: 0xD84B66)], center: .center))
            ForEach(0..<6) { i in
                Ellipse().fill(Color(hex: 0xFCEBEA))
                    .frame(width: u(7.5), height: u(18))
                    .offset(y: -u(12.5))
                    .rotationEffect(.degrees(Double(i) * 60))
            }
        }
        .frame(width: u(56), height: u(56))
        .accessibilityHidden(true)
    }
}
