//
//  Xcloud_ActionUITestsLaunchTests.swift
//  Xcloud ActionUITests
//
//  Created by Stephan Tomforde on 14.09.23.
//

import XCTest

final class LoadDemoTests: XCTestCase {

    var app : XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = launchApp(extraLaunchArguments: [LaunchArgument.isUITesting, LaunchArgument.resetApp])
        app.launch()
    }

 
    
    func testAddDemoAccount() throws {
        XCTAssertTrue(cancelAssistent(app: app))
    }
}
 
