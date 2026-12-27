import SwiftUI

/// The Buck Me mascot. Drawn in an 866 x 866 box taken from the home screenshot.
struct Mascot: View {
    enum Scene { case coinStack, coinRain }
    var scene: Scene
    var paused = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: paused || reduceMotion)) { timeline in
            Canvas { context, size in
                let t = (paused || reduceMotion) ? 0 : timeline.date.timeIntervalSinceReferenceDate
                var c = context
                c.scaleBy(x: size.width / 866, y: size.width / 866)
                // Any extra height goes above the mascot, giving coins room to fall.
                c.translateBy(x: 0, y: (size.height / size.width - 1) * 866)
                switch scene {
                case .coinStack: drawStackScene(c, t)
                case .coinRain: drawRainScene(c, t)
                }
            }
        }
        .accessibilityLabel("Buck, the Buck Me mascot, with a pile of coins")
    }

    // MARK: Scenes

    private func drawStackScene(_ c: GraphicsContext, _ t: Double) {
        // Alternates between the two poses in the screenshots: eyes open, then happy with sparkles.
        let phase = t.truncatingRemainder(dividingBy: 6)
        let happy = phase > 3.6
        let bob = sin(t * 2.1) * 4
        shadow(c)
        character(c, bob: bob, happy: happy, blink: phase > 1.7 && phase < 1.82)
        if happy {
            let pop = min(1, (phase - 3.6) / 0.25)
            sparkle(c, x: 686, y: 220, w: 50 * pop, h: 57 * pop, angle: 0)
            sparkle(c, x: 582, y: 160, w: 40 * pop, h: 42 * pop, angle: 0.45 + sin(t * 3) * 0.12)
        }
        let jitter: [Double] = [0, 3, -3, 2, 0, -5, -8, -14]
        for (i, dx) in jitter.enumerated() {
            coin(c, x: 692 + dx, y: 752 - Double(i) * 25, tilt: 0)
        }
        coin(c, x: 640, y: 585, tilt: -0.9, rx: 48, ry: 20)
        coin(c, x: 706, y: 552, tilt: happy ? 0.02 : -0.36, rx: 72, ry: 29)
        coin(c, x: 584, y: 766, tilt: -0.04, rx: 72, ry: 30)
    }

    private func drawRainScene(_ c: GraphicsContext, _ t: Double) {
        shadow(c)
        character(c, bob: sin(t * 2.6) * 5, happy: false, blink: t.truncatingRemainder(dividingBy: 4) > 3.88)
        coin(c, x: 578, y: 690, tilt: -0.04, rx: 64, ry: 28)
        coin(c, x: 688, y: 758, tilt: 0, rx: 68, ry: 29)
        coin(c, x: 688, y: 722, tilt: 0, rx: 68, ry: 29)
        for i in 0..<2 {
            let p = (t / 1.9 + Double(i) * 0.5 + 0.12).truncatingRemainder(dividingBy: 1)
            let y = -260 + p * 960
            var falling = c
            falling.opacity = min(1, p * 2.4) * (p > 0.93 ? (1 - p) / 0.07 : 1)
            coin(falling, x: 690 + p * p * 42, y: y, tilt: 1.12 + p * 0.5, rx: 60, ry: 28, thickness: 12)
        }
    }

    // MARK: Pieces

    private static let front: Path = {
        var stem = Path()
        stem.addRoundedRect(in: CGRect(x: 145, y: 82, width: 117, height: 400), cornerSize: CGSize(width: 52, height: 52))
        var belly = Path()
        belly.move(to: CGPoint(x: 145, y: 420))
        belly.addCurve(to: CGPoint(x: 415, y: 732), control1: CGPoint(x: 145, y: 610), control2: CGPoint(x: 262, y: 732))
        belly.addLine(to: CGPoint(x: 415, y: 420))
        belly.closeSubpath()
        let ball = Path(ellipseIn: CGRect(x: 160, y: 212, width: 508, height: 520))
        return stem.union(belly).union(ball)
    }()

    private static let side: Path = {
        var p = front
        for dx in stride(from: -8.0, through: -67.0, by: -6) {
            p = p.union(front.offsetBy(dx: dx, dy: 0))
        }
        return p.union(front.offsetBy(dx: -67, dy: 0))
    }()

    private func shadow(_ c: GraphicsContext) {
        c.fill(Path(ellipseIn: CGRect(x: 155, y: 710, width: 360, height: 56)), with: .color(Color(hex: 0xCDB6A2)))
    }

    private func character(_ context: GraphicsContext, bob: Double, happy: Bool, blink: Bool) {
        var c = context
        // Squash slightly from the feet so it stays planted on its shadow.
        c.translateBy(x: 350, y: 735)
        c.scaleBy(x: 1 - bob / 900, y: 1 + bob / 450)
        c.translateBy(x: -350, y: -735)
        let pink = Color(hex: 0xE0AAC6)
        c.fill(Self.side, with: .color(Color(hex: 0x713597)))
        c.fill(Self.front, with: .color(pink))

        let ink = GraphicsContext.Shading.color(Color(hex: 0x75496F))
        let pen = StrokeStyle(lineWidth: 13, lineCap: .round)
        if happy {
            var eyes = Path()
            eyes.move(to: CGPoint(x: 273, y: 447))
            eyes.addQuadCurve(to: CGPoint(x: 401, y: 459), control: CGPoint(x: 335, y: 392))
            eyes.move(to: CGPoint(x: 453, y: 461))
            eyes.addQuadCurve(to: CGPoint(x: 583, y: 447), control: CGPoint(x: 518, y: 392))
            c.stroke(eyes, with: ink, style: pen)
        } else {
            for (x, cheek) in [(337.0, 300.0), (513.0, 550.0)] {
                let open: Double = blink ? 0.12 : 1
                var eye = c
                eye.translateBy(x: x, y: 442); eye.scaleBy(x: 1, y: open); eye.translateBy(x: -x, y: -442)
                eye.fill(Path(ellipseIn: CGRect(x: x - 65, y: 377, width: 130, height: 130)), with: .color(Color(hex: 0xF7EACF)))
                eye.fill(Path(ellipseIn: CGRect(x: x - 20, y: 423, width: 40, height: 40)), with: .color(Color(hex: 0x694066)))
                // The cheek covers the bottom of the eye only, never the edge of the body.
                var lid = c
                lid.clip(to: Path(CGRect(x: x - 68, y: 440, width: 136, height: 72)))
                lid.fill(Path(ellipseIn: CGRect(x: cheek - 130, y: 470, width: 260, height: 150)), with: .color(pink))
            }
        }
        var smile = Path()
        let dy: Double = happy ? -14 : 0
        smile.move(to: CGPoint(x: 314, y: 511 + dy))
        smile.addCurve(to: CGPoint(x: 532, y: 516 + dy),
                       control1: CGPoint(x: 366, y: 598 + dy), control2: CGPoint(x: 476, y: 600 + dy))
        c.stroke(smile, with: ink, style: pen)
    }

    private func sparkle(_ context: GraphicsContext, x: Double, y: Double, w: Double, h: Double, angle: Double) {
        var c = context
        c.translateBy(x: x, y: y)
        c.rotate(by: .radians(angle))
        var p = Path()
        p.move(to: CGPoint(x: 0, y: -h))
        p.addQuadCurve(to: CGPoint(x: w, y: 0), control: CGPoint(x: w * 0.14, y: -h * 0.14))
        p.addQuadCurve(to: CGPoint(x: 0, y: h), control: CGPoint(x: w * 0.14, y: h * 0.14))
        p.addQuadCurve(to: CGPoint(x: -w, y: 0), control: CGPoint(x: -w * 0.14, y: h * 0.14))
        p.addQuadCurve(to: CGPoint(x: 0, y: -h), control: CGPoint(x: -w * 0.14, y: -h * 0.14))
        c.fill(p, with: .color(Color(hex: 0x6E4A72)))
    }

    private func coin(_ context: GraphicsContext, x: Double, y: Double, tilt: Double,
                      rx: Double = 66, ry: Double = 26, thickness: Double = 24) {
        var c = context
        c.translateBy(x: x, y: y)
        c.rotate(by: .radians(tilt))
        let top = CGRect(x: -rx, y: -ry, width: rx * 2, height: ry * 2)
        var edge = Path(ellipseIn: top.offsetBy(dx: 0, dy: thickness))
        edge.addRect(CGRect(x: -rx, y: 0, width: rx * 2, height: thickness))
        c.fill(edge, with: .linearGradient(Gradient(colors: [Color(hex: 0xF3A93A), Color(hex: 0xDE8A2C), Color(hex: 0xF0A438)]),
                                           startPoint: CGPoint(x: -rx, y: 0), endPoint: CGPoint(x: rx, y: 0)))
        c.fill(Path(ellipseIn: top), with: .color(Color(hex: 0xFCC44B)))
        c.stroke(Path(ellipseIn: top.insetBy(dx: rx * 0.16, dy: ry * 0.18)), with: .color(Color(hex: 0xF0AC3B)), lineWidth: 4)
        c.stroke(Path(ellipseIn: top.insetBy(dx: rx * 0.72, dy: ry * 0.66)), with: .color(Color(hex: 0xE59A33)), lineWidth: 6)
    }
}
