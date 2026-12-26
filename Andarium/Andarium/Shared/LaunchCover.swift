// SPDX-License-Identifier: GPL-2.0-or-later

import SwiftUI

/// What a launch that goes straight to Android shows until the boot screen
/// takes over (`AppModel.openingAndroid`): the application's name on the black
/// that iOS's own launch screen and the boot screen have, so that Home is
/// never seen on the way.
struct LaunchCover: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var shown = false

    /// The name in Arabic: a mirage.
    private static let mark = "\u{0633}\u{0631}\u{0627}\u{0628}"

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            Text(verbatim: Self.mark)
                .font(.system(size: 76, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.94, green: 1, blue: 0.98), Color(red: 0.18, green: 0.65, blue: 0.64)],
                        startPoint: .top, endPoint: .bottom)
                )
                .opacity(shown ? 1 : 0)
                .blur(radius: shown || reduceMotion ? 0 : 14)
        }
        .statusBarHidden(true)
        .environment(\.colorScheme, .dark)
        .accessibilityHidden(true)
        .onAppear {
            withAnimation(.easeOut(duration: 0.5)) { shown = true }
        }
    }
}
