//
//  Launch.swift
//  Xcloud Action
//
//  Created by Stephan Tomforde on 27.09.23.
//

import Foundation

enum LaunchArgument {
    static let isUITesting = "-isUITesting"
    static let screenshot1 = "-screenshot1"
    static let screenshot2 = "-screenshot2"
    static let screenshot3 = "-screenshot3"
    static let screenshot4 = "-screenshot4"
    static let screenshot5 = "-screenshot5"
    static let resetApp = "-resetApp"
}

// ProcessInfo.processInfo.arguments.contains (LaunchArgument.isUITesting)

extension ProcessInfo {
    var isUITesting: Bool {
        return arguments.contains(LaunchArgument.isUITesting)
    }
    var resetApp: Bool {
        return arguments.contains(LaunchArgument.resetApp)
    }
}
