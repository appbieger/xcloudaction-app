//
//  UITools.swift
//  Xcloud ActionUITests
//
//  Created by Stephan Tomforde on 15.01.24.
//

import XCTest

extension XCTestCase {

    func launchApp(extraLaunchArguments: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        let defaultLaunchArguments = [LaunchArgument.isUITesting, LaunchArgument.resetApp]
        app.launchArguments += defaultLaunchArguments
        app.launchArguments += extraLaunchArguments
    
        return app
    }
    
    func takeScreenshot(_ app: XCUIApplication, name: String) {
        let attachment = XCTAttachment(screenshot: app.windows.firstMatch.screenshot())
        attachment.name =  name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
    
    func isSetupAssistentActive(app: XCUIApplication) -> Bool {
        let window = app.windows.firstMatch
        window.staticTexts["Xcloud Action"].click()
   
        let sheetsQuery = window.sheets
        return sheetsQuery/*@START_MENU_TOKEN@*/.staticTexts["Welcome to Xcloud Action"]/*[[".groups.staticTexts[\"Welcome to Xcloud Action\"]",".staticTexts[\"Welcome to Xcloud Action\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.exists
    }
    
    func completeAssistent (app: XCUIApplication) -> Bool {
        let window = app.windows.firstMatch
        let sheetsQuery = window.sheets
 
        let nextButton = sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Next"]/*[[".groups.buttons[\"Next\"]",".buttons[\"Next\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        nextButton.click()
        nextButton.click()
        nextButton.click()
        sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Completed"]/*[[".groups.buttons[\"Completed\"]",".buttons[\"Completed\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
        window/*@START_MENU_TOKEN@*/.staticTexts["No Account"]/*[[".groups.staticTexts[\"No Account\"]",".staticTexts[\"No Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
        return true
        
    }
    
    func cancelAssistent (app: XCUIApplication) -> Bool {
        let window = app.windows.firstMatch
        let sheetsQuery = window.sheets 
        sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Cancel"]/*[[".groups.buttons[\"Cancel\"]",".buttons[\"Cancel\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
          
        return  window/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.exists
    }
    
    func addAccount(app: XCUIApplication) -> Bool {
        let xcloudActionAppwindow1Window = XCUIApplication()/*@START_MENU_TOKEN@*/.windows["xcloud-action-AppWindow-1"]/*[[".windows[\"Xcloud Action\"]",".windows[\"xcloud-action-AppWindow-1\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        xcloudActionAppwindow1Window/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
        
        let sheetsQuery = xcloudActionAppwindow1Window.sheets
        let addAccountButton = sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        addAccountButton.click()
        
        let actionButton2Button = sheetsQuery.sheets["alert"]/*@START_MENU_TOKEN@*/.buttons["action-button-2"]/*[[".buttons[\"Cancel\"]",".buttons[\"action-button-2\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        actionButton2Button.click()
        return true
    }
    
    func deleteAccount(app: XCUIApplication) -> Bool {
        
        let xcloudActionAppwindow1Window = XCUIApplication()/*@START_MENU_TOKEN@*/.windows["xcloud-action-AppWindow-1"]/*[[".windows[\"Xcloud Action\"]",".windows[\"xcloud-action-AppWindow-1\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        let sheetsQuery = xcloudActionAppwindow1Window.sheets
        
        let button = sheetsQuery/*@START_MENU_TOKEN@*/.scrollViews/*[[".groups.scrollViews",".scrollViews"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.groups.children(matching: .button).element
        button.click()
        
        let deleteAccountButton = sheetsQuery.sheets/*@START_MENU_TOKEN@*/.groups/*[[".scrollViews.groups",".groups"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.buttons["Delete Account"]
        deleteAccountButton.click()
        
        let noAccountStaticText = sheetsQuery/*@START_MENU_TOKEN@*/.staticTexts["No Account"]/*[[".groups.staticTexts[\"No Account\"]",".staticTexts[\"No Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        noAccountStaticText.click()
        let addAccountButton = sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        addAccountButton.click()
        let actionButton2Button = sheetsQuery.sheets["alert"]/*@START_MENU_TOKEN@*/.buttons["action-button-2"]/*[[".buttons[\"Cancel\"]",".buttons[\"action-button-2\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
        actionButton2Button.click()
        button.click()
        deleteAccountButton.click()
        let noAccountStaticTextExist = noAccountStaticText.exists
        sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Ok"]/*[[".groups.buttons[\"Ok\"]",".buttons[\"Ok\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
        return noAccountStaticTextExist
    }
}

/*
let xcloudActionAppwindow1Window = XCUIApplication()/*@START_MENU_TOKEN@*/.windows["xcloud-action-AppWindow-1"]/*[[".windows[\"Xcloud Action\"]",".windows[\"xcloud-action-AppWindow-1\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/
let sheetsQuery = xcloudActionAppwindow1Window.sheets
sheetsQuery
xcloudActionAppwindow1Window/*@START_MENU_TOKEN@*/.staticTexts["No Account"]/*[[".groups.staticTexts[\"No Account\"]",".staticTexts[\"No Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
xcloudActionAppwindow1Window/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Add Account"]/*[[".groups.buttons[\"Add Account\"]",".buttons[\"Add Account\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
sheetsQuery.sheets["alert"]/*@START_MENU_TOKEN@*/.buttons["action-button-1"]/*[[".buttons[\"Continue\"]",".buttons[\"action-button-1\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
sheetsQuery/*@START_MENU_TOKEN@*/.buttons["Ok"]/*[[".groups.buttons[\"Ok\"]",".buttons[\"Ok\"]"],[[[-1,1],[-1,0]]],[0]]@END_MENU_TOKEN@*/.click()
*/
