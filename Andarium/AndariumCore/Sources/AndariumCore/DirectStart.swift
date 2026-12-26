// SPDX-License-Identifier: GPL-2.0-or-later

import Foundation

/// Whether opening the application starts Android at once, without a tap on
/// Home, kept for the install across launches. A fresh install does.
///
/// A start that never reached Android is remembered until the next launch,
/// which then stops at Home: a guest that cannot boot would otherwise take
/// every launch with it, and Home's settings are the way out.
public struct DirectStartPreference {
    /// The stored value's key in the defaults database.
    public static let key = "sarab.directStart"
    /// Set while a direct start is under way; left behind by one that did not
    /// reach Android.
    public static let unfinishedKey = "sarab.directStart.unfinished"

    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// The last value kept; on until one is.
    public var isOn: Bool { defaults.object(forKey: Self.key) as? Bool ?? true }

    public func keep(_ on: Bool) {
        defaults.set(on, forKey: Self.key)
    }

    /// A direct start begins.
    public func began() {
        defaults.set(true, forKey: Self.unfinishedKey)
    }

    /// The start reached Android, or ended by a shutdown.
    public func finished() {
        defaults.removeObject(forKey: Self.unfinishedKey)
    }

    /// Whether the last direct start did not finish. It is reported once.
    public func consumeUnfinished() -> Bool {
        let unfinished = defaults.bool(forKey: Self.unfinishedKey)
        finished()
        return unfinished
    }
}

extension StartPlan {
    /// Whether a launch may start this plan without asking. A guest that is
    /// blocked, or whose update did not finish, waits for the person's choice.
    public var startsDirectly: Bool {
        switch self {
        case .firstStart, .normal, .update: true
        case .unfinishedUpdate, .blocked: false
        }
    }
}
