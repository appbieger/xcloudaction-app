//
//  Xcloud_ActionUITestsLaunchTests.swift
//  Xcloud ActionUITests
//
//  Created by Stephan Tomforde on 14.09.23.
//

import XCTest

final class Xcloud_ActionUITestsLaunchTests: XCTestCase {

    var app : XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = launchApp(extraLaunchArguments: [LaunchArgument.isUITesting, LaunchArgument.resetApp])
        app.launch()
    }
    
    override func tearDownWithError() throws {
       
    }

    func testResetApp() throws {
        XCTAssertTrue(isSetupAssistentActive(app: app))
    }
    
    func testCompleteAssistent() throws {
        XCTAssertTrue(completeAssistent(app: app))
    }
    
    func testCancelAssistent() throws {
        XCTAssertTrue(cancelAssistent(app: app))
    }
    
    func testAddDemoAccount() throws {
        XCTAssertTrue(cancelAssistent(app: app))
        XCTAssertTrue(addAccount(app: app))
        XCTAssertTrue(deleteAccount(app: app))
    }
   
    func testXXXAddDemoAccountByDeepLink() throws {
        XCTAssertTrue(cancelAssistent(app: app))
        
        let demoURL = URL.deepLinkURLAddAccount(token: "gho_uiTestTokenNotReal", serverid: "xcloudaction")
        app.open(demoURL)
        
        
        
        app/*@START_MENU_TOKEN@*/.windows["xcloud-action-AppWindow-1"].sheets.buttons["Cancel"]/*[[".windows[\"Xcloud Action\"].sheets",".groups.buttons[\"Cancel\"]",".buttons[\"Cancel\"]",".windows[\"xcloud-action-AppWindow-1\"].sheets"],[[[-1,3,1],[-1,0,1]],[[-1,2],[-1,1]]],[0,0]]@END_MENU_TOKEN@*/.click()
        app/*@START_MENU_TOKEN@*/.menuBars.containing(.menuBarItem, identifier:"Apple").element/*[[".menuBars.containing(.menuBarItem, identifier:\"Help\").element",".menuBars.containing(.menuBarItem, identifier:\"Window\").element",".menuBars.containing(.menuBarItem, identifier:\"View\").element",".menuBars.containing(.menuBarItem, identifier:\"Edit\").element",".menuBars.containing(.menuBarItem, identifier:\"File\").element",".menuBars.containing(.menuBarItem, identifier:\"Xcloud Action\").element",".menuBars.containing(.menuBarItem, identifier:\"Apple\").element"],[[[-1,6],[-1,5],[-1,4],[-1,3],[-1,2],[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
                
        
    }
  
   
}
 
