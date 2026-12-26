// SPDX-License-Identifier: GPL-2.0-or-later

import AndariumCore
import Foundation
import Testing

struct DirectStartTests {
    private func withDefaults(_ body: (UserDefaults) -> Void) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("sarab-direct-start-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let name = directory.appendingPathComponent("defaults").path
        let defaults = UserDefaults(suiteName: name)!
        defer {
            defaults.removePersistentDomain(forName: name)
            try? FileManager.default.removeItem(at: directory)
        }
        body(defaults)
    }

    @Test func aFreshInstallGoesStraightToAndroid() {
        withDefaults { defaults in
            let preference = DirectStartPreference(defaults: defaults)
            #expect(preference.isOn)
            #expect(!preference.consumeUnfinished())
        }
    }

    @Test func theChoiceIsKept() {
        withDefaults { defaults in
            DirectStartPreference(defaults: defaults).keep(false)
            #expect(!DirectStartPreference(defaults: defaults).isOn)
            DirectStartPreference(defaults: defaults).keep(true)
            #expect(DirectStartPreference(defaults: defaults).isOn)
        }
    }

    @Test func aStartThatNeverReachedAndroidIsReportedOnce() {
        withDefaults { defaults in
            DirectStartPreference(defaults: defaults).began()
            let next = DirectStartPreference(defaults: defaults)
            #expect(next.consumeUnfinished())
            #expect(!next.consumeUnfinished())
        }
    }

    @Test func aStartThatReachedAndroidLeavesNothing() {
        withDefaults { defaults in
            let preference = DirectStartPreference(defaults: defaults)
            preference.began()
            preference.finished()
            #expect(!preference.consumeUnfinished())
        }
    }

    @Test func onlyAPlanThatNeedsNoChoiceStartsByItself() {
        #expect(StartPlan.firstStart.startsDirectly)
        #expect(StartPlan.normal.startsDirectly)
        #expect(StartPlan.update(from: "a", to: "b").startsDirectly)
        #expect(!StartPlan.unfinishedUpdate(to: "b", canRetry: true, canRestore: true).startsDirectly)
        #expect(!StartPlan.blocked(.mismatch).startsDirectly)
    }
}
