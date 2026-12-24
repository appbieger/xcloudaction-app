//
//  XCScreenshotLaunchTests.swift
//  XCScreenshot
//
//  Created by Stephan Tomforde on 22.09.23.
//

import XCTest
 

final class XCScreenshotLaunchTests: XCTestCase {

    override class var runsForEachTargetApplicationUIConfiguration: Bool {
        true
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }
    
    func testScreenshot1() throws {
        let app = launchApp(extraLaunchArguments: [LaunchArgument.isUITesting])
        app.launch()
        takeScreenshot(app, name:  "Launch Screen")
    }
    
}

