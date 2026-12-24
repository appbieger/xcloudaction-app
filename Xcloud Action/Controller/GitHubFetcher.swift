//
//  Fetcher.swift
//  XCloudAction
//
//  Created by Stephan Tomforde on 07.09.23.
//

import Foundation
import SwiftData

actor GitHubFetcher  : ModelActor {
    nonisolated public let modelContainer:   ModelContainer
    nonisolated public let modelExecutor: any ModelExecutor
    
    var backgroundContext: ModelContext
    var session: URLSession
    
    init(container: ModelContainer  , sessionManager:  URLSession = .shared ) {
        modelContainer = container
        backgroundContext = ModelContext(container)
        modelExecutor =  DefaultSerialModelExecutor(modelContext: backgroundContext)
        session = sessionManager
    }
    
    func fetchAllProjects () async {
        let fetchPredicate : Predicate<XCProject> = #Predicate {
            $0.path != ""
        }
        let fetchDescriptor : FetchDescriptor<XCProject> =  FetchDescriptor<XCProject>(  predicate: fetchPredicate   )
        
        do {
            let projects = try  backgroundContext.fetch(fetchDescriptor)
            for project in projects {
                Task.detached {
                    do {
                        let fetcher =  GitHubFetcher(container: self.modelContainer)
                        _ = try await  fetcher.fetch(project.path)
                    } catch {
                        print(error)
                    }
                }
            }
            
        } catch {
            print(error)
        }
        
    }
     
    func updateAccountRepoInfos(_ accountPath: String  )async throws {
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path == accountPath
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        if  var  accountModel = try  backgroundContext.fetch(fetchDescriptor).first {
            accountModel.moveTokenToKeychain()
            let token = accountModel.accessToken
            let accoutPath = accountModel.path
            accountModel.startFetching()
            do {
                if let accountRepoInfos = try await XCConnectorGithub.fetchProjectsOfAccount(token: token, sessionManager: session) {
                    accountModel.repos = accountRepoInfos.map {
                        XCServerAccountRepo(path: accoutPath.appending($0.projectId ?? ""), name: $0.name ?? "", serverId: $0.projectId ?? "", image: $0.avatarURL, link: $0.htmlUrl)
                    }
                }
                accountModel.stopFetching()
            } catch {
                accountModel.stopFetching(error)
            }
        }
        try  self.backgroundContext.save()
    }
    
    func addToken(_ accountPath: String, token:String )async throws {
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path == accountPath
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        if  let accountModel = try  backgroundContext.fetch(fetchDescriptor).first {
            accountModel.accessToken = token
        }
        try  self.backgroundContext.save()
    }
    
    func deleteAccount(_ accountPath: String  )async throws {
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path == accountPath
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        if  let accountModel = try  backgroundContext.fetch(fetchDescriptor).first {
          
            let projects = try await allProjectsWithAccountLink(accountPath)
            for pro in projects {
                try await removeProject(pro.path)
            }
            TokenKeychain.save(nil, for: accountModel.path)
            self.backgroundContext.delete(accountModel)
        }
        try  self.backgroundContext.save()
    }
    
    func allProjectsWithAccountLink(_ accountPath: String  )async throws -> [XCProject] {
            let fetchPredicateProject : Predicate<XCProject> = #Predicate {
                $0.account?.path == accountPath
            }
            let fetchDescriptorProject : FetchDescriptor<XCProject> =  FetchDescriptor<XCProject>(  predicate: fetchPredicateProject   )
            return try  backgroundContext.fetch(fetchDescriptorProject)
    }
    
    func removeProject(_ projectPath: String  )async throws {
        let fetchPredicate : Predicate<XCProject> = #Predicate {
            $0.path == projectPath
        }
        let fetchDescriptor : FetchDescriptor<XCProject> =  FetchDescriptor<XCProject>(  predicate: fetchPredicate   )
        if  let model = try  backgroundContext.fetch(fetchDescriptor).first {
            self.backgroundContext.delete(model)
        }
        try  self.backgroundContext.save()
    }
    
    func addProject(_ project: AddProjectItems  )async throws {
        let accountPath = project.accountPath
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path == accountPath
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        if  let accountModel = try  backgroundContext.fetch(fetchDescriptor).first {
            
            let newProjectModel = XCProject(timestamp: Date.now, name: project.name, path: project.path, serverId: project.serverId, account: accountModel, image: project.image, link: project.link)
            self.backgroundContext.insert(newProjectModel)
        }
        try  self.backgroundContext.save()
    } 
    
    func updateAccountInfos(_ accountPath: String  )async throws {
        let fetchPredicate : Predicate<XCServerAccount> = #Predicate {
            $0.path == accountPath
        }
        let fetchDescriptor : FetchDescriptor<XCServerAccount> =  FetchDescriptor<XCServerAccount>(  predicate: fetchPredicate   )
        if  var accountModel = try  backgroundContext.fetch(fetchDescriptor).first {
            accountModel.startFetching()
            accountModel.moveTokenToKeychain()
            let token = accountModel.accessToken
            do {
                let accountInfos = try await XCConnectorGithub.fetchAccountInfos(token: token, sessionManager: session)
                accountModel.image =  accountInfos.avatarURL
                accountModel.name =  accountInfos.name ?? ""
                accountModel.link =  accountInfos.htmlUrl
                accountModel.serverId =  accountInfos.login
                try  self.backgroundContext.save()
            } catch {
                accountModel.stopFetching(error)
            }
            accountModel.stopFetching()
        }
        try  self.backgroundContext.save()
    }
    
    private func fetchAndMapRunsOfWorkflow(_ workflowModel: XCWorkflow,  projectModel: XCProject ) async throws {
        // Fetch Every Workflows Runs
        
        let token = projectModel.account?.accessToken
        let projectId = projectModel.serverId
        let projectPath = projectModel.path
        let workflowId = workflowModel.serverId
        let workflowPath = workflowModel.path
        let projectName = projectModel.name
        let workflowName = workflowModel.name
        let projectImage = projectModel.image
     
            if let runs = try await XCConnectorGithub.fetchWorkflowRun(token: token, projectId: projectId, workflowId: workflowId, sessionManager: session) {
                print("\(runs.count  )")
                
                for run in runs {
                    let runId = run.id
                    let runPath = workflowPath.appending(runId)
                    
                    let oldRun = workflowModel.runs.first { $0.path == runPath }
                    if let oldRun = oldRun {
                        mapRun(oldRun, data: run)
                    } else {
                        let newRun = XCRun(timestamp: Date.now, name: run.name, path: runPath, serverId: runId, date: run.runStartTimestamp ?? Date.now, projectName: projectName, workflowName: workflowName, projectPath: projectPath, workflowPath: workflowPath, projectImage: projectImage)
                        mapRun(newRun, data: run)
                        workflowModel.runs.append(newRun)
                    }
                }
                
            }
    }
    // swiftlint:disable:next function_body_length
    func fetch(_ projectPath: String) async throws {
        let fetchPredicate : Predicate<XCProject> = #Predicate {
            $0.path == projectPath
        }
        let fetchDescriptor : FetchDescriptor<XCProject> =  FetchDescriptor<XCProject>(  predicate: fetchPredicate   )
        
        if  var projectModel = try  backgroundContext.fetch(fetchDescriptor).first {
         //   print ("fetch: \(projectModel.path) : \(projectModel.name)" )
      
            let projectId = projectModel.serverId
            let projectName = projectModel.name
            let projectPaht = projectModel.path
            let projectImage = projectModel.image
            let token = projectModel.account?.accessToken
            
            projectModel.startFetching()
            try  self.backgroundContext.save()
            
            do {
                if let workflows = try await XCConnectorGithub.fetchWorkflowsOfRepo(token: token, projectId: projectId, sessionManager: session) {
                    print("\(workflows.count  )")
                    try  self.backgroundContext.save()
                    for workflow in workflows {
                        let workflowId = workflow.id
                        let workflowPath = projectPaht.appending(workflowId)
                        
                        let oldWorkflow = projectModel.workflows.first { $0.path == workflowPath }
                        if let oldWorkflow = oldWorkflow {
                            mapWorkflow(oldWorkflow, data: workflow)
                        } else {
                            let  newWorkflow = XCWorkflow(timestamp: Date.now, name: workflow.name ?? "", path: workflowPath, serverId: workflowId, image: projectImage, link: workflow.htmlUrl, projectName: projectName)
                            mapWorkflow(newWorkflow, data: workflow)
                            projectModel.workflows.append(newWorkflow)
                            
                        }
                    }
                    
                    for var workflow in projectModel.workflows {
                        do {
                            workflow.startFetching()
                            try self.backgroundContext.save()
                            try await fetchAndMapRunsOfWorkflow(workflow, projectModel: projectModel )
                            workflow.stopFetching()
                            try self.backgroundContext.save()
                        } catch {
                            print(error)
                            workflow.stopFetching(error)
                            try self.backgroundContext.save()
                        }
                    }
                    
                    for workflow in projectModel.workflows {
                        workflow.updateLastRun()
                    }
                }
                projectModel.stopFetching()
            } catch {
                print(error)
                projectModel.stopFetching(error)
            }
            try  self.backgroundContext.save()
        }
    }
    
    func mapWorkflow(_ model : XCWorkflow  , data: MapWorkflowsStruct ) {
        model.name = data.name ?? ""
        model.link = data.htmlUrl
    }
    
    func mapRun(_ model : XCRun  , data: FetchWorkflowRunResonse ) {
        
        model.serverId = data.projectId
        model.name = data.name.trunc(length: 100)
        model.link = data.htmlUrl
        model.brancheName = data.brancheName ?? ""
        model.brancheLink = data.brancheLink
        model.commitSHA = data.commitSHA
        model.commitLink = data.commitLink
        model.commitMessage = data.commitMessage?.trunc(length: 100) ?? ""
        model.commitActorUserName = data.commitActorUserName
        model.commitActorUserLink = data.commitActorUserLink
        model.commitActorUserImageUrl = data.commitActorUserImageUrl
        model.start  = data.runStartTimestamp
        model.end  = data.runEndTimestamp
        model.runNumber = data.runNumber ?? 0
        model.runReason = data.runReason
        
        if let runStartTimestamp = data.runStartTimestamp, let runEndTimestamp = data.runEndTimestamp {
            model.duration =  runEndTimestamp.timeIntervalSince(runStartTimestamp)
        }
        
        model.runStatus =  XCRunStatusType.calState(status: data.status, conclusion: data.conclusion)
        
    }

}

public class DispatchWait {
    private init () { }
    
    public static func `for` (_ interval: DispatchTimeInterval) {
        let group = DispatchGroup()
        group.enter()
        _ = group.wait(timeout: .now().advanced(by: interval))
    }
}
