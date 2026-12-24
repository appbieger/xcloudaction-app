import SwiftUI
import SwiftData

import Foundation

var sharedModelContainer: ModelContainer = {
    let schema = Schema([
        XCProject.self, XCWorkflow.self, XCRun.self, XCServerAccount.self, XCServerAccountRepo.self
    ])
    let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
    
    do {
        return try ModelContainer(for: schema, configurations: [modelConfiguration])
        
    } catch {
        fatalError("Could not create ModelContainer: \(error)")
    }
    
}()

actor PreviewSampleData {
    
    @MainActor
    static var container: ModelContainer = {
        // swiftlint:disable:next force_try
        return try! inMemoryContainer()
    }()
    
    static var inMemoryContainer: () throws -> ModelContainer = {
        let schema = Schema([
            XCProject.self, XCWorkflow.self, XCRun.self, XCServerAccount.self, XCServerAccountRepo.self
        ])
     
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        // swiftlint:disable:next force_try
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        
        Task { @MainActor in
            
            for model in XCProject.previewCollection1 {
                container.mainContext.insert(model)
            }
        
            for model in XCWorkflow.previewCollection1 {
                container.mainContext.insert(model)
            }
            
            for model in XCRun.previewCollection1 {
                container.mainContext.insert(model)
            }
            
            for model in XCServerAccount.previewCollection1 {
                container.mainContext.insert(model)
            }
            
            var pro1 =  XCProject.preview1
            var work1 =  XCWorkflow.preview1
            var run1 = XCRun.preview1
            var acc1 =  XCServerAccount.preview1
            
            pro1.workflows = [work1]
            pro1.account = acc1
            work1.runs = [run1]
            
            var pro2 =  XCProject.preview2
            var work2 =  XCWorkflow.preview2
            var run2 = XCRun.preview2
            var acc2 =  XCServerAccount.preview2
              
            pro2.workflows = [work2]
            pro2.account = acc2
            work2.runs = [run2]
            
        }
        return container
    }
}

actor XCTestModelContainer {
    
    @MainActor
    static var container: ModelContainer = {
        // swiftlint:disable:next force_try
        return try! inMemoryContainer()
    }()
    
    static var inMemoryContainer: () throws -> ModelContainer = {
        let schema = Schema([
            XCProject.self, XCWorkflow.self, XCRun.self, XCServerAccount.self, XCServerAccountRepo.self
        ])
     
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        // swiftlint:disable:next force_try
        let container = try! ModelContainer(for: schema, configurations: [configuration])
        
        return container
    }
}
