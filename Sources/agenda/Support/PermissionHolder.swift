//
//  PermissionHolder.swift
//  agenda
//
//  Created by David Sherlock on 2026.
//

import Foundation

/// Who Full Disk Access must be granted to, by name.
///
/// The libraries' messages say "your terminal", which was right while macOS
/// asked the app that launched the tool. A release build holds its own
/// permissions (CLIKit's OwnsPrivacyPermissions) and runs from agenda.app, so
/// the grant belongs to "ArrayPress Agenda", and the remedy must say so or it
/// sends the reader to the wrong switch.
enum PermissionHolder {

    /// The app the executable really lives in (`…/agenda.app`), found from
    /// its resolved path: run through the `agenda` link beside it, Bundle.main
    /// names the link's folder instead.
    static var app: Bundle? {
        guard let executable = Bundle.main.executableURL?.resolvingSymlinksInPath() else { return nil }
        let candidate = executable.deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        guard candidate.pathExtension == "app" else { return nil }
        return Bundle(url: candidate)
    }

    /// The app's display name when running from its bundle, else nil.
    static var appName: String? {
        app?.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String
    }

    /// The text with "your terminal" (and "your terminal app") naming the app
    /// that actually needs the grant, plus where it lives so the + button can
    /// find it. Unchanged in a development build.
    static func named(_ text: String) -> String {
        guard let name = appName else { return text }
        // Homebrew's versioned Cellar path, given as its stable opt link: the
        // grant is kept by the app's identifier, so either works, and this one
        // is still right after the next upgrade.
        let real = app?.bundlePath ?? ""
        let stable = real.replacingOccurrences(
            of: #"/Cellar/([^/]+)/[^/]+/"#, with: "/opt/$1/", options: .regularExpression)
        let path = (stable as NSString).abbreviatingWithTildeInPath
        let target = "\(name) (\(path))"
        return text
            .replacingOccurrences(of: "your terminal app", with: target)
            .replacingOccurrences(of: "your terminal", with: target)
    }
}
