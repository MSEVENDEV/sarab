// SPDX-License-Identifier: GPL-2.0-or-later

import SwiftUI

/// The application's mark, as its icon draws it (`Mirage.icon`): a sun over
/// the horizon and its reflection breaking up below. `lit` is a system that
/// can run; unlit, the mark is grey.
struct StackMark: View {
    var lit: Bool
    var width: CGFloat = 150
    /// Red light for a guest that stopped unexpectedly.
    var fault = false

    var body: some View {
        let mirage = MirageGeometry.shared
        // The light reaches past the sun, and a canvas clips to its frame, so
        // the canvas has a margin that takes no room in the layout.
        let margin = width * 0.5
        Canvas { context, size in
            let scale = (size.width - margin * 2) / mirage.bounds.width
            let place = CGAffineTransform(translationX: margin, y: margin)
                .scaledBy(x: scale, y: scale)
                .translatedBy(x: -mirage.bounds.minX, y: -mirage.bounds.minY)
            let sun = Self.path([mirage.sun], place)
            let waves = Self.path(mirage.waves, place)
            if lit || fault {
                Self.drawLight(around: sun.boundingRect, color: fault ? .red : Self.light, in: &context)
            }
            Self.fill(sun, lit ? Self.litSun : Self.unlitSun, in: context)
            Self.fill(waves, lit ? Self.litWaves : Self.unlitWaves, in: context)
        }
        .frame(width: width + margin * 2, height: width * mirage.bounds.height / mirage.bounds.width + margin * 2)
        .padding(-margin)
        .accessibilityHidden(true)
    }

    private typealias Fill = (top: Color, bottom: Color)

    // The icon's sRGB colours, top to bottom.
    private static let litSun: Fill = (Color(hex: 0xFFE2A3), Color(hex: 0xFF7A59))
    private static let litWaves: Fill = (Color(hex: 0xFF7862), Color(hex: 0x7C5CF0))
    private static let unlitSun: Fill = (Color(hex: 0x8A8F98), Color(hex: 0x5E636C))
    private static let unlitWaves: Fill = (Color(hex: 0x5E636C), Color(hex: 0x40444C))
    private static let light = Color(hex: 0xFF8C60)

    private static func path(_ outlines: [[CGPoint]], _ transform: CGAffineTransform) -> Path {
        Path { path in
            for outline in outlines {
                path.addLines(outline)
                path.closeSubpath()
            }
        }
        .applying(transform)
    }

    private static func fill(_ path: Path, _ colours: Fill, in context: GraphicsContext) {
        let box = path.boundingRect
        context.fill(
            path,
            with: .linearGradient(
                Gradient(colors: [colours.top, colours.bottom]),
                startPoint: CGPoint(x: box.midX, y: box.minY), endPoint: CGPoint(x: box.midX, y: box.maxY)))
    }

    /// The icon's light: a circle around the sun, fading from its centre.
    private static func drawLight(around sun: CGRect, color: Color, in context: inout GraphicsContext) {
        let radius = sun.width * 0.85
        let centre = CGPoint(x: sun.midX, y: sun.midY)
        context.fill(
            Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)),
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: color.opacity(0.42), location: 0),
                    .init(color: color.opacity(0.14), location: 0.45),
                    .init(color: color.opacity(0), location: 1),
                ]),
                center: centre, startRadius: 0, endRadius: radius))
    }
}

/// The icon's shapes in its own 1024 pixels: a circle cut at the horizon, and
/// four waves under it, each shorter, thinner and pushed to a side.
private struct MirageGeometry: Sendable {
    static let shared = MirageGeometry()

    let sun: [CGPoint]
    let waves: [[CGPoint]]
    let bounds: CGRect

    private init() {
        sun = Self.sun()
        waves = [
            Self.wave(y: 612, thickness: 46, half: 262, height: 8, phase: 0.4, shift: 8),
            Self.wave(y: 688, thickness: 37, half: 206, height: 10, phase: 2.2, shift: -12),
            Self.wave(y: 755, thickness: 28, half: 142, height: 10, phase: 4.0, shift: 10),
            Self.wave(y: 811, thickness: 19, half: 78, height: 8, phase: 5.6, shift: -6),
        ]
        let points = sun + waves.flatMap { $0 }
        let xs = points.map(\.x), ys = points.map(\.y)
        bounds = CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
    }

    private static let middle = 512.0
    private static let wavelength = 310.0

    private static func sun() -> [CGPoint] {
        let centre = 486.0, radius = 290.0, horizon = 556.0
        let drop = horizon - centre
        let half = (radius * radius - drop * drop).squareRoot()
        let dip = atan2(drop, half)
        var points = (0...160).map { step in
            let angle = Double.pi - dip + (Double.pi + 2 * dip) * Double(step) / 160
            return CGPoint(x: middle + radius * cos(angle), y: centre + radius * sin(angle))
        }
        // The cut ripples, and is still at both ends.
        points += (1..<60).map { step in
            let x = half - 2 * half * Double(step) / 60
            let still = 1 - pow(abs(1 - 2 * Double(step) / 60), 4)
            return CGPoint(x: middle + x, y: horizon + 7 * sin(2 * Double.pi * x / wavelength + 1.2) * still)
        }
        return points
    }

    private static func wave(
        y: Double, thickness: Double, half: Double, height: Double, phase: Double, shift: Double
    ) -> [CGPoint] {
        let steps = 72
        let xs = (0...steps).map { -half * cos(Double.pi * Double($0) / Double(steps)) }
        func point(_ x: Double, _ side: Double) -> CGPoint {
            let reach = thickness / 2 * max(0, 1 - pow(abs(x / half), 5)).squareRoot()
            return CGPoint(
                x: middle + shift + x,
                y: y + height * sin(2 * Double.pi * x / wavelength + phase) + side * reach)
        }
        return xs.map { point($0, -1) } + xs.reversed().dropFirst().dropLast().map { point($0, 1) }
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
