// SPDX-License-Identifier: GPL-2.0-or-later

import AndariumCore
import SwiftUI

/// Home's switch for what opening the application does: go straight to
/// Android, or stop at Home. It decides the next launch.
struct DirectStartSection: View {
    @State private var isOn = DirectStartPreference().isOn

    var body: some View {
        HomeSection(title: "When you open the app") {
            OptionRow(title: String(localized: "Go straight to Android"), symbol: "bolt.fill") {
                Toggle("Go straight to Android", isOn: $isOn)
                    .labelsHidden()
                    .accessibilityIdentifier("home-direct-start")
            }
        } footer: {
            SectionNote(
                String(
                    localized:
                        "Android starts by itself. If a start doesn\u{2019}t finish, this screen shows the next time you open the app."
                ))
        }
        .onChange(of: isOn) { _, on in DirectStartPreference().keep(on) }
        .id("direct-start")
    }
}
