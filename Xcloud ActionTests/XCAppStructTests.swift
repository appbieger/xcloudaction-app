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
