//
//  XCAppStructTests.swift
//  Xcloud ActionTests
//
//  Created by Stephan Tomforde on 27.09.23.
//

import XCTest
import SwiftData
@testable import Xcloud_Action

final class XCAppStructTests: XCTestCase {
    
    let demoFilename = "demoExport"
    let decoder = JSONDecoder()

 
    var context: ModelContext!
    var container: ModelContainer!
    var testModelContainer: XCTestModelContainer!
    
    var con: MainViewCont!
    
    @MainActor 
    override func setUpWithError() throws {
        self.testModelContainer = XCTestModelContainer()
        self.container =  XCTestModelContainer.container
        self.con = MainViewCont()
        self.context = self.container.mainContext
        self.con.modelContext = self.context
    }
    

  
    func testImportStructFromJSON() throws {
         
        let demoData = try! getData(fromJSON: demoFilename)
        XCTAssertNotNil(demoData)
         
        do {
            let demoApp = try decoder.decode(XCAppStruct.self, from: demoData)
            XCTAssertFalse(demoApp.projects.isEmpty)
        } catch {
            XCTAssertNil(error)
        }
       
    }
    
    func testimportFrom () throws {
       
        
        let demoData = try! getData(fromJSON: demoFilename)
        XCTAssertNotNil(demoData)
         
        do {
            let demoApp = try decoder.decode(XCAppStruct.self, from: demoData)
            XCTAssertFalse(demoApp.projects.isEmpty)
        } catch {
            XCTAssertNil(error)
        }
        
        XCTAssertEqual(con.projects.count, 0)
        XCTAssertEqual(con.lastFetchCount, 0)
        
        con.importFrom( String(data: demoData, encoding: .utf8)! )
        
        XCTAssertEqual(con.projects.count, 1)
        XCTAssertEqual(con.lastFetchCount, 1)
        
    }

 

    /// The toolbar link follows the sidebar: a project or one of its workflows, nothing for the overview entries.
    @MainActor
    func testSidebarProjectFollowsSelection() throws {
        con.importFrom(String(data: try getData(fromJSON: demoFilename), encoding: .utf8)!)
        let project = try XCTUnwrap(con.projects.first)
        // The import leaves workflows out, so add one.
        let workflow = XCWorkflow(timestamp: .now, name: "w", path: project.path + "/w", serverId: "w", projectName: project.name)
        project.workflows.append(workflow)

        con.sideBarPathSelection = project.path
        XCTAssertEqual(con.sidebarProject?.path, project.path)
        con.sideBarPathSelection = workflow.path
        XCTAssertEqual(con.sidebarProject?.path, project.path)
        con.sideBarPathAsExperience = .run
        XCTAssertNil(con.sidebarProject)
        con.sideBarPathSelection = nil
        XCTAssertNil(con.sidebarProject)
    }

    func testTokenLivesInKeychainNotInModel() {
        let account = XCServerAccount(path: "keychain-test-\(UUID().uuidString)")
        account.token = "gho_legacyPlaintext"           // so sehen Altdaten aus
        account.moveTokenToKeychain()
        XCTAssertEqual(account.token, tokenInKeychainMarker)
        XCTAssertEqual(account.accessToken, "gho_legacyPlaintext")
        XCTAssertNil(account.asStruct().token)          // Export enthält keinen Token
        account.accessToken = nil
        XCTAssertNil(account.token)
        XCTAssertNil(TokenKeychain.read(account.path))
    }
    /// Demo mode must work offline: every request with the demo token is answered locally.
    @MainActor
    func testDemoModeAddsProjectsAndRunsWithoutNetwork() async throws {
        await con.handle(url: XConnectorDemo.deepLink)
        let projects = try context.fetch(FetchDescriptor<XCProject>())
        XCTAssertTrue(Set(projects.map(\.serverId)).isSuperset(of: XConnectorDemo.projectIds))

        let project = try XCTUnwrap(projects.first { XConnectorDemo.projectIds.contains($0.serverId) })
        try await GitHubFetcher(container: container).fetch(project.path)
        let projectPath = project.path
        let workflows = try context.fetch(FetchDescriptor<XCWorkflow>()).filter { $0.path.hasPrefix(projectPath) }
        XCTAssertTrue(workflows.contains { !$0.runs.isEmpty }, "demo workflows should come with runs")
        XCTAssertFalse(project.hasError)
    }
}
